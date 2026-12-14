# el_form_item() holding the package's own components, as upstream's
# <el-form-item prop> holds <el-input v-model>: tests/testthat/apps/form-composed.R.

test_that("a form item holds the package's own components, as upstream's", {
  skip_if_no_browser()
  app <- testthat::test_path("apps", "form-composed.R")
  pkg <- normalizePath(testthat::test_path("..", ".."))
  port <- httpuv::randomPort()
  log <- tempfile(fileext = ".log")
  proc <- callr::r_bg(
    function(app, pkg, port, libs) {
      .libPaths(libs)
      pkgload::load_all(
        pkg,
        quiet = TRUE,
        helpers = FALSE,
        attach_testthat = FALSE
      )
      shiny::runApp(
        app,
        host = "127.0.0.1",
        port = port,
        launch.browser = FALSE
      )
    },
    args = list(app = app, pkg = pkg, port = port, libs = .libPaths()),
    stdout = log,
    stderr = "2>&1"
  )
  on.exit(proc$kill(), add = TRUE)
  for (i in seq_len(120)) {
    Sys.sleep(0.5)
    if (any(grepl("Listening on", readLines(log, warn = FALSE)))) break
  }
  use_browser_args()
  b <- chromote::ChromoteSession$new(width = 1000, height = 1400)
  on.exit(try(b$close(), silent = TRUE), add = TRUE)
  js <- function(x) {
    b$Runtime$evaluate(
      x,
      returnByValue = TRUE,
      awaitPromise = TRUE
    )$result$value
  }
  b$Page$enable()
  b$Page$addScriptToEvaluateOnNewDocument(
    source = paste0(
      "window.__w = []; ['warn', 'error'].forEach(function(k) { var o = console[k]; ",
      "console[k] = function() { __w.push(Array.from(arguments).join(' ')); o.apply(console, arguments); }; });"
    )
  )
  b$Page$navigate(sprintf("http://127.0.0.1:%d", port))
  Sys.sleep(5)

  model <- function() {
    js("JSON.stringify(document.getElementById('frm')._shinyVue.model)")
  }
  out <- function() {
    jsonlite::fromJSON(js("document.getElementById('out').innerText"))
  }
  errors <- function() {
    js(paste0(
      "Array.from(document.querySelectorAll('#frm_container .el-form-item__error'))",
      ".map(function(e) { return e.innerText; }).join('|')"
    ))
  }
  click <- function(sel) {
    js(sprintf("document.querySelector(\"%s\").click()", sel))
    Sys.sleep(1.5)
  }
  submit <- "#frm_container .el-button--primary"

  # the model starts from the components' own values
  expect_equal(model(), '{"name":"Ada","city":"","age":30}')
  expect_equal(out()$form$name, "Ada")
  expect_equal(out()$nm, "Ada")
  # the plain markup item is drawn
  expect_true(js("!!document.querySelector('#frm_container #note')"))

  # the rules check them on submit
  click(submit)
  expect_equal(errors(), "Pick a city")
  expect_false(out()$valid)

  # on the rule's trigger, as Element's form item validates its control
  js(paste0(
    "var i = document.querySelector('[data-shiny-vue-of=\"nm\"] input'); ",
    "i.value = ''; i.dispatchEvent(new Event('input')); i.dispatchEvent(new FocusEvent('blur'))"
  ))
  Sys.sleep(1)
  expect_equal(model(), '{"name":"","city":"","age":30}')
  expect_match(errors(), "Name is required")

  # the component's own update reaches the model; the form's update of the
  # model reaches the component
  click("#set_name")
  click("#set_model")
  expect_equal(model(), '{"name":"Grace","city":"sh","age":30}')
  expect_equal(out()$nm, "Grace")
  expect_equal(out()$city, "sh")
  click(submit)
  expect_true(out()$valid)
  expect_equal(out()$form$name, "Grace")
  expect_equal(errors(), "")

  # reset returns the components to the values they started with
  click("#frm_container .el-button:not(.el-button--primary)")
  expect_equal(model(), '{"name":"Ada","city":"","age":30}')
  expect_equal(
    js("document.querySelector('[data-shiny-vue-of=\"nm\"] input').value"),
    "Ada"
  )
  expect_equal(out()$nm, "Ada")

  # a new field list from the server: the items holding components keep
  # their place, their values and their rules (the markup item too)
  click("#set_fields")
  expect_equal(model(), '{"name":"Ada","city":"","age":30,"email":"a@b.c"}')
  expect_equal(
    js(paste0(
      "Array.from(document.querySelectorAll('#frm_container .el-form-item__label'))",
      ".map(function(e) { return e.innerText; }).join('|')"
    )),
    "Name|City|Age|Note|Email"
  )
  click(submit)
  expect_equal(errors(), "Pick a city")

  # the form's disabled reaches them
  click("#dis")
  expect_true(js(
    "document.querySelector('[data-shiny-vue-of=\"nm\"]').matches('.is-disabled')"
  ))
  expect_true(js(
    "!!document.querySelector('[data-shiny-vue-of=\"city\"] .is-disabled')"
  ))

  expect_equal(js("JSON.stringify(window.__w)"), "[]")
})
