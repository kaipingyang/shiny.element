# The components holding items take them in `...`, as Element nests them;
# the old list argument is soft-deprecated.

html_of <- function(x) paste(as.character(htmltools::as.tags(x)), collapse = "")

test_that("children in ... draw as the old list did", {
  rlang::local_options(lifecycle_verbosity = "quiet")
  items <- list(el_menu_item("A", "1"), el_menu_item("B", "2"))
  new <- html_of(el_menu("m", el_menu_item("A", "1"), el_menu_item("B", "2")))
  expect_identical(new, html_of(el_menu("m", items = items)))
  # one list of them, as a list built in code
  expect_identical(new, html_of(el_menu("m", items)))
  # trigger_label before the children
  d <- html_of(el_dropdown("d", "Act", el_dropdown_item("a", "A")))
  expect_match(d, "Act", fixed = TRUE)
  expect_identical(
    d,
    html_of(el_dropdown("d", "Act", items = list(el_dropdown_item("a", "A"))))
  )
  # a named vector of descriptions, the old form
  expect_match(html_of(el_descriptions("x", c(Name = "Ann"))), "Ann")
})

test_that("a child where the id goes is a child; the id is made", {
  b <- el_breadcrumb(el_breadcrumb_item("Home"), el_breadcrumb_item("Here"))
  h <- html_of(b)
  expect_match(h, "Home", fixed = TRUE)
  expect_match(h, "Here", fixed = TRUE)
  d <- el_dropdown(el_dropdown_item("a", "A"), el_dropdown_item("b", "B"))
  expect_match(html_of(d), "Dropdown", fixed = TRUE)
})

test_that("the old argument warns, and not with children too", {
  rlang::local_options(lifecycle_verbosity = "warning")
  expect_warning(
    el_tabs("t", tabs = list(el_tab_pane("A", "a"))),
    "deprecated as of shiny.element 0.4.0"
  )
  expect_warning(el_steps("s", steps = list(el_step("x"))), "`...`")
  expect_error(
    suppressWarnings(el_anchor(
      "a",
      el_anchor_link("x", "#x"),
      links = list(el_anchor_link("y", "#y"))
    )),
    "not both"
  )
})

test_that("a misspelt argument is not taken for a child", {
  expect_error(
    el_menu("m", el_menu_item("A", "1"), defualt_active = "1"),
    "no argument `defualt_active`"
  )
})

test_that("one plain named list is one child, but descriptions' labels", {
  one <- html_of(el_collapse("c", list(name = "p", title = "Panel P")))
  expect_match(one, "Panel P", fixed = TRUE)
  d <- html_of(el_descriptions("d", list(Name = "Ann", Age = "36")))
  expect_match(d, "Ann", fixed = TRUE)
  expect_match(d, "Age", fixed = TRUE)
})
