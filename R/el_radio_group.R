# Private helper: normalise choices to list of list(value=, label=)

# Private dependency loader (not exported)

#' Element Plus Radio Group Component
#'
#' Creates an Element Plus `<el-radio-group>` component backed by a Vue instance.
#' Supports both standard radio buttons (`<el-radio>`) and button-style radios
#' (`<el-radio-button>`).
#'
#' @param id Input ID. Auto-generated UUID if `NULL`.
#' @param choices,options The choices: a named character vector
#'   (`c(Label = value)`) or a list of [el_option()]s -- which can be
#'   `disabled` -- or of `list(value = ..., label = ...)`.
#'   Unnamed vectors are allowed; the element is used as both value and
#'   label. `choices` is Shiny's name for it, `options` Element's; give
#'   either.
#'   Or [v_bind()] of an expression giving Element's records, `[{ value, label
#'   }]`: followed in the browser, given to Element as it is.
#' @param selected,value Initially selected value; nothing by default.
#'   `selected` is Shiny's name, `value` Element's (its `v-model`); give
#'   either.
#' @param disabled Whether the entire group is disabled. `NULL`, the default,
#'   leaves it to Element: not disabled, or the enclosing form's `disabled`.
#' @param size Size: `"large"`, `"default"` or `"small"`; `NULL` follows the form or the page.
#'   Only affects button-style radios (`button = TRUE`).
#' @param button Whether to render as `<el-radio-button>` (pill/button style)
#'   instead of standard `<el-radio>`. Default `FALSE`.
#' @param aria_label Same as `aria-label` in RadioGroup. Element Plus's
#'   `aria-label` (string).
#' @param props Configuration options. Element Plus's `props` (`{ value?: string, label?: string, disabled?: string}`).
#' @param type Component type to render options (e.g. `'button'`). Element
#'   Plus's `type` ('radio' | 'button').
#' @param validate_event Whether to trigger form validation. Element Plus's
#'   `validate-event` (boolean).
#' @param session In `el_radio_group()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_radio_group()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param fill Border and background colour of a checked radio button.
#' @param text_color Text colour of a checked radio button.
#' @inheritParams el_widget
#' @param width Component width, as a CSS unit -- `"200px"`, `"50%"`, or a
#'   number taken as pixels. Element's own markup carries it, so it behaves
#'   like the `width` argument of a Shiny input.
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @template on
#' @return An `htmltools` tagList containing the Vue-managed radio group.
#'
#' @section Shiny inputs:
#' `r .el_events_md("el_radio_group")`
#'
#' @examples
#' # Standard radio buttons from a named vector
#' el_radio_group(
#'   "size",
#'   choices = c(Small = "s", Medium = "m", Large = "l"),
#'   selected = "m"
#' )
#'
#' # Button-style radio group
#' el_radio_group(
#'   "theme",
#'   choices = c(Light = "light", Dark = "dark"),
#'   button = TRUE,
#'   size = "small"
#' )
#'
#' # Shiny app example
#' if (interactive()) {
#'   library(shiny)
#'   library(shiny.element)
#'   ui <- el_page(
#'     el_radio_group(
#'       "fruit",
#'       choices = c(Apple = "apple", Banana = "banana", Cherry = "cherry"),
#'       selected = "apple"
#'     ),
#'     verbatimTextOutput("selected")
#'   )
#'   server <- function(input, output, session) {
#'     output$selected <- renderPrint(input$fruit)
#'   }
#'   shinyApp(ui, server)
#' }
#' @section Binding:
#' `r .el_args_md("el_radio_group")`
#'
#' @export
el_radio_group <- function(
  id = NULL,
  choices = NULL,
  selected = NULL,
  disabled = NULL,
  size = NULL,
  button = FALSE,
  fill = NULL,
  text_color = NULL,
  label = NULL,
  label_position = c("top", "left", "right"),
  label_width = NULL,
  label_suffix = NULL,
  required = FALSE,
  error = NULL,
  show_message = TRUE,
  inline_message = FALSE,
  width = NULL,
  slots = NULL,
  value = NULL,
  options = NULL,
  aria_label = NULL,
  props = NULL,
  type = NULL,
  validate_event = NULL,
  on = NULL,
  session = NULL
) {
  .el_check_bindings("el_radio_group", environment())
  .el_check_choices("el_radio_group", environment())
  selected <- .vue_alias(selected, value, "selected", "value")
  choices <- .vue_alias(choices, options, "choices", "options")
  if (is.null(choices)) {
    stop("`choices` (or `options`) is required.", call. = FALSE)
  }
  # A named vector c(Label = value), or Element's records; a v_bind() is
  # Element's form, followed in the browser
  choices <- .el_data_arg("el_radio_group", "choices", choices, .vue_choices)
  if (is.null(id)) {
    id <- .vue_auto_id("el_radio_group")
  }
  ns_id <- .vue_ui_id(id, session)

  # Choose el-radio or el-radio-button based on button param
  radio_tag_name <- if (button) "el-radio-button" else "el-radio"

  # Per-choice props are read off the option object, as in el_checkbox_group().
  radio_slot <- htmltools::tag(
    radio_tag_name,
    list(
      ":label" = "opt.value",
      "v-for" = "opt in options",
      ":key" = "opt.value",
      ":disabled" = "opt.disabled",
      ":border" = "opt.border",
      ":name" = "opt.name",
      "@change" = "handleItemChange(opt, $event)",
      htmltools::HTML("{{opt.label}}")
    )
  )

  # Build el-radio-group attributes
  group_attrs <- list(
    "v-model" = "value",
    "@change" = "handleChange"
  )
  # Build Vue data
  vue_data <- list(
    value = if (is.null(selected)) "" else selected,
    options = choices
  )
  el_widget(
    props = .el_props(list(
      disabled = disabled,
      size = size,
      fill = fill,
      text_color = text_color,
      aria_label = aria_label,
      props = props,
      type = type,
      validate_event = validate_event
    )),
    label = label,
    label_position = label_position,
    label_width = label_width,
    label_suffix = label_suffix,
    required = required,
    error = error,
    show_message = show_message,
    inline_message = inline_message,
    id = ns_id,
    markup = htmltools::tag("el-radio-group", c(group_attrs, list(radio_slot))),
    data = vue_data,
    methods = list(
      # Which choice changed, and to what: input$<id>_item_change
      handleItemChange = JS(sprintf(
        paste0(
          "function(opt, checked) { ",
          "window.shinyVue.emit('%s', 'item_change', ",
          "[{value: opt.value, label: opt.label, checked: checked}]); }"
        ),
        ns_id
      )),
      handleChange = JS(sprintf(
        "function(value) { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s', value); }",
        ns_id
      ))
    ),
    mounted = .vue_mounted_report(stats::setNames("value", ns_id)),
    width = width,
    slots = slots,
    on = on
  )
}


#' @rdname el_radio_group
#' @section Updating from the server:
#' Server-side update for [el_radio_group()]. Sends a custom message to update
#' reactive fields on the underlying Vue instance.
#'
#' Every other argument of [el_radio_group()] that can change once it is
#' drawn is an argument here too, under the same name. One left `NULL`
#' stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_radio_group()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_radio_group(session, "plan", selected = "pro")
#'   })
#' }
#' @export
update_el_radio_group <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  selected = NULL,
  choices = NULL,
  disabled = NULL,
  value = NULL,
  options = NULL,
  label = NULL,
  error = NULL,
  size = NULL,
  fill = NULL,
  text_color = NULL,
  aria_label = NULL,
  props = NULL,
  type = NULL,
  validate_event = NULL
) {
  .vue_check_session(session)
  selected <- .vue_alias(selected, value, "selected", "value")
  choices <- .vue_alias(choices, options, "choices", "options")
  ns_id <- session$ns(id)
  msg <- list(id = ns_id)
  if (!is.null(selected)) {
    msg$value <- selected
  }
  if (!is.null(choices)) {
    msg$options <- .vue_choices(choices)
  }
  msg <- .el_form_item_update(msg, label, error)
  msg <- c(
    msg,
    .el_update_props(
      "el_radio_group",
      Filter(
        Negate(is.null),
        list(
          disabled = disabled,
          size = size,
          fill = fill,
          text_color = text_color,
          aria_label = aria_label,
          props = props,
          type = type,
          validate_event = validate_event
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
