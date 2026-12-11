# Element's form passes its disabled to the controls inside it that leave
# theirs unset (useFormDisabled(): the prop, else the form's): each control
# leaves disabled unset by default, so it follows the form as upstream's
# does; one given disabled = FALSE keeps its own.

test_that("a disabled form disables the controls inside it, as Element's", {
  skip_if_no_browser()
  app <- testthat::test_path("apps", "form-disabled.R")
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

  controls <- c(
    "button",
    "cascader",
    "checkbox_group",
    "date_picker",
    "color_picker",
    "input_number",
    "input",
    "rate",
    "select",
    "slider",
    "switch",
    "upload",
    "radio_group"
  )
  # whether a control's element, or a part of it, is drawn disabled
  off <- function(id) {
    js(sprintf(
      paste0(
        "(function(){ var e = document.querySelector('[data-shiny-vue-of=\"%s\"]');",
        " if (!e) return 'missing';",
        " return e.matches('.is-disabled,[disabled]') ||",
        " !!e.querySelector('.is-disabled,[disabled],[aria-disabled=\"true\"]'); })()"
      ),
      id
    ))
  }
  form <- function(on) {
    js(sprintf(
      "document.getElementById('frm')._shinyVue.dis = %s",
      tolower(on)
    ))
    Sys.sleep(0.8)
  }

  # an enabled form: nothing disabled
  for (k in controls) {
    expect_false(off(paste0("f_", k)), info = k)
  }
  # disabled: every control inside follows it
  form(TRUE)
  for (k in controls) {
    expect_true(off(paste0("f_", k)), info = k)
  }
  # one given disabled = FALSE keeps its own, as the prop wins upstream
  expect_false(off("f_explicit"))
  # enabled again: they follow it back
  form(FALSE)
  for (k in controls) {
    expect_false(off(paste0("f_", k)), info = k)
  }

  # the server sets it, and NA hands it back to the form
  js("document.getElementById('upd_on').click()")
  Sys.sleep(1.5)
  expect_true(off("f_input"))
  js("document.getElementById('upd_na').click()")
  Sys.sleep(1.5)
  expect_false(off("f_input"))
  form(TRUE)
  expect_true(off("f_input"))
  form(FALSE)

  # shinyjs::disable() and enable() set disabled on the host; enabled again,
  # the control follows the form once more, rather than staying enabled
  js("document.getElementById('f_select').setAttribute('disabled', '')")
  Sys.sleep(0.5)
  expect_true(off("f_select"))
  js("document.getElementById('f_select').removeAttribute('disabled')")
  Sys.sleep(0.5)
  expect_false(off("f_select"))
  form(TRUE)
  expect_true(off("f_select"))

  expect_equal(js("JSON.stringify(window.__w)"), "[]")
})
