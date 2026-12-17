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

test_that("children read as htmltools reads a tag's: NULL dropped, lists spliced", {
  count <- function(x, tag) {
    h <- paste(as.character(x), collapse = "")
    lengths(regmatches(h, gregexpr(tag, h)))
  }
  # a child, then the children lapply() made
  expect_equal(
    count(
      el_menu(
        "m",
        el_menu_item("A", "a"),
        lapply(1:2, function(i) el_menu_item(paste(i), paste(i)))
      ),
      "<el-menu-item "
    ),
    3
  )
  # the same in a collapse, which drew an empty panel and lost the rest
  expect_equal(
    count(
      el_collapse(
        "c",
        el_collapse_item("T", "x", name = "a"),
        lapply(1:2, function(i) {
          el_collapse_item(paste(i), "y", name = paste(i))
        })
      ),
      "<el-collapse-item "
    ),
    3
  )
  # a child left out by a condition
  expect_equal(
    count(el_steps("s", el_step("A"), if (FALSE) el_step("B")), "<el-step "),
    1
  )
  # labels and contents beside an item
  expect_equal(
    count(
      el_descriptions("d", c(Name = "Ada"), el_descriptions_item("Age", "3")),
      "<el-descriptions-item"
    ),
    2
  )
  # a binding where the id goes is the children
  expect_no_error(el_timeline(v_bind("$vueStore.s.log")))
  # a tag is not a child, and the message says so
  expect_error(el_menu("m", el_menu_item("A", "a"), tags$div()), "not a tag")
})

test_that("the deprecation says when the old argument goes", {
  w <- tryCatch(
    {
      withr::local_options(lifecycle_verbosity = "warning")
      el_menu("m", items = list(el_menu_item("A", "a")))
      NULL
    },
    warning = function(w) conditionMessage(w)
  )
  expect_match(w, "goes in 0.5.0", fixed = TRUE)
})
