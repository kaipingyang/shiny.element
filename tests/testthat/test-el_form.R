render_html <- function(tag) {
  paste(as.character(tag), collapse = "")
}

sent_message <- function(expr) {
  captured <- NULL
  session <- list(
    ns = function(id) id,
    sendCustomMessage = function(type, msg) {
      captured <<- list(type = type, msg = msg)
    }
  )
  expr(session)
  captured
}

# ── helpers ───────────────────────────────────────────────────────────────────

test_that(".el_camel: snake_case becomes camelCase", {
  expect_equal(.el_camel("show_password"), "showPassword")
  expect_equal(
    .el_camel(c("min", "controls_position")),
    c("min", "controlsPosition")
  )
})

test_that(".el_form_empty_value: each type gets a value of the right JSON shape", {
  expect_equal(.el_form_empty_value("input"), "")
  expect_equal(.el_form_empty_value("input-number"), 0)
  expect_false(.el_form_empty_value("switch"))
  # Multi-value controls must serialise as [] rather than "".
  expect_equal(.el_form_empty_value("checkbox-group"), list())
  expect_equal(.el_form_empty_value("cascader"), list())
})

test_that(".el_form_options: el-option takes the text as its label attribute", {
  opts <- .el_form_options(c(Beijing = "bj"), "el-option")
  expect_equal(opts[[1]], list(label = "Beijing", value = "bj", text = ""))
})

test_that(".el_form_options: el-radio takes the value as value and text as the slot", {
  # Element Plus's radio and checkbox take `value`; `label` as the value is
  # Element UI's form, deprecated
  opts <- .el_form_options(c(Basic = "a"), "el-radio")
  expect_equal(opts[[1]], list(value = "a", text = "Basic"))
  expect_null(opts[[1]]$label)
})

test_that("el_form_item puts several fields under one label, each with its rules", {
  f <- el_form(
    id = "f",
    el_form_item(
      "Activity time",
      el_form_field(
        "date1",
        "date-picker",
        rules = el_rule(required = TRUE, message = "Pick a date")
      ),
      "-",
      el_form_field("date2", "time-picker"),
      required = TRUE
    ),
    el_form_field("name", "input", label = "Name")
  )
  html <- paste(as.character(f), collapse = "")
  # both fields are in the model and the first one's rule on the form
  expect_match(html, '"model":{"date1":"","date2":"","name":""}', fixed = TRUE)
  expect_match(html, '"rules":{"date1":', fixed = TRUE)
  expect_match(html, '"parts":[{"prop":"date1"', fixed = TRUE)
  expect_match(html, '{"separator":"-","span":2,"key":"sep2"}', fixed = TRUE)
  expect_match(html, '"span":11', fixed = TRUE)
  expect_match(html, '<el-form-item v-else :prop="p.prop"', fixed = TRUE)
  expect_error(
    el_form_item("x", el_form_field("a"), "-", spans = 24),
    "one span per entry"
  )
})

test_that("select-v2 and segmented fields take their choices as options", {
  f <- el_form_field("loc", "segmented", choices = c("Home", "Company"))
  expect_equal(f$tag, "el-segmented")
  expect_equal(f$props$options[[2]], list(label = "Company", value = "Company"))
  v2 <- el_form_field("n", "select-v2", choices = c(One = 1))
  expect_equal(v2$props$options[[1]], list(label = "One", value = 1))
  expect_null(v2$optionTag)
})

test_that(".el_form_options: NULL choices give NULL", {
  expect_null(.el_form_options(NULL, "el-option"))
})

test_that(".el_normalize_rules: one rule is wrapped, several pass through", {
  one <- el_rule(required = TRUE, message = "r")
  expect_length(.el_normalize_rules(one), 1)
  expect_equal(.el_normalize_rules(one)[[1]]$message, "r")

  many <- list(el_rule(required = TRUE), el_rule(min = 2))
  expect_length(.el_normalize_rules(many), 2)

  expect_null(.el_normalize_rules(NULL))
  expect_null(.el_normalize_rules(list()))
})

# ── el_rule ───────────────────────────────────────────────────────────────────

test_that("el_rule: keeps only the fields that were given", {
  r <- el_rule(required = TRUE, message = "Required")
  expect_equal(r, list(required = TRUE, message = "Required", trigger = "blur"))
  expect_null(r$min)
  expect_null(r$pattern)
})

test_that("el_rule: every async-validator field is passed through", {
  r <- el_rule(
    min = 2,
    max = 20,
    len = 5,
    pattern = "^a",
    type = "email",
    message = "m",
    trigger = "change"
  )
  expect_equal(r$min, 2)
  expect_equal(r$max, 20)
  expect_equal(r$len, 5)
  expect_equal(r$pattern, "^a")
  expect_equal(r$type, "email")
  expect_equal(r$trigger, "change")
})

# ── el_form_field ─────────────────────────────────────────────────────────────

test_that("el_form_field: maps the type to its Element tag", {
  expect_equal(el_form_field("a", "input")$tag, "el-input")
  expect_equal(el_form_field("a", "input-number")$tag, "el-input-number")
  expect_equal(el_form_field("a", "color-picker")$tag, "el-color-picker")
})

test_that("el_form_field: choice controls also get their option tag", {
  expect_equal(
    el_form_field("a", "select", choices = c(A = "a"))$optionTag,
    "el-option"
  )
  expect_equal(
    el_form_field("a", "radio-group", choices = c(A = "a"))$optionTag,
    "el-radio"
  )
  expect_equal(
    el_form_field("a", "checkbox-group", choices = c(A = "a"))$optionTag,
    "el-checkbox"
  )
  # Single-value controls have no option tag at all.
  expect_null(el_form_field("a", "input")$optionTag)
})

test_that("el_form_field: an unknown type fails with the allowed list", {
  expect_error(el_form_field("a", "nope"), "Unknown field type")
  expect_error(el_form_field("a", "nope"), "input-number")
})

test_that("el_form_field: extra arguments become camelCase props", {
  f <- el_form_field("a", "input", placeholder = "hi", show_password = TRUE)
  expect_equal(f$props$placeholder, "hi")
  expect_true(f$props$showPassword)
  expect_null(f$props$show_password)
})

test_that("el_form_field: value defaults to the type's empty value", {
  expect_equal(el_form_field("a", "input")$value, "")
  expect_equal(el_form_field("a", "input-number")$value, 0)
  expect_equal(el_form_field("a", "input-number", value = 18)$value, 18)
})

test_that("el_form_field: rules are normalised to a list", {
  f <- el_form_field("a", "input", rules = el_rule(required = TRUE))
  expect_length(f$rules, 1)
  expect_true(f$rules[[1]]$required)
})

# ── el_form ───────────────────────────────────────────────────────────────────

demo_form <- function(...) {
  el_form(
    id = "f1",
    el_form_field(
      "name",
      "input",
      label = "Name",
      rules = el_rule(required = TRUE, message = "req")
    ),
    el_form_field("age", "input-number", label = "Age", value = 18),
    ...
  )
}

test_that("el_form: returns a tagList with the container id", {
  expect_true(inherits(demo_form(), "shiny.tag.list"))
  expect_match(render_html(demo_form()), 'id="f1_container"')
})

test_that("el_form: attaches the shared bridge", {
  deps <- htmltools::findDependencies(demo_form())
  expect_true("shiny-vue" %in% vapply(deps, function(d) d$name, character(1)))
})

test_that("el_form: collects the fields' values into one model", {
  html <- render_html(demo_form())
  expect_match(html, '"model":\\{"name":"","age":18\\}')
})

test_that("el_form: collects rules keyed by prop, omitting fields without any", {
  html <- render_html(demo_form())
  expect_match(html, '"rules":\\{"name":\\[\\{"required":true')
  # age declared no rules, so it must not appear as an empty entry.
  expect_false(grepl('"age":\\[\\]', html))
})

test_that("el_form: value and rules are stripped from the field specs", {
  # They belong to the form's model and rules; leaving them on the field would
  # send each value twice and pass `rules` down as a control prop.
  html <- render_html(demo_form())
  fields <- regmatches(
    html,
    regexpr('"fields":\\[.*?\\](?=,")', html, perl = TRUE)
  )
  expect_no_match(fields, '"value"')
  expect_no_match(fields, '"rules"')
})

test_that("el_form: one template renders every control via component :is", {
  html <- render_html(demo_form())
  expect_match(html, 'v-for="f in fields"')
  expect_match(html, ':is="f.tag"')
  expect_match(html, 'v-model="model\\[f.prop\\]"')
  expect_match(html, 'v-bind="f.props"')
})

test_that("el_form: the form is bound to model and rules", {
  html <- render_html(demo_form())
  expect_match(html, ':model="model"')
  expect_match(html, ':rules="rules"')
  expect_match(html, 'ref="form"')
})

test_that("el_form: buttons are rendered only when labelled", {
  # Assert on the template's @click, not on the whole page: both methods are
  # always defined in the widget's JSON regardless of which buttons render.
  default <- render_html(demo_form())
  expect_match(default, '@click="handleSubmit"', fixed = TRUE)
  expect_false(grepl('@click="handleReset"', default, fixed = TRUE))

  both <- render_html(demo_form(reset_label = "Reset"))
  expect_match(both, '@click="handleSubmit"', fixed = TRUE)
  expect_match(both, '@click="handleReset"', fixed = TRUE)

  none <- render_html(el_form(id = "f1", submit_label = NULL))
  expect_false(grepl("<el-button", none, fixed = TRUE))
})

test_that("el_form: reports model, verdict and a submit counter", {
  html <- render_html(demo_form())
  expect_match(html, "_valid", fixed = TRUE)
  expect_match(html, "_submit", fixed = TRUE)
  # The model is reported on load too, like every other component: it is the
  # value the binding reads.
  expect_equal(vue_spec_of(demo_form())$input, "model")
})

test_that("el_form: layout options reach the data", {
  form <- el_form(
    id = "f1",
    label_width = "150px",
    label_position = "top",
    inline = TRUE,
    size = "small"
  )
  html <- render_html(form)
  expect_match(html, '"labelWidth":"150px"')
  expect_match(html, '"labelPosition":"top"')
  expect_match(html, '"inline":true')
  expect_match(html, '"size":"small"')
  expect_equal(optional_entries(form, "el-form")$size, "size")
})

test_that("el_form: size is bound even when not supplied", {
  # Always bound, so update_el_form(size = ) can reach it later.
  expect_true(binds_attr(demo_form(), "size"))
  expect_null(vue_data_of(demo_form())$size)
})

test_that("el_form: an empty form still renders", {
  html <- render_html(el_form(id = "f1", submit_label = NULL))
  expect_match(html, "<el-form")
  expect_match(html, '"fields":\\[\\]')
})

# ── server-side functions ─────────────────────────────────────────────────────

test_that("update_el_form: sends a partial model for merging", {
  out <- sent_message(function(s) {
    update_el_form(s, "f1", model = list(name = "Ada"))
  })
  expect_equal(out$type, "shinyVueUpdate")
  expect_equal(out$msg$id, "f1")
  expect_equal(out$msg$model, list(name = "Ada"))
})

test_that("update_el_form: rules are normalised per prop", {
  out <- sent_message(function(s) {
    update_el_form(
      s,
      "f1",
      rules = list(name = el_rule(required = TRUE, message = "r"))
    )
  })
  expect_length(out$msg$rules$name, 1)
  expect_true(out$msg$rules$name[[1]]$required)
})

test_that("update_el_form: NULL fields are excluded", {
  out <- sent_message(function(s) {
    update_el_form(s, "f1", label_width = "200px")
  })
  expect_equal(out$msg$labelWidth, "200px")
  expect_null(out$msg$model)
  expect_null(out$msg$rules)
})

test_that("el_form_validate: sends the id and the operation", {
  out <- sent_message(function(s) el_form_validate(s, "f1"))
  expect_equal(out$type, "shinyVueUpdate")
  expect_equal(out$msg, list(id = "f1", .action = "validate"))
})

test_that("el_form_reset: sends the id and the operation", {
  out <- sent_message(function(s) el_form_reset(s, "f1"))
  expect_equal(out$type, "shinyVueUpdate")
  expect_equal(out$msg, list(id = "f1", .action = "reset"))
})

test_that("el_form_clear_validate: props are optional", {
  out <- sent_message(function(s) el_form_clear_validate(s, "f1"))
  expect_equal(out$type, "shinyVueUpdate")
  expect_equal(out$msg$.action, "clearValidate")
  expect_null(out$msg$props)

  scoped <- sent_message(function(s) {
    el_form_clear_validate(s, "f1", c("name", "age"))
  })
  expect_equal(scoped$msg$props, list("name", "age"))
})

test_that("the form's receiver handles every operation it is sent", {
  m <- vue_payload_of(demo_form())$methods
  for (op in c(
    "validate",
    "reset",
    "clearValidate",
    "self.model[k] = d.model[k]"
  )) {
    expect_match(m$shinyVueReceive, op, fixed = TRUE)
  }
})

test_that("el_form_item's columns are whole, and buttons are for choices", {
  item <- el_form_item(
    "x",
    el_form_field("a"),
    el_form_field("b"),
    el_form_field("c"),
    el_form_field("d"),
    el_form_field("e")
  )
  spans <- vapply(item$parts, `[[`, numeric(1), "span")
  expect_true(all(spans == round(spans)))
  expect_equal(sum(spans), 24)
  expect_error(el_form_field("a", "select", button = TRUE), "radio-group")
})

test_that("a reported field reports on load through the mounted hook", {
  html <- paste(
    as.character(el_form(
      id = "f",
      el_form_field("sz", "radio-group", choices = c("a", "b"), report = TRUE)
    )),
    collapse = ""
  )
  expect_match(html, 'f_sz[\\\\"]*, self[.]model[.]sz')
  expect_false(grepl('"immediate"', html, fixed = TRUE))
})

test_that("el_form_field takes options, Element's name for the choices", {
  # Given through `...`, it went to the select as its own `options` prop:
  # records of nothing, a dropdown of blank entries
  f <- el_form_field("city", "select", options = c("Beijing", "Shanghai"))
  g <- el_form_field("city", "select", choices = c("Beijing", "Shanghai"))
  expect_identical(f, g)
  expect_equal(f$options[[1]]$label, "Beijing")
  expect_null(f$props$options)
  r <- el_form_field("kind", "radio-group", options = c(Red = "r"))
  expect_equal(r$options[[1]]$text, "Red")
  expect_error(
    el_form_field("x", "select", choices = "a", options = "b"),
    "the same argument"
  )
})

test_that("el_form_item holds components, v-model'd to the form's model", {
  form <- el_form(
    id = "f",
    el_form_item(
      "Name",
      el_input("nm", value = "Ada"),
      prop = "name",
      rules = el_rule(required = TRUE, message = "Required")
    ),
    el_form_item("City", el_select("city", choices = c("a", "b"))),
    el_form_item("Note", htmltools::tags$span("text"))
  )
  html <- paste(as.character(form), collapse = "")
  # each component nested as the form's child, its value bound to the model
  expect_match(
    html,
    '<shiny-vue-host of="nm" v-model="model[&quot;name&quot;]">',
    fixed = TRUE
  )
  # prop defaults to the component's id
  expect_match(
    html,
    '<shiny-vue-host of="city" v-model="model[&quot;city&quot;]">',
    fixed = TRUE
  )
  expect_match(html, 'data-shiny-vue-nested', fixed = TRUE)
  # the model has a place for each, filled by the component as it mounts;
  # the rules are the form's
  expect_match(html, '"model":{"name":null,"city":null}', fixed = TRUE)
  expect_match(html, '"rules":{"name":[{"required":true', fixed = TRUE)
  # the markup is the template's, under a key; the data only names it
  expect_match(html, "v-else-if=\"f.markup === 'item1'\"", fixed = TRUE)
  expect_match(html, "v-else-if=\"f.markup === 'item3'\"", fixed = TRUE)
  expect_match(html, '"markup":"item1","key":"item:name"', fixed = TRUE)
  expect_false(grepl("data-shiny-vue-model", html, fixed = TRUE))
})

test_that("el_form_item's prop and rules are for components", {
  expect_error(
    el_form_item("x", el_form_field("a"), prop = "a"),
    "`prop` and `rules` are for an item holding a component"
  )
  expect_error(
    el_form_item(
      "x",
      htmltools::tags$span("t"),
      rules = el_rule(required = TRUE)
    ),
    "need a component"
  )
  expect_error(
    el_form_item("x", el_form_field("a"), el_input("b")),
    "either `el_form_field\\(\\)`s or components"
  )
})
