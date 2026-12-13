# el_table_v2(): its selection column, editable columns and rows changed by
# key, in a live page.

test_that("table v2 edits, ticks rows and changes rows by key", {
  skip_if_no_browser()
  app <- testthat::test_path("apps", "table-v2-edit.R")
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
  b <- chromote::ChromoteSession$new(width = 1000, height = 900)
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
  # the cells of a table's rows, as text, row by row
  rows <- function(id) {
    js(sprintf(
      paste0(
        "Array.from(document.querySelectorAll('#%s .el-table-v2__body .el-table-v2__row'))",
        ".map(function(r){ return Array.from(r.querySelectorAll('.el-table-v2__row-cell'))",
        ".map(function(c){ return c.innerText.trim(); }).join('|'); }).join('\\n')"
      ),
      id
    ))
  }
  # the row whose cells hold `text`: its element, by index of the row
  row_js <- function(id, text) {
    sprintf(
      paste0(
        "Array.from(document.querySelectorAll('#%s .el-table-v2__body .el-table-v2__row'))",
        ".find(function(r){ return r.innerText.indexOf('%s') >= 0; })"
      ),
      id,
      text
    )
  }
  tick <- function(id, text) {
    js(sprintf("%s.querySelector('.el-checkbox').click()", row_js(id, text)))
    Sys.sleep(1)
  }
  dbl <- function(id, text, cell) {
    js(sprintf(
      paste0(
        "(function(){ var c = %s.querySelectorAll('.el-table-v2__row-cell')[%d]",
        ".querySelector('.el-table-v2-edit-cell'); ",
        "c.dispatchEvent(new MouseEvent('dblclick', {bubbles: true})); })()"
      ),
      row_js(id, text),
      cell
    ))
    Sys.sleep(0.5)
  }
  type <- function(value) {
    js(sprintf(
      paste0(
        "(function(){ var i = document.activeElement; i.value = '%s'; ",
        "i.dispatchEvent(new Event('input', {bubbles: true})); ",
        "i.dispatchEvent(new KeyboardEvent('keydown', {key: 'Enter', bubbles: true})); })()"
      ),
      value
    ))
    Sys.sleep(1.5)
  }

  expect_equal(rows("t"), "|a|1|x\n|b|2|y\n|c|3|x")

  # ── an edit shows at once and is reported by the row's key
  dbl("t", "b", 1)
  expect_true(js("document.activeElement.tagName === 'INPUT'"))
  type("bb")
  expect_equal(
    jsonlite::fromJSON(vals()[["edit"]]),
    list(row = "k2", column = "title", value = "bb", old = "b")
  )
  expect_match(rows("t"), "|bb|2|y", fixed = TRUE)

  # ── a refused edit is put back by update_el_table_v2(replace =, at =)
  dbl("t", "bb", 1)
  type("bad")
  expect_match(rows("t"), "|bb|2|y", fixed = TRUE)

  # ── a number edit
  dbl("t", "bb", 2)
  type("7")
  expect_equal(jsonlite::fromJSON(vals()[["edit"]])$value, 7)

  # ── one row's field from the server, the others kept
  click("row")
  expect_match(rows("t"), "|srv|3|x", fixed = TRUE)

  # ── selection: a row, then all, then none; the header indeterminate
  tick("t", "a")
  expect_equal(vals()[["sel"]], "k1")
  expect_true(js(
    "!!document.querySelector('#t .el-table-v2__header .el-checkbox .is-indeterminate')"
  ))
  js("document.querySelector('#t .el-table-v2__header .el-checkbox').click()")
  Sys.sleep(1)
  expect_equal(vals()[["sel"]], "k1,k2,k3")
  js("document.querySelector('#t .el-table-v2__header .el-checkbox').click()")
  Sys.sleep(1)
  expect_equal(vals()[["sel"]], "")

  # ── ticked keys stay when the data is replaced
  tick("t", "a")
  click("subset")
  expect_equal(rows("t"), "|b|2|y\n|c|3|x")
  tick("t", "c")
  expect_equal(vals()[["sel"]], "k1,k3")

  # ── selected = from the server
  click("pick")
  expect_equal(vals()[["sel"]], "k3")
  expect_true(js(sprintf(
    "!!%s.querySelector('.el-checkbox.is-checked')",
    row_js("t", "c")
  )))

  # ── insert before a key, delete by key
  click("ins")
  expect_equal(rows("t"), "|z|0|y\n|b|2|y\n|c|3|x")
  click("del")
  expect_equal(rows("t"), "|z|0|y\n|b|2|y")

  # ── a tree: a parent ticks its rows; reported with them
  tick("tr", "P1")
  expect_equal(vals()[["tree"]], "c11,c12,p1")
  # one child of P2: P2 half ticked, not reported
  tick("tr", "C21")
  expect_equal(vals()[["tree"]], "c11,c12,c21,p1")
  expect_true(js(sprintf(
    "!!%s.querySelector('.el-checkbox .is-indeterminate')",
    row_js("tr", "P2")
  )))
  # the other child: P2 ticked
  tick("tr", "C22")
  expect_equal(vals()[["tree"]], "c11,c12,c21,c22,p1,p2")
  # a child changed by key, in the tree
  click("child")
  expect_match(rows("tr"), "C22!", fixed = TRUE)

  expect_length(jsonlite::fromJSON(js("JSON.stringify(window.__logs)")), 0)
})
