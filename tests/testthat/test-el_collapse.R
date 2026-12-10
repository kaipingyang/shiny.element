render_html <- function(tag) {
  paste(as.character(htmltools::renderTags(tag)$html), collapse = "")
}

demo_items <- list(
  list(name = "p1", title = "First", content = shiny::tags$p("One")),
  list(name = "p2", title = "Second", content = shiny::tags$p("Two")),
  list(name = "p3", title = "Third", content = "Three", disabled = TRUE)
)

template_of <- function(tag) {
  html <- render_html(tag)
  regmatches(
    html,
    regexpr(
      "<script type=\"text/x-template\" data-shiny-vue-template>[\\s\\S]*?</script>",
      html,
      perl = TRUE
    )
  )
}

# ── markup ────────────────────────────────────────────────────────────────────

test_that("el_collapse: Element's own collapse, a panel per item", {
  tpl <- template_of(el_collapse("c1", items = demo_items))
  expect_match(tpl, '<el-collapse [^>]*v-model="value"')
  expect_equal(
    lengths(regmatches(tpl, gregexpr("<el-collapse-item ", tpl))),
    3L
  )
  # names are what the input reports
  expect_match(tpl, '<el-collapse-item name="p1" title="First">', fixed = TRUE)
  expect_match(tpl, "<p>One</p>", fixed = TRUE)
})

test_that("el_collapse: the open panels are its value, and its input", {
  spec <- vue_spec_of(el_collapse("c1", items = demo_items, value = "p1"))
  expect_equal(spec$input, "value")
  expect_equal(spec$options$data$value, list("p1"))
  # none open: an empty array, which Shiny reports as NULL
  spec <- vue_spec_of(el_collapse("c1", items = demo_items))
  expect_equal(spec$options$data$value, list())
})

test_that("el_collapse: accordion mode caps the open set at one", {
  spec <- vue_spec_of(el_collapse(
    "c1",
    items = demo_items,
    value = c("p1", "p2"),
    accordion = TRUE
  ))
  expect_true(spec$options$data$accordion)
  expect_equal(spec$options$data$value, list("p1"))
  expect_false(
    vue_spec_of(el_collapse("c1", items = demo_items))$options$data$accordion
  )
})

test_that("el_collapse: disabled panels, titles as markup, icons", {
  tpl <- template_of(el_collapse(
    "c1",
    items = list(
      list(name = "a", title = shiny::tags$b("Bold"), content = "x"),
      list(name = "b", title = "B", icon = "CaretRight", disabled = TRUE),
      list(name = "c", title = "C", icon = shiny::tags$i(class = "mine"))
    ),
    expand_icon_position = "left"
  ))
  expect_match(tpl, "<template v-slot:title>\\s*<b>Bold</b>")
  expect_match(
    tpl,
    'name="b" :disabled="true" title="B" icon="CaretRight"',
    fixed = TRUE
  )
  expect_match(tpl, '<template v-slot:icon>\\s*<i class="mine"></i>')
  spec <- vue_spec_of(el_collapse(
    "c1",
    items = demo_items,
    expand_icon_position = "left"
  ))
  expect_equal(spec$options$data$expandIconPosition, "left")
})

test_that("el_collapse: text is shown as it is, not read as a template", {
  tpl <- template_of(el_collapse(
    "c1",
    items = list(list(
      name = "a",
      title = "{{ 1 + 1 }}",
      content = "{{ 7 * 6 }}"
    ))
  ))
  # the title is an attribute, which Vue does not interpolate; text content
  # is in a v-pre span
  expect_match(tpl, 'title="{{ 1 + 1 }}"', fixed = TRUE)
  expect_match(tpl, "<span v-pre>{{ 7 * 6 }}</span>", fixed = TRUE)
})

test_that("el_collapse: a component in a panel is the collapse's child", {
  ui <- el_collapse(
    "c1",
    items = list(list(
      name = "f",
      title = "Filters",
      content = shiny::tagList(el_input("q"), el_switch("live"))
    ))
  )
  expect_equal(nested_in(ui), c("q", "live"))
})

test_that("el_collapse: Shiny UI in a panel is an island", {
  html <- render_html(el_collapse(
    "c1",
    items = list(list(
      name = "a",
      title = "A",
      content = shiny::textInput("t", "T")
    ))
  ))
  expect_match(html, '<shiny-island name="1"></shiny-island>', fixed = TRUE)
  expect_match(html, 'data-shiny-island-of="1"', fixed = TRUE)
})

test_that("el_collapse: before_collapse is Element's prop, a function", {
  spec <- vue_spec_of(el_collapse(
    "c1",
    items = demo_items,
    before_collapse = JS("function(name) { return name !== 'p1'; }")
  ))
  expect_match(spec$options$data$beforeCollapse, "name !== 'p1'", fixed = TRUE)
  expect_true("options.data.beforeCollapse" %in% spec$evals)
  expect_equal(spec$optional$collapse$`before-collapse`, "beforeCollapse")
})

test_that("el_collapse: an empty collapse still renders", {
  tpl <- template_of(el_collapse("c1"))
  expect_match(tpl, "<el-collapse ")
  expect_false(grepl("el-collapse-item", tpl, fixed = TRUE))
})

# ── updates ───────────────────────────────────────────────────────────────────

test_that("update_el_collapse: the open panels and the rest, by id", {
  sent <- NULL
  session <- list(
    ns = function(x) x,
    sendCustomMessage = function(type, msg) {
      sent <<- list(type = type, msg = msg)
    }
  )
  update_el_collapse(
    session,
    "c1",
    value = c("p1", "p2"),
    accordion = TRUE,
    expand_icon_position = "left"
  )
  expect_equal(sent$type, "shinyVueUpdate")
  expect_equal(sent$msg$id, "c1")
  expect_equal(sent$msg$value, list("p1", "p2"))
  expect_true(sent$msg$accordion)
  expect_equal(sent$msg$expandIconPosition, "left")
  # an empty vector closes everything
  update_el_collapse(session, "c1", value = character(0))
  expect_equal(sent$msg$value, list())
})

test_that("update_el_collapse: before_collapse is set, and NA unsets it", {
  sent <- NULL
  session <- list(
    ns = function(x) x,
    sendCustomMessage = function(type, msg) sent <<- msg
  )
  update_el_collapse(
    session,
    "c1",
    before_collapse = JS("function() { return false; }")
  )
  expect_match(sent$beforeCollapse, "return false", fixed = TRUE)
  expect_true("beforeCollapse" %in% sent$.evals)
  update_el_collapse(session, "c1", before_collapse = NA)
  expect_true(is.na(sent$beforeCollapse))
})
