# What reaches the server (apps/events.R): a component's value and the
# events it reports unasked; the rest only when asked for with `events`;
# handlers of the user's own with `on`, under input$<id>_<name> -- alone,
# folded into another component, in a module.

test_that("only the events reported unasked or asked for reach the server", {
  skip_if_no_browser()
  app <- testthat::test_path("apps", "events.R")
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
      options(shiny.element.dev = TRUE)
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
  b <- chromote::ChromoteSession$new(width = 1100, height = 900)
  on.exit(try(b$close(), silent = TRUE), add = TRUE)
  b$Page$enable()
  b$Page$addScriptToEvaluateOnNewDocument(
    "window.__w = []; ['warn', 'error'].forEach(function(k) {
       var o = console[k];
       console[k] = function() { window.__w.push(Array.prototype.join.call(arguments, ' ')); return o.apply(console, arguments); };
     });"
  )
  b$Page$navigate(sprintf("http://127.0.0.1:%d", port))
  js <- function(x) b$Runtime$evaluate(x, awaitPromise = TRUE)$result$value
  Sys.sleep(6)
  # every input the page sent, by name
  js(
    "window.__sent = {}; var o = Shiny.shinyapp.sendInput.bind(Shiny.shinyapp);
     Shiny.shinyapp.sendInput = function(v) { Object.keys(v).forEach(function(k) {
       window.__sent[k.split(':')[0]] = JSON.stringify(v[k]); }); return o(v); }; true"
  )
  sent <- function() jsonlite::fromJSON(js("JSON.stringify(window.__sent)"))
  focus_and_type <- function(selector, text, enter = FALSE) {
    js(sprintf("document.querySelector('%s').focus()", selector))
    for (ch in strsplit(text, "")[[1]]) {
      b$Input$dispatchKeyEvent(type = "keyDown", text = ch, key = ch)
      b$Input$dispatchKeyEvent(type = "keyUp", key = ch)
    }
    if (enter) {
      b$Input$dispatchKeyEvent(
        type = "keyDown",
        key = "Enter",
        code = "Enter",
        windowsVirtualKeyCode = 13
      )
      b$Input$dispatchKeyEvent(
        type = "keyUp",
        key = "Enter",
        code = "Enter",
        windowsVirtualKeyCode = 13
      )
    }
    Sys.sleep(1)
  }

  # unasked: the value, and no focus or keystroke
  focus_and_type("#plain_container input", "ab")
  s <- sent()
  expect_equal(s[["plain"]], "\"xab\"")
  expect_false(any(
    c("plain_focus", "plain_keydown", "plain_input") %in% names(s)
  ))

  # asked for: focus, and each key -- which key it was
  focus_and_type("#asked_container input", "z")
  s <- sent()
  expect_true("asked_focus" %in% names(s))
  expect_equal(jsonlite::fromJSON(s[["asked_keydown"]])$key, "z")
  expect_false("asked_blur" %in% names(s))

  # a handler of the user's own: Enter, reported as input$<id>_enter
  focus_and_type("#own_container input", "leek", enter = TRUE)
  expect_equal(sent()[["own_enter"]], "\"leek\"")
  # inside a space, as its child, the same
  focus_and_type("#folded_container input", "pear", enter = TRUE)
  expect_equal(sent()[["folded_enter"]], "\"pear\"")

  # in a module, under the namespaced id
  js(
    "document.querySelector('#m-b button').dispatchEvent(new MouseEvent('dblclick', {bubbles: true}))"
  )
  Sys.sleep(1)
  expect_equal(sent()[["m-b_twice"]], "true")

  # `on` on change, which the cascader handles itself: it mounts, and both
  # run. Each level is an input of its own, from load on.
  value <- function(name) {
    js(sprintf(
      "(function() { var v = Shiny.shinyapp.$inputValues;
         var k = Object.keys(v).filter(function(k) { return k.split(':')[0] === '%s'; })[0];
         return k === undefined ? 'absent' : JSON.stringify(v[k]); })()",
      name
    ))
  }
  runs <- function() js("document.getElementById('compound_runs').textContent")
  expect_equal(value("csa"), '["c1","s1"]')
  expect_equal(value("compound"), '"c1"')
  expect_equal(value("study"), '"s1"')
  expect_equal(runs(), "1")
  # a path of one level is a path too; a level the path does not reach is
  # NULL, and fewer level inputs than levels report the first ones
  expect_equal(value("o1"), '"c1"')
  expect_equal(value("o2"), "null")
  expect_equal(value("o3"), "null")
  expect_equal(value("sh1"), '"c1"')
  js("document.querySelector('#set_one button').click()")
  Sys.sleep(1.5)
  expect_equal(value("o1"), '"c2"')
  expect_equal(value("o2"), "null")
  # in a module, under the ids given through ns()
  expect_equal(value("m-compound"), '"c2"')
  expect_equal(value("m-study"), '"s3"')
  # the user picks another study of the same compound: the study follows,
  # the compound's observer does not run again
  js("document.querySelector('#csa .el-cascader').click()")
  Sys.sleep(1)
  pick <- function(text) {
    js(sprintf(
      "(function() { var n = Array.from(document.querySelectorAll('.el-cascader-node'))
         .filter(function(e) { return e.offsetParent && e.textContent.trim() === '%s'; })[0];
         if (n) n.click(); return !!n; })()",
      text
    ))
  }
  expect_true(pick("c1"))
  Sys.sleep(0.5)
  expect_true(pick("s2"))
  Sys.sleep(1.5)
  expect_equal(value("csa"), '["c1","s2"]')
  expect_equal(value("study"), '"s2"')
  expect_equal(value("compound"), '"c1"')
  expect_equal(runs(), "1")
  expect_equal(sent()[["csa_changed"]], '["c1","s2"]')
  # the server sets the path: the levels follow, as no event of Element's
  # would tell them
  js("document.querySelector('#set_csa button').click()")
  Sys.sleep(1.5)
  expect_equal(value("csa"), '["c2","s3"]')
  expect_equal(value("compound"), '"c2"')
  expect_equal(value("study"), '"s3"')
  expect_equal(runs(), "2")

  # the tag's close, unasked
  js("document.querySelector('#tg .el-tag__close').click()")
  Sys.sleep(1)
  expect_true("tg_close" %in% names(sent()))

  # a dialog reports closed unasked, not open, opened or close
  js("document.getElementById('open').click()")
  Sys.sleep(1.5)
  js("document.querySelector('#dlg .el-dialog__headerbtn').click()")
  Sys.sleep(1.5)
  s <- sent()
  expect_true("dlg_closed" %in% names(s))
  expect_false(any(c("dlg_open", "dlg_opened", "dlg_close") %in% names(s)))

  # tabs report an added tab unasked, not a click
  js("document.querySelectorAll('#tb .el-tabs__item')[1].click()")
  js("document.querySelector('#tb .el-tabs__new-tab').click()")
  Sys.sleep(1)
  s <- sent()
  expect_true("tb_tab_add" %in% names(s))
  expect_false(any(c("tb_tab_click", "tb_tab_change", "tb_edit") %in% names(s)))
  expect_equal(s[["tb"]], "\"b\"")

  expect_identical(js("JSON.stringify(window.__w)"), "[]")
})
