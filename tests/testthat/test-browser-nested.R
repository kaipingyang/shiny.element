# Components rendered inside others as children of their own
# (.vue_islands(), the bridge's <shiny-vue-host>): Element's provide/inject
# reaches them, they report and are updated by their ids, as on their own.

test_that("a component inside another is its child, and works as on its own", {
  skip_if_no_browser()
  app <- testthat::test_path("apps", "nested.R")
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
  b <- chromote::ChromoteSession$new(width = 1000, height = 700)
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
  seen <- function() js("document.getElementById('seen').innerText")

  # the input is inside the form item, inside the form, and reports
  expect_true(js(
    "!!document.querySelector('#frm .el-form .el-form-item .el-input')"
  ))
  # the child its parent does not show yet reports the value it starts from
  expect_equal(seen(), "name= btn=0 tl_btn=0 later=TRUE")
  js(paste0(
    "(function(){ var i = document.querySelector('#frm input'); i.value = 'Bob';",
    " i.dispatchEvent(new Event('input', {bubbles: true})); })()"
  ))
  Sys.sleep(1.5)
  expect_equal(seen(), "name=Bob btn=0 tl_btn=0 later=TRUE")

  # the form item registered with the form: validation reaches the field
  js(paste0(
    "(function(){ var i = document.querySelector('#frm input'); i.value = '';",
    " i.dispatchEvent(new Event('input', {bubbles: true})); })()"
  ))
  Sys.sleep(0.5)
  expect_equal(
    js(paste0(
      "document.getElementById('frm')._shinyVue.$refs.form.validate()",
      ".then(function() { return 'valid'; }, function(e) { return Object.keys(e).join(); })"
    )),
    "name"
  )

  # the button is the tooltip's trigger, and its click is its own
  expect_equal(js("document.querySelector('#tip button').id"), "btn_container")
  js("document.querySelector('#tip button').click()")
  Sys.sleep(1.5)
  expect_match(seen(), "btn=1", fixed = TRUE)
  js(
    "document.querySelector('#tip button').dispatchEvent(new MouseEvent('mouseenter', {bubbles: true}))"
  )
  Sys.sleep(0.8)
  # open beside the button, not at the page's corner
  pos <- js(paste0(
    "(function(){ var p = Array.from(document.querySelectorAll('.el-popper'))",
    ".find(function(x) { return x.textContent.indexOf('hi there') >= 0; });",
    " var t = document.querySelector('#tip button').getBoundingClientRect();",
    " if (!p) return 'none'; var r = p.getBoundingClientRect();",
    " return Math.abs(r.top - t.bottom) < 40 || Math.abs(t.top - r.bottom) < 40; })()"
  ))
  expect_true(isTRUE(pos))

  # updates by id reach them
  js("document.getElementById('upd').click()")
  Sys.sleep(1.5)
  expect_equal(js("document.querySelector('#frm input').value"), "Ann")
  expect_equal(
    js("document.querySelector('#tip button').textContent.trim()"),
    "Went"
  )

  # shinyjs::disable() sets `disabled` on the host
  js("document.getElementById('btn').setAttribute('disabled', '')")
  Sys.sleep(0.5)
  expect_true(js("document.querySelector('#tip button').disabled"))
  js("document.getElementById('btn').removeAttribute('disabled')")
  # shinyjs::hide() and show() set display on the host: carried over to the
  # element that stands for it, marked with its id
  js("document.getElementById('btn').style.display = 'none'")
  Sys.sleep(0.3)
  expect_equal(
    js(
      "getComputedStyle(document.querySelector('[data-shiny-vue-of=\"btn\"]')).display"
    ),
    "none"
  )
  js("document.getElementById('btn').style.display = ''")
  Sys.sleep(0.3)
  expect_false(identical(
    js(
      "getComputedStyle(document.querySelector('[data-shiny-vue-of=\"btn\"]')).display"
    ),
    "none"
  ))

  # a child its parent shows later is bound from the start, and follows
  # once shown
  js("document.getElementById('more').click()")
  Sys.sleep(1.5)
  expect_true(js("!!document.querySelector('#frm .el-switch.is-checked')"))
  expect_match(seen(), "later=TRUE", fixed = TRUE)
  js("document.querySelector('#frm .el-switch').click()")
  Sys.sleep(1.5)
  expect_match(seen(), "later=FALSE", fixed = TRUE)
  # removed and drawn again, it starts as the server drew it, as a
  # component under Vue's v-if does, and reports that
  js("document.getElementById('more').click()")
  Sys.sleep(0.5)
  js("document.getElementById('more').click()")
  Sys.sleep(1.5)
  expect_true(js(
    "document.querySelector('#frm .el-switch').classList.contains('is-checked')"
  ))
  expect_match(seen(), "later=TRUE", fixed = TRUE)

  # an Element component in a vue_app() that asks for no component library
  expect_true(js("!!document.querySelector('#plain .el-tag')"))

  # a component in a timeline entry is drawn in the entry, as the
  # timeline's child, and reports; a string entry stays text
  expect_true(js(paste0(
    "!!document.querySelector('#tl .el-timeline-item__content ",
    "button[data-shiny-vue-of=\"tl_btn\"]')"
  )))
  expect_match(
    js(
      "document.querySelectorAll('#tl .el-timeline-item__content')[1].innerText"
    ),
    "plain text",
    fixed = TRUE
  )
  js("document.querySelector('[data-shiny-vue-of=\"tl_btn\"]').click()")
  Sys.sleep(1.5)
  expect_match(seen(), "tl_btn=1", fixed = TRUE)

  expect_equal(js("JSON.stringify(window.__w)"), "[]")
})
