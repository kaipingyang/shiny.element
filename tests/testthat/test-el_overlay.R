render_html <- function(tag) {
  paste(as.character(htmltools::renderTags(tag)$html), collapse = "")
}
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
data_of <- function(tag) vue_spec_of(tag)$options$data

# ── markup ────────────────────────────────────────────────────────────────────

test_that("el_dialog and el_drawer are Element's own, open as their value", {
  for (f in list(el_dialog, el_drawer)) {
    ui <- f("o", title = "T", content = shiny::tags$p("body"))
    tpl <- template_of(ui)
    expect_match(
      tpl,
      '<el-(dialog|drawer) [^>]*v-model="visible" :title="title"'
    )
    expect_match(tpl, "<p>body</p>", fixed = TRUE)
    spec <- vue_spec_of(ui)
    expect_equal(spec$input, "visible")
    expect_false(spec$options$data$visible)
    expect_equal(spec$options$data$title, "T")
    expect_true(data_of(f("o", visible = TRUE))$visible)
  }
})

test_that("Element's props travel as props, under Element's names", {
  spec <- vue_spec_of(el_dialog(
    "d",
    width = "600px",
    top = "8vh",
    fullscreen = TRUE,
    modal = FALSE,
    close_on_click_modal = FALSE,
    center = TRUE,
    append_to_body = TRUE,
    destroy_on_close = TRUE,
    draggable = TRUE,
    close_icon = "CircleClose",
    z_index = 3000,
    transition = "fade"
  ))
  d <- spec$options$data
  expect_equal(d$width, "600px")
  expect_equal(d$top, "8vh")
  expect_true(d$fullscreen)
  expect_false(d$modal)
  expect_false(d$closeOnClickModal)
  expect_true(d$center)
  expect_true(d$appendToBody)
  expect_true(d$destroyOnClose)
  expect_true(d$draggable)
  expect_equal(d$closeIcon, "CircleClose")
  expect_equal(d$zIndex, 3000)
  expect_equal(d$transition, "fade")
  expect_equal(spec$optional$dialog$`close-on-click-modal`, "closeOnClickModal")
  # left NULL: Element's default, or a config provider's
  expect_true(
    is.null(data_of(el_dialog("d"))$alignCenter) ||
      is.na(data_of(el_dialog("d"))$alignCenter)
  )
  d <- data_of(el_drawer(
    "dr",
    direction = "ttb",
    size = "40%",
    resizable = TRUE
  ))
  expect_equal(d$direction, "ttb")
  expect_equal(d$size, "40%")
  expect_true(d$resizable)
})

test_that("a title of markup is Element's header slot, a footer its own", {
  tpl <- template_of(el_dialog(
    "d",
    title = shiny::tags$b("Bold"),
    footer = el_button("ok", "OK")
  ))
  expect_match(
    tpl,
    '<template v-slot:header>\\s*<span role="heading" class="el-dialog__title">\\s*<b>Bold</b>'
  )
  expect_match(tpl, '<template v-slot:footer>\\s*<shiny-vue-host of="ok">')
  expect_equal(data_of(el_dialog("d", title = shiny::tags$b("Bold")))$title, "")
  tpl <- template_of(el_drawer("dr", title = shiny::tags$i("I")))
  expect_match(tpl, 'class="el-drawer__title"', fixed = TRUE)
})

test_that("text is shown as it is; components are children, Shiny UI islands", {
  expect_match(
    template_of(el_dialog("d", content = "{{ 7 * 6 }}")),
    "<span v-pre>{{ 7 * 6 }}</span>",
    fixed = TRUE
  )
  ui <- el_drawer(
    "dr",
    content = shiny::tagList(el_input("q"), shiny::textInput("t", "T"))
  )
  expect_equal(nested_in(ui), "q")
  expect_match(render_html(ui), 'data-shiny-island-of="1"', fixed = TRUE)
})

test_that("custom_class is the panel's class", {
  expect_match(
    template_of(el_dialog("d", custom_class = "mine")),
    '<el-dialog [^>]*class="mine"'
  )
})

test_that("before_close is Element's prop, a function", {
  spec <- vue_spec_of(el_dialog(
    "d",
    before_close = JS("function(done) { done(); }")
  ))
  expect_match(spec$options$data$beforeClose, "done()", fixed = TRUE)
  expect_true("options.data.beforeClose" %in% spec$evals)
})

test_that("closed is reported unasked; the other events when asked", {
  tpl <- template_of(el_dialog("d"))
  expect_match(tpl, '@closed="svEmitClosed"', fixed = TRUE)
  expect_false(grepl("@open=", tpl, fixed = TRUE))
  tpl <- template_of(el_drawer("dr", events = c("open", "opened")))
  expect_match(tpl, '@open="svEmitOpen"', fixed = TRUE)
  expect_match(tpl, "svEmitOpened(...a)", fixed = TRUE)
})

test_that("a binding of visible is the spec's, as any component's", {
  b <- vue_spec_of(el_dialog("d", visible = v_model("$vueStore.ui.open")))$bound
  expect_equal(b$visible, list(expr = "$vueStore.ui.open", model = TRUE))
})

# ── updates ───────────────────────────────────────────────────────────────────

test_that("update_el_dialog / update_el_drawer: fields and props by id", {
  sent <- NULL
  s <- list(ns = function(x) x, sendCustomMessage = function(type, msg) {
    sent <<- list(type = type, msg = msg)
  })
  update_el_dialog(
    s,
    "d",
    visible = TRUE,
    title = "New",
    width = "80%",
    draggable = NA,
    close_icon = "CircleClose"
  )
  expect_equal(sent$type, "shinyVueUpdate")
  expect_equal(sent$msg$id, "d")
  expect_true(sent$msg$visible)
  expect_equal(sent$msg$title, "New")
  expect_equal(sent$msg$width, "80%")
  expect_true(is.na(sent$msg$draggable))
  expect_equal(sent$msg$closeIcon, "CircleClose")
  update_el_drawer(s, "dr", visible = FALSE, direction = "btt", size = "50%")
  expect_false(sent$msg$visible)
  expect_equal(sent$msg$direction, "btt")
  expect_equal(sent$msg$size, "50%")
  expect_error(update_el_drawer(s, "dr", direction = "up"), "should be one of")
})
