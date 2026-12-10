# A dialog's and a drawer's content is rendered on first open, as Element
# does: the components inside must report and take updates before it, and
# shinyjs must still hide and show the overlays.

test_that("components in a never-opened overlay report and take updates", {
  skip_if_no_browser()
  skip_if_not_installed("shinyjs")
  app <- testthat::test_path("apps", "closed-overlays.R")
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
  b <- chromote::ChromoteSession$new(width = 1000, height = 800)
  on.exit(try(b$close(), silent = TRUE), add = TRUE)
  b$Page$addScriptToEvaluateOnNewDocument(paste0(
    "window.__logs = [];",
    "['warn','error'].forEach(function(k){ var f = console[k];",
    " console[k] = function(){ window.__logs.push(",
    "  Array.prototype.join.call(arguments, ' ')); f.apply(console, arguments); };",
    "});"
  ))
  js <- function(x) b$Runtime$evaluate(x, awaitPromise = TRUE)$result$value
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(sprintf("http://127.0.0.1:%d/", port), wait_ = FALSE)
  b$wait_for(loaded)
  Sys.sleep(3)
  vals <- function() {
    txt <- strsplit(js("document.getElementById('vals').innerText"), "\n")[[1]]
    stats::setNames(
      trimws(sub("^[^=]*=", "", txt)),
      trimws(sub("=.*", "", txt))
    )
  }
  click <- function(id, wait = 1.5) {
    js(sprintf("document.getElementById('%s').click()", id))
    Sys.sleep(wait)
  }

  # ── never opened: the content is not drawn, the inputs report anyway
  expect_false(js("!!document.querySelector('#dlg_in_container input')"))
  expect_equal(vals()[["dlg_in"]], "first")
  expect_equal(vals()[["drw_num"]], "3")

  # ── an update before the first open is held and reported
  click("upd")
  expect_equal(vals()[["dlg_in"]], "updated")
  expect_equal(vals()[["drw_num"]], "7")

  # ── opened: the components show the updated values
  click("open_dlg", 2)
  expect_equal(
    js("document.querySelector('#dlg_in_container input').value"),
    "updated"
  )
  click("open_drw", 2)
  expect_equal(
    js("document.querySelector('#drw_num_container input').value"),
    "7"
  )

  # ── shinyjs::hide() and show() on the overlays' hosts
  visible <- function(id) {
    js(sprintf(
      paste0(
        "(function(){ var o = document.querySelector('#%s .el-overlay');",
        " return !!o && o.getClientRects().length > 0; })()"
      ),
      id
    ))
  }
  expect_true(visible("dlg"))
  expect_true(visible("drw"))
  click("hide_dlg")
  click("hide_drw")
  expect_false(visible("dlg"))
  expect_false(visible("drw"))
  click("show_dlg")
  click("show_drw")
  expect_true(visible("dlg"))
  expect_true(visible("drw"))

  expect_length(js("JSON.stringify(window.__logs)") |> jsonlite::fromJSON(), 0)
})
