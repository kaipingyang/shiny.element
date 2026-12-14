# Every update_*() message field has to name a field that really exists in the
# component's Vue data.
#
# The shared updater in el-update.js assigns by key, so a mismatch is refused
# and warned about rather than silently doing nothing -- but it is better to
# catch it here. Two mismatches were shipped before this check existed:
# update_el_table() sent `data` while the Vue field is `tableData`, and nine
# fields across six components were only added to the Vue data when the user
# passed them at construction time, leaving the corresponding update argument
# inert for everyone else.

vue_data_keys <- function(tag) {
  html <- paste(as.character(htmltools::renderTags(tag)$html), collapse = "")
  m <- regmatches(
    html,
    regexpr('application/json"[^>]*>.*?</script>', html, perl = TRUE)
  )
  if (!length(m)) {
    return(character(0))
  }
  json <- sub("</script>$", "", sub('^application/json"[^>]*>', "", m))
  options <- jsonlite::fromJSON(json, simplifyVector = FALSE)$options
  # and the fields its shinyVueReceive takes ('x' in d)
  receive <- paste(unlist(options$methods$shinyVueReceive), collapse = "")
  taken <- regmatches(receive, gregexpr("'([A-Za-z]+)' in d", receive))[[1]]
  c(names(options$data), sub("'([A-Za-z]+)' in d", "\\1", taken))
}

capture_update <- function(fn, args) {
  captured <- NULL
  session <- list(
    ns = function(id) id,
    userData = new.env(),
    sendCustomMessage = function(type, msg) captured <<- msg
  )
  do.call(fn, c(list(session = session, id = "x"), args))
  setdiff(names(captured), "id")
}

# Each entry: the update function, a UI call, and the arguments to fill in.
# NULL args means "pass 1 for every optional argument".
#
# el_collapse, el_tabs, el_dialog and el_drawer are absent on purpose: they are
# rendered as markup driven by Shiny input bindings, not Vue instances, so they
# have no Vue data to check against. Their update functions send input messages
# and are covered in their own test files.
cases <- list(
  list("update_el_input", quote(el_input("x"))),
  list("update_el_select", quote(el_select("x", choices = c(A = "a")))),
  list("update_el_switch", quote(el_switch("x"))),
  list("update_el_slider", quote(el_slider("x"))),
  list("update_el_rate", quote(el_rate("x"))),
  list(
    "update_el_radio_group",
    quote(el_radio_group("x", choices = c(A = "a")))
  ),
  list(
    "update_el_checkbox_group",
    quote(el_checkbox_group("x", choices = c(A = "a")))
  ),
  list("update_el_input_number", quote(el_input_number("x"))),
  list("update_el_date_picker", quote(el_date_picker("x"))),
  list("update_el_color_picker", quote(el_color_picker("x"))),
  list("update_el_cascader", quote(el_cascader("x"))),
  list("update_el_pagination", quote(el_pagination("x", total = 10))),
  list(
    "update_el_steps",
    quote(el_steps("x", steps = list(list(title = "S"))))
  ),
  list(
    "update_el_calendar",
    quote(el_calendar("x")),
    list(
      value = "2026-01-01",
      range = c("2026-01-01", "2026-01-31"),
      controller_type = "select",
      events = data.frame(date = "2026-01-02", title = "a"),
      editable = TRUE
    )
  ),
  list("update_el_alert", quote(el_alert("x"))),
  list("update_el_button", quote(el_button("x"))),
  list("update_el_tag", quote(el_tag("x"))),
  list("update_el_progress", quote(el_progress("x"))),
  list("update_el_checkbox", quote(el_checkbox("x", "Agree"))),
  list("update_el_link", quote(el_link("More", id = "x"))),
  list("update_el_badge", quote(el_badge(value = 1, id = "x"))),
  list(
    "update_el_dropdown",
    quote(el_dropdown("x", items = list(list(command = "c", label = "L"))))
  ),
  list(
    "update_el_table",
    quote(el_table(id = "x", data = head(iris, 2))),
    list(data = head(iris, 3), border = FALSE, selection = TRUE)
  )
)

for (case in cases) {
  local({
    fn_name <- case[[1]]
    ui_call <- case[[2]]
    args <- if (length(case) > 2) case[[3]] else NULL

    test_that(paste(fn_name, "only sends fields the component declares"), {
      fn <- get(fn_name, envir = asNamespace("shiny.element"))
      keys <- vue_data_keys(eval(ui_call))
      expect_gt(length(keys), 0)

      if (is.null(args)) {
        args <- stats::setNames(
          as.list(rep(
            1,
            length(setdiff(names(formals(fn)), c("session", "id", "...")))
          )),
          setdiff(names(formals(fn)), c("session", "id", "..."))
        )
      }
      sent <- capture_update(fn, args)
      expect_gt(length(sent), 0)
      # .label and .error are the bridge's own keys, drawn around the
      # component rather than assigned to it
      expect_equal(
        setdiff(sent[!startsWith(sent, ".")], keys),
        character(0),
        info = paste(fn_name, "sends fields absent from the Vue data")
      )
    })
  })
}

test_that("fields that can be updated are declared even when not supplied", {
  # These were conditional: absent from the Vue data unless the user passed
  # them at construction, which made their update argument a no-op.
  expect_true(all(c("size", "placeholder") %in% vue_data_keys(el_input("x"))))
  expect_true(
    "placeholder" %in% vue_data_keys(el_select("x", choices = c(A = "a")))
  )
  expect_true("placeholder" %in% vue_data_keys(el_date_picker("x")))
  expect_true(all(
    c("min", "max") %in%
      vue_data_keys(el_checkbox_group("x", choices = c(A = "a")))
  ))
  expect_true(all(c("status", "color") %in% vue_data_keys(el_progress("x"))))
  expect_true("description" %in% vue_data_keys(el_alert("x")))
  expect_true("range" %in% vue_data_keys(el_calendar("x")))
})

test_that("an unsupplied field serialises as JSON null, which Element treats as unset", {
  html <- paste(as.character(el_input("x")), collapse = "")
  expect_match(html, '"placeholder":null', fixed = TRUE)
  expect_match(html, '"size":null', fixed = TRUE)
})

# ── widget mount points take up no room before JS runs ────────────────────────

test_that("the component is its host: id, no box of its own, no placeholder", {
  # The vueR htmlwidget rendered a 960x500 box until its script ran -- the
  # showcase page was 3215px tall against 1462px once mounted -- and the id sat
  # on that box rather than on the component, out of reach of shinyjs and
  # removeUI(). The host now carries the id and generates no box.
  for (tag in list(
    el_input("x"),
    el_select("x", choices = c(A = "a")),
    el_button("x"),
    el_table(id = "x", data = head(iris, 2)),
    el_form(id = "x")
  )) {
    html <- paste(as.character(htmltools::renderTags(tag)$html), collapse = "")
    expect_match(
      html,
      '<div id="x" data-shiny-vue style="display: contents">',
      fixed = TRUE
    )
    expect_false(grepl("html-widget", html, fixed = TRUE))
  }
})

# ── optional props fall back to Element's own defaults ────────────────────────

test_that("optional props are bound as a group, unset falling back", {
  # Vue treats null as a value and only falls back to a prop's default for
  # undefined. R cannot send undefined through JSON: an unset field is null,
  # made undefined in the browser for the props of an $optional() group.
  cases <- list(
    list(el_input("x"), c("size", "placeholder")),
    list(el_select("x", choices = c(A = "a")), "placeholder"),
    list(el_date_picker("x"), "placeholder"),
    list(el_checkbox_group("x", choices = c(A = "a")), c("min", "max")),
    list(el_progress("x"), "status"),
    list(el_alert("x"), "description")
  )
  for (case in cases) {
    bound <- optional_entries(case[[1]])
    for (field in case[[2]]) {
      expect_equal(bound[[field]], field, info = field)
    }
  }
})

test_that("el_progress colour keeps its empty-string default, not the expression", {
  # ElProgress calls .length on color, so it must never see undefined either.
  html <- paste(as.character(el_progress("x")), collapse = "")
  expect_match(html, '"color":""', fixed = TRUE)
  expect_false(grepl("color === null", html, fixed = TRUE))
})

test_that("label and error travel as the bridge's own keys", {
  msg <- .el_form_item_update(list(id = "x"), label = "Name", error = "Taken")
  expect_equal(msg[[".label"]], "Name")
  expect_equal(msg[[".error"]], "Taken")
  expect_named(.el_form_item_update(list(id = "x")), "id")
})

test_that("new choices end a remote search's loading state", {
  sent <- capture_update(update_el_select, list(choices = c("a", "b")))
  expect_true("loading" %in% sent)
})

# Every update_el_*() of a component with a Vue instance, not just the list
# above: a field it sends must be one the component declares, or the update
# is refused in the browser. update_el_tooltip() and update_el_popover() sent
# unprefixed names for months, unnoticed because they were not listed.
test_that("every updater of a Vue component sends only declared fields", {
  ns <- asNamespace("shiny.element")
  # Markup components update through their bindings, not Vue data
  markup <- c(
    "update_el_tabs",
    "update_el_collapse",
    "update_el_dialog",
    "update_el_drawer"
  )
  build <- list(
    update_el_cascader_panel = quote(el_cascader_panel("x")),
    update_el_time_select = quote(el_time_select("x")),
    update_el_breadcrumb = quote(el_breadcrumb(
      "x",
      items = list(list(label = "a"))
    )),
    update_el_descriptions = quote(el_descriptions("x", items = c(a = "1"))),
    update_el_menu = quote(el_menu(
      "x",
      items = list(list(index = "a", label = "A"))
    )),
    update_el_carousel = quote(el_carousel(
      "x",
      items = list(list(name = "a", content = "A"))
    )),
    update_el_timeline = quote(el_timeline(
      "x",
      items = list(list(content = "a"))
    )),
    update_el_tooltip = quote(el_tooltip(
      "x",
      htmltools::tags$span("t"),
      content = "c"
    )),
    update_el_popover = quote(el_popover(
      "x",
      reference = htmltools::tags$span("r")
    )),
    update_el_popconfirm = quote(el_popconfirm(
      "x",
      reference = htmltools::tags$span("r")
    )),
    update_el_infinite_scroll = quote(el_infinite_scroll("x", "a")),
    update_el_badge = quote(el_badge("a", value = 1, id = "x")),
    update_el_link = quote(el_link("a", id = "x")),
    update_el_tree = quote(el_tree(
      "x",
      data = list(list(id = 1, label = "a"))
    )),
    update_el_transfer = quote(el_transfer(
      "x",
      data = data.frame(key = 1, label = "a")
    )),
    update_el_form = quote(el_form(id = "x", el_form_field("a", "input"))),
    update_el_pagination = quote(el_pagination("x", total = 10)),
    update_el_radio_group = quote(el_radio_group("x", choices = "a")),
    update_el_checkbox_group = quote(el_checkbox_group("x", choices = "a")),
    update_el_select = quote(el_select("x", choices = "a")),
    update_el_table = quote(el_table(id = "x", data = head(iris, 2))),
    update_el_dropdown = quote(el_dropdown(
      "x",
      items = list(list(command = "c", label = "L"))
    )),
    update_el_steps = quote(el_steps("x", steps = list(list(title = "S")))),
    update_el_check_tag = quote(el_check_tag("x", "Tag")),
    update_el_tree_select = quote(el_tree_select("x")),
    update_el_tour = quote(el_tour("x", steps = list(list(title = "S")))),
    update_el_image_viewer = quote(el_image_viewer("x", url_list = "a.png")),
    update_el_countdown = quote(el_countdown("x"))
  )
  fns <- setdiff(
    grep("^update_el_", getNamespaceExports("shiny.element"), value = TRUE),
    markup
  )
  for (fn in fns) {
    ui <- build[[fn]]
    if (is.null(ui)) {
      maker <- sub("^update_", "", fn)
      if (!exists(maker, envir = ns)) {
        next
      }
      ui <- call(maker, "x")
    }
    built <- tryCatch(eval(ui, envir = ns), error = function(e) NULL)
    expect_false(is.null(built), info = fn)
    if (is.null(built)) {
      next
    }
    keys <- vue_data_keys(built)
    f <- get(fn, envir = ns)
    args <- setdiff(names(formals(f)), c("session", "id", "..."))
    # One argument at a time, each given a value of a plausible type
    # `at` goes with insert or replace, given with them below
    for (a in setdiff(args, "at")) {
      val <- switch(
        a,
        items = list(list(label = "a")),
        fields = list(el_form_field("a", "input")),
        model = list(a = 1),
        errors = list(a = "x"),
        rules = list(a = list()),
        data = data.frame(key = 1, label = "a"),
        columns = list(list(prop = "a", label = "A")),
        steps = list(list(title = "S")),
        events = data.frame(date = "2026-01-02", title = "a"),
        insert = data.frame(id = 9, date = "2026-01-02", title = "a"),
        event_labels = list(save = "OK"),
        calendars = data.frame(id = "w"),
        loading_options = list(text = "Loading"),
        props = list(label = "label"),
        1
      )
      given <- stats::setNames(list(val), a)
      if (a == "replace") {
        given <- if (fn == "update_el_calendar") {
          list(replace = data.frame(id = 1, date = "2026-01-02", title = "a"))
        } else {
          list(replace = 1, at = 1)
        }
      }
      sent <- capture_update(f, given)
      sent <- sent[!startsWith(sent, ".")]
      expect_equal(setdiff(sent, keys), character(0), info = paste(fn, a))
    }
  }
})

# An update takes, under the same names, every argument of the UI function
# that can change once the component is drawn -- not only a chosen few.
test_that("an update takes every argument of its UI function that can change", {
  # events and handlers are bound as the component is drawn
  fixed <- c("id", "session", "slots", "width", "events", "on")
  cases <- list(
    list("update_el_table", "el_table", "rownames"),
    list("update_el_table_v2", "el_table_v2", c("methods", "auto_resize")),
    list(
      "update_el_calendar",
      "el_calendar",
      c(
        "label_position",
        "label_width",
        "label_suffix",
        "required",
        "show_message",
        "inline_message"
      )
    )
  )
  for (case in cases) {
    ui <- setdiff(names(formals(get(case[[2]]))), c(fixed, case[[3]]))
    # Element reads these only when the component is created
    ui <- ui[!startsWith(ui, "default_")]
    expect_equal(
      setdiff(ui, names(formals(get(case[[1]])))),
      character(),
      info = case[[1]]
    )
  }
})

test_that("an update leaves NULL as it is and sends NA as Element's default", {
  sent <- NULL
  session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) sent <<- msg
  )
  update_el_table(session, "x", stripe = TRUE, table_layout = NA)
  expect_true(sent$stripe)
  expect_true(is.na(sent$tableLayout))
  expect_false("size" %in% names(sent))
  update_el_table_v2(session, "x", table_v2_width = 500)
  expect_equal(sent$width, 500)
  expect_error(
    update_el_calendar(session, "x", controller_type = "dial"),
    "should be one of"
  )
})

# Every update function: a UI argument whose value sits in a field of the
# component's data can be changed, under its own name.
test_that("every update takes each UI argument held in the component's data", {
  needs <- list(
    el_checkbox_group = list("x", choices = c("A", "B")),
    el_radio_group = list("x", choices = c("A", "B")),
    el_select = list("x", choices = c("A", "B")),
    el_check_tag = list("x", "Tag"),
    el_pagination = list("x", total = 100),
    el_steps = list("x", steps = list(el_step("S"))),
    el_dropdown = list("x", items = list(el_dropdown_item("c")))
  )
  # held in a field, but transformed on the way there; the update takes them
  # under the names Shiny gives them (choices) or not at all
  transformed <- c(
    "el_mention:options",
    "el_segmented:options",
    "el_rate:colors",
    "el_slider:range",
    "el_select:options",
    "el_select_v2:options",
    "el_radio_group:options",
    "el_checkbox_group:options"
  )
  fixed <- c(
    "id",
    "session",
    "slots",
    "width",
    "label",
    "error",
    "label_position",
    "label_width",
    "label_suffix",
    "required",
    "show_message",
    "inline_message"
  )
  missing <- character()
  for (u in grep(
    "^update_el_",
    getNamespaceExports("shiny.element"),
    value = TRUE
  )) {
    ui <- sub("^update_", "", u)
    if (!exists(ui)) {
      next
    }
    tag <- tryCatch(
      do.call(ui, needs[[ui]] %||% list("x")),
      error = function(e) NULL
    )
    if (is.null(tag)) {
      next
    }
    keys <- vue_data_keys(tag)
    args <- setdiff(names(formals(get(ui))), fixed)
    args <- args[!startsWith(args, "default_")]
    held <- args[vapply(args, .vue_camel, "") %in% keys]
    held <- setdiff(
      held,
      sub("^.*:", "", transformed[startsWith(transformed, paste0(ui, ":"))])
    )
    gone <- setdiff(held, names(formals(get(u))))
    if (length(gone)) {
      missing <- c(missing, paste0(u, ": ", toString(gone)))
    }
  }
  expect_equal(missing, character())
})

test_that("an update checks an enumerated argument as the UI function does", {
  s <- mock_session()
  expect_error(update_el_button(s, "b", type = "primay"), "type")
  expect_error(update_el_progress(s, "p", status = "fine"), "status")
  expect_no_error(update_el_button(s, "b", type = "primary"))
})

test_that("an update names its fields as the UI function's data does", {
  # a wrapper's fields are Element's prop names: the component inside is a
  # component of its own, with fields of its own
  expect_equal(
    .el_update_props("el_tooltip", list(content = "c")),
    list(content = "c")
  )
  expect_equal(
    .el_update_props(
      "el_link",
      list(label = "L", type = "primary"),
      rename = c(label = "text")
    ),
    list(text = "L", type = "primary")
  )
})

test_that("a field renamed in 0.4.0 still takes an update, deprecated", {
  # the wrappers' fields carry Element's prop names; the old, prefixed name
  # is in the spec, where the bridge finds the field it stands for
  html <- paste(
    as.character(el_tooltip("t", htmltools::tags$b("x"), content = "c")),
    collapse = ""
  )
  expect_match(html, '"renamed":{"tipContent":"content"', fixed = TRUE)
  # a field that was never prefixed has no old name
  carousel <- paste(as.character(el_carousel(id = "c")), collapse = "")
  expect_false(grepl("carouselActive", carousel, fixed = TRUE))
  expect_match(carousel, '"carouselType":"type"', fixed = TRUE)
  # and update_vue() says so, as lifecycle does
  s <- mock_session()
  lifecycle::expect_deprecated(update_vue(s, "t", tipContent = "x"))
  expect_equal(s$captured()$msg$tipContent, "x")
  expect_no_warning(update_vue(s, "t", content = "x"))
})
