render_html <- function(tag) {
  paste(as.character(htmltools::renderTags(tag)$html), collapse = "")
}

demo_tabs <- list(
  list(name = "a", label = "First", content = shiny::tags$p("One")),
  list(name = "b", label = "Second", content = shiny::tags$p("Two")),
  list(name = "c", label = "Third", content = "Three", disabled = TRUE)
)

template_of <- function(tag) {
  regmatches(
    render_html(tag),
    regexpr(
      "<script type=\"text/x-template\" data-shiny-vue-template>[\\s\\S]*?</script>",
      render_html(tag),
      perl = TRUE
    )
  )
}
panes_of <- function(tag) vue_spec_of(tag)$options$data$panes

# ── markup ────────────────────────────────────────────────────────────────────

test_that("el_tabs: Element's own tabs, a pane per tab", {
  tpl <- template_of(el_tabs("t1", tabs = demo_tabs))
  expect_match(tpl, '<el-tabs [^>]*v-model="selected"')
  expect_match(tpl, '<el-tab-pane v-for="p in panes"', fixed = TRUE)
  expect_match(
    tpl,
    "<shiny-island :name=\"&#39;tab:&#39; + p.name\">",
    fixed = TRUE
  )
  p <- panes_of(el_tabs("t1", tabs = demo_tabs))
  expect_equal(vapply(p, `[[`, "", "name"), c("a", "b", "c"))
  expect_equal(vapply(p, `[[`, "", "label"), c("First", "Second", "Third"))
  expect_equal(vapply(p, `[[`, TRUE, "disabled"), c(FALSE, FALSE, TRUE))
})

test_that("el_tabs: each tab's content is an island of its pane's name", {
  html <- render_html(el_tabs("t1", tabs = demo_tabs))
  holder <- sub(".*data-shiny-vue-islands", "", html)
  expect_match(holder, 'data-shiny-island-of="tab:a"[^>]*>\\s*<p>One</p>')
  expect_match(holder, 'data-shiny-island-of="tab:c"[^>]*>\\s*Three')
})

test_that("el_tabs: the selected tab is its value; the first by default", {
  expect_equal(
    vue_spec_of(el_tabs("t1", tabs = demo_tabs))$options$data$selected,
    "a"
  )
  expect_equal(
    vue_spec_of(el_tabs(
      "t1",
      tabs = demo_tabs,
      selected = "b"
    ))$options$data$selected,
    "b"
  )
  # an unknown one falls back to the first
  expect_equal(
    vue_spec_of(el_tabs(
      "t1",
      tabs = demo_tabs,
      selected = "zz"
    ))$options$data$selected,
    "a"
  )
  # value is Element's name for it
  expect_equal(
    vue_spec_of(el_tabs(
      "t1",
      tabs = demo_tabs,
      value = "b"
    ))$options$data$selected,
    "b"
  )
  expect_equal(vue_spec_of(el_tabs("t1", tabs = demo_tabs))$input, "selected")
})

test_that("el_tabs: type, position, closable, addable, stretch are fields", {
  d <- vue_spec_of(el_tabs(
    "t1",
    tabs = demo_tabs,
    type = "card",
    tab_position = "left",
    closable = TRUE,
    stretch = TRUE
  ))$options$data
  expect_equal(d$type, "card")
  expect_equal(d$tabPosition, "left")
  expect_true(d$closable)
  expect_false(d$addable)
  expect_true(d$stretch)
  # plain tabs: Element's empty type
  expect_equal(
    vue_spec_of(el_tabs("t1", tabs = demo_tabs))$options$data$type,
    ""
  )
  # editable is closable and addable together
  d <- vue_spec_of(el_tabs(
    "t1",
    tabs = demo_tabs,
    editable = TRUE
  ))$options$data
  expect_true(d$closable && d$addable)
})

test_that("el_tabs: a tab closable on its own, a lazy one, a label of markup", {
  p <- panes_of(el_tabs(
    "t1",
    tabs = list(
      list(name = "a", label = "A", closable = TRUE),
      list(
        name = "b",
        label = shiny::tags$b("Bold"),
        lazy = TRUE,
        content = el_switch("sw")
      )
    )
  ))
  expect_true(p[[1]]$closable)
  expect_false(p[[2]]$closable)
  expect_true(p[[2]]$lazy)
  expect_null(p[[2]]$label)
  expect_equal(p[[2]]$labelHtml, "<b>Bold</b>")
  # a lazy tab's content waits in a template, drawn when first shown
  html <- render_html(el_tabs(
    "t1",
    tabs = list(list(
      name = "b",
      label = "B",
      lazy = TRUE,
      content = el_switch("sw")
    ))
  ))
  expect_match(
    html,
    'data-shiny-island-of="tab:b"[^>]*>\\s*<template data-shiny-vue-lazy>'
  )
})

test_that("el_tabs: before_leave and add_icon are Element's props", {
  spec <- vue_spec_of(el_tabs(
    "t1",
    tabs = demo_tabs,
    before_leave = JS("function(to, from) { return to !== 'c'; }"),
    add_icon = "CirclePlus"
  ))
  expect_match(spec$options$data$beforeLeave, "to !== 'c'", fixed = TRUE)
  expect_true("options.data.beforeLeave" %in% spec$evals)
  expect_equal(spec$options$data$addIcon, "CirclePlus")
  expect_setequal(names(spec$optional$tabs), c("before-leave", "add-icon"))
})

test_that("el_tabs: Element's events, tab-remove and tab-add unasked", {
  tpl <- template_of(el_tabs("t1", tabs = demo_tabs))
  # closing a tab takes it off the page, and tells the server
  expect_match(
    tpl,
    "@tab-remove=\"(...a) =&gt; { elRemoveTab(...a); svEmitTabRemove(...a); }\"",
    fixed = TRUE
  )
  expect_match(tpl, '@tab-add="svEmitTabAdd"', fixed = TRUE)
  expect_false(grepl("@tab-click", tpl, fixed = TRUE))
  tpl <- template_of(el_tabs(
    "t1",
    tabs = demo_tabs,
    events = c("tab_click", "edit")
  ))
  expect_match(tpl, "@tab-click=", fixed = TRUE)
  expect_match(tpl, "@edit=", fixed = TRUE)
  m <- vue_spec_of(el_tabs(
    "t1",
    tabs = demo_tabs,
    events = "tab_click"
  ))$options$methods
  expect_match(m$svEmitTabClick, "pane.paneName", fixed = TRUE)
})

test_that("el_tabs: an empty tabset still renders", {
  expect_match(template_of(el_tabs("t1")), "<el-tabs ")
  expect_equal(panes_of(el_tabs("t1")), list())
})

# ── server ────────────────────────────────────────────────────────────────────

mock_session <- function() {
  env <- new.env()
  env$sent <- list()
  list(
    env = env,
    ns = function(x) x,
    sendCustomMessage = function(type, msg) {
      env$sent[[length(env$sent) + 1]] <- list(type = type, msg = msg)
    },
    sendInsertUI = function(selector, multiple, where, content) {
      env$sent[[length(env$sent) + 1]] <- list(
        type = "insertUI",
        selector = selector,
        where = where,
        html = content$html
      )
    }
  )
}

test_that("update_el_tabs: the selection and the look, by id", {
  s <- mock_session()
  update_el_tabs(
    s,
    "t1",
    selected = "b",
    type = NA,
    tab_position = "left",
    editable = TRUE,
    add_icon = "CirclePlus"
  )
  m <- s$env$sent[[1]]$msg
  expect_equal(s$env$sent[[1]]$type, "shinyVueUpdate")
  expect_equal(m$id, "t1")
  expect_equal(m$selected, "b")
  expect_equal(m$type, "")
  expect_equal(m$tabPosition, "left")
  expect_true(m$closable && m$addable)
  expect_equal(m$addIcon, "CirclePlus")
})

test_that("insert_el_tab: the content into the host, then the tab", {
  s <- mock_session()
  insert_el_tab(s, "t1", "n", label = "New", content = shiny::tags$p("new"))
  ins <- s$env$sent[[1]]
  expect_equal(ins$type, "insertUI")
  expect_equal(ins$selector, "#t1")
  expect_equal(ins$where, "beforeEnd")
  expect_match(ins$html, 'data-shiny-island-of="tab:n"', fixed = TRUE)
  m <- s$env$sent[[2]]$msg
  expect_equal(m$.edit$op, "insert")
  expect_equal(m$.edit$field, "panes")
  expect_equal(m$.edit$rows[[1]]$name, "n")
  expect_equal(m$.edit$rows[[1]]$label, "New")
  expect_equal(m$selected, "n")
  # an id with a dot is escaped in the selector
  s <- mock_session()
  insert_el_tab(s, "a.b", "n")
  expect_equal(s$env$sent[[1]]$selector, "#a\\.b")
})

test_that("remove_el_tab: the tab deleted from the panes by name", {
  s <- mock_session()
  remove_el_tab(s, "t1", "b")
  m <- s$env$sent[[1]]$msg
  expect_equal(m$.edit$op, "delete")
  expect_equal(m$.edit$field, "panes")
  expect_equal(m$.edit$key, "name")
  expect_equal(as.character(m$.edit$at), "b")
})
