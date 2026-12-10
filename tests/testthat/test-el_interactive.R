library(shiny)
library(shiny.element)

render_html <- function(tag) paste(as.character(tag), collapse = "")

# ── el_tag ────────────────────────────────────────────────────────────────────
test_that("el_tag: renders with label", {
  tag <- el_tag("t1", "My Tag")
  html <- render_html(tag)
  expect_match(html, "el-tag")
  expect_match(html, "My Tag")
})

test_that("el_tag: type attribute", {
  tag <- el_tag("t1", "Success", type = "success")
  html <- render_html(tag)
  expect_match(html, "success")
})

test_that("el_tag: closable attribute", {
  tag <- el_tag("t1", "Close", closable = TRUE)
  html <- render_html(tag)
  expect_match(html, ":closable")
})

test_that("el_tag: click handler fires Shiny.setInputValue", {
  tag <- el_tag("t1", "Tag")
  html <- render_html(tag)
  expect_match(html, "Shiny.setInputValue")
  expect_match(html, "handleClick")
})

test_that("el_tag: close handler fires _close input", {
  tag <- el_tag("t1", "Tag", closable = TRUE)
  html <- render_html(tag)
  expect_match(html, "t1_close")
})

test_that("el_tag: size is bound whether or not it is supplied", {
  tag1 <- el_tag("t1", "T")
  expect_true(binds_attr(tag1, "size"))
  expect_null(vue_data_of(tag1)$size)

  tag2 <- el_tag("t2", "T", size = "small")
  expect_true(binds_attr(tag2, "size"))
})

test_that("update_el_tag: sends correct message", {
  captured <- NULL
  mock_session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- msg
    }
  )
  update_el_tag(mock_session, "t1", label = "New", type = "danger")
  expect_equal(captured$id, "t1")
  expect_equal(captured$label, "New")
  expect_equal(captured$type, "danger")
})

test_that("update_el_tag: only sends provided fields", {
  captured <- NULL
  mock_session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- msg
    }
  )
  update_el_tag(mock_session, "t1", label = "X")
  expect_null(captured$type)
  expect_null(captured$closable)
})

# ── el_alert ─────────────────────────────────────────────────────────────────
test_that("el_alert: renders with title", {
  tag <- el_alert("a1", title = "Success!", type = "success")
  html <- render_html(tag)
  expect_match(html, "el-alert")
  expect_match(html, "Success!")
})

test_that("el_alert: type in Vue data", {
  tag <- el_alert("a1", type = "warning")
  html <- render_html(tag)
  expect_match(html, "warning")
})

test_that("el_alert: description in Vue data when provided", {
  tag <- el_alert("a1", description = "More details")
  html <- render_html(tag)
  expect_match(html, "More details")
})

test_that("el_alert: description is bound and null when not supplied", {
  # Declared and bound even when not supplied: a field missing from the Vue
  # data is not reactive, so the matching update_*() argument would be a
  # silent no-op. NA serialises to JSON null, which Element treats as unset.
  html <- render_html(el_alert("a1", title = "Alert"))
  expect_equal(
    optional_entries(el_alert("a1", title = "Alert"))$description,
    "description"
  )
  expect_match(html, '"description":null', fixed = TRUE)
})

test_that("el_alert: close handler fires _close input", {
  tag <- el_alert("a1")
  html <- render_html(tag)
  expect_match(html, "a1_close")
  expect_match(html, "handleClose")
})

test_that("update_el_alert: sends correct message", {
  captured <- NULL
  mock_session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- msg
    }
  )
  update_el_alert(mock_session, "a1", title = "Updated", type = "error")
  expect_equal(captured$id, "a1")
  expect_equal(captured$title, "Updated")
  expect_equal(captured$type, "error")
})

test_that("update_el_alert: only sends provided fields", {
  captured <- NULL
  mock_session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- msg
    }
  )
  update_el_alert(mock_session, "a1", title = "X")
  expect_null(captured$type)
  expect_null(captured$description)
})

# ── el_collapse ───────────────────────────────────────────────────────────────
test_that("el_collapse: renders items", {
  tag <- el_collapse(
    "c1",
    items = list(
      list(name = "p1", title = "Panel 1", content = tags$p("Content 1")),
      list(name = "p2", title = "Panel 2", content = tags$p("Content 2"))
    )
  )
  html <- render_html(tag)
  expect_match(html, "el-collapse")
  expect_match(html, "el-collapse-item")
  expect_match(html, "Panel 1")
  expect_match(html, "Content 2")
})

test_that("el_collapse: accordion mode in Vue data", {
  tag <- el_collapse("c1", items = list(), accordion = TRUE)
  html <- render_html(tag)
  expect_match(html, "true")
})

test_that("el_collapse: a panel title survives spaces", {
  # It used to be a Vue-bound attribute, where a title containing spaces was
  # evaluated as a JS expression. It is now plain text in the header.
  html <- render_html(el_collapse(
    "c1",
    items = list(list(
      name = "my panel",
      title = "My Title With Spaces",
      content = tags$p("x")
    ))
  ))
  expect_match(html, "My Title With Spaces", fixed = TRUE)
  expect_match(html, 'data-el-name="my panel"', fixed = TRUE)
})

# el_collapse is no longer a Vue component; the rest of its behaviour is
# covered in test-el_collapse.R.

# ── el_rate ───────────────────────────────────────────────────────────────────
test_that("el_rate: renders component", {
  tag <- el_rate("r1", value = 3)
  html <- render_html(tag)
  expect_match(html, "el-rate")
})

test_that("el_rate: value in Vue data", {
  tag <- el_rate("r1", value = 4)
  html <- render_html(tag)
  expect_match(html, "\"value\":4")
})

test_that("el_rate: allow_half", {
  tag <- el_rate("r1", allow_half = TRUE)
  html <- render_html(tag)
  expect_match(html, "allowHalf")
  expect_match(html, "true")
})

test_that("el_rate: change handler", {
  tag <- el_rate("r1")
  html <- render_html(tag)
  expect_match(html, "handleChange")
})

test_that("update_el_rate: sends value", {
  captured <- NULL
  mock_session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- msg
    }
  )
  update_el_rate(mock_session, "r1", value = 4)
  expect_equal(captured$value, 4)
})

test_that("update_el_rate: sends disabled", {
  captured <- NULL
  mock_session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- msg
    }
  )
  update_el_rate(mock_session, "r1", disabled = TRUE)
  expect_true(captured$disabled)
})

# ── el_input_number ───────────────────────────────────────────────────────────
test_that("el_input_number: renders component", {
  tag <- el_input_number("n1", value = 5, min = 0, max = 100)
  html <- render_html(tag)
  expect_match(html, "el-input-number")
})

test_that("el_input_number: value in Vue data", {
  tag <- el_input_number("n1", value = 42)
  html <- render_html(tag)
  expect_match(html, "\"value\":42")
})

test_that("el_input_number: step attribute", {
  tag <- el_input_number("n1", step = 5)
  html <- render_html(tag)
  expect_match(html, "\"step\":5")
})

test_that("el_input_number: precision is bound whether or not it is supplied", {
  tag1 <- el_input_number("n1")
  expect_true(binds_attr(tag1, "precision"))
  expect_null(vue_data_of(tag1)$precision)

  tag2 <- el_input_number("n2", precision = 2)
  expect_true(binds_attr(tag2, "precision"))
})

test_that("el_input_number: an infinite bound is Element's Infinity", {
  tag <- el_input_number("n1")
  html <- render_html(tag)
  expect_match(html, '"min":"-Infinity"', fixed = TRUE)
  expect_match(html, '"max":"Infinity"', fixed = TRUE)
  expect_match(html, "options.data.min", fixed = TRUE)
  expect_no_match(html, "e308", fixed = TRUE)

  captured <- NULL
  mock_session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- msg
    }
  )
  update_el_input_number(mock_session, "n1", min = 0, max = Inf)
  expect_equal(captured$min, 0)
  expect_s3_class(captured$max, "JS_EVAL")
  expect_equal(as.character(captured$max), "Infinity")
})

test_that("update_el_input_number: sends fields", {
  captured <- NULL
  mock_session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- msg
    }
  )
  update_el_input_number(mock_session, "n1", value = 10, disabled = TRUE)
  expect_equal(captured$value, 10)
  expect_true(captured$disabled)
})
