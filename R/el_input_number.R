#' Element Plus Input Number
#'
#' A numeric input with increment/decrement buttons.
#'
#' @param id Input ID. Auto-generated UUID if `NULL`.
#' @param value Initial numeric value. Default `0`.
#' @param min Minimum allowed value. Default `-Inf`.
#' @param max Maximum allowed value. Default `Inf`.
#' @param step Step increment. Default `1`.
#' @param step_strictly Force the value to be a multiple of `step`. Default
#'   `FALSE`.
#' @param precision Decimal precision (non-negative integer). `NULL` for
#'   auto.
#' @param size Size: `"large"`, `"default"` or `"small"`; `NULL` follows the form or the page.
#' @param disabled Whether the component is disabled. `NULL`, the default,
#'   leaves it to Element: not disabled, or the enclosing form's `disabled`.
#' @param controls Whether to show the +/- control buttons. Default `TRUE`.
#' @param controls_position Button layout: `""` (default, left-right) or
#'   `"right"` (both on the right).
#' @param placeholder Placeholder text. `NULL` for none.
#' @param align Alignment for the inner input text. Element Plus's `align`
#'   ('left' | 'center' | 'right').
#' @param aria_label Same as `aria-label` in native input. Element Plus's
#'   `aria-label` (string).
#' @param disabled_scientific Disables input of scientific notation (e.g.
#'   'e'). Element Plus's `disabled-scientific` (boolean).
#' @param formatter Specifies the format of the value presented in the input.
#'   Element Plus's `formatter` ((value: string) => string).
#' @param inputmode Same as `inputmode` in native input. Element Plus's
#'   `inputmode` (string).
#' @param parser Specifies the value extracted from the formatted input.
#'   Element Plus's `parser` ((value: string) => string).
#' @param readonly Same as `readonly` in native input. Element Plus's
#'   `readonly` (boolean).
#' @param tabindex Same as `tabindex` in native input. Element Plus's
#'   `tabindex` (string / number).
#' @param validate_event Whether to trigger form validation. Element Plus's
#'   `validate-event` (boolean).
#' @param value_on_clear Value should be set when input box is cleared.
#'   Element Plus's `value-on-clear` (number / null / 'min' | 'max'); `null`
#'   as `JS("null")`. `NULL` leaves Element's default.
#' @param session In `el_input_number()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_input_number()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param name Native `name` attribute of the inner input.
#' @inheritParams el_widget
#' @param width Component width, as a CSS unit -- `"200px"`, `"50%"`, or a
#'   number taken as pixels. Element's own markup carries it, so it behaves
#'   like the `width` argument of a Shiny input.
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @template events
#' @template on
#' @section Element methods:
#' Callable with [call_el()]:
#'
#' - `focus()` -- Focus the Input component
#' - `select()` -- Select the text in input element
#'
#' @return An `htmltools` tagList with a Vue-managed input-number component.
#'
#' @section Shiny inputs:
#' `r .el_events_md("el_input_number")`
#'
#' @examples
#' el_input_number("n1", value = 5, min = 0, max = 100)
#' el_input_number("n2", value = 1.5, step = 0.5, precision = 1)
#' @section Binding:
#' `r .el_args_md("el_input_number")`
#'
#' @export
el_input_number <- function(
  id = NULL,
  value = 0,
  min = -Inf,
  max = Inf,
  step = 1,
  step_strictly = FALSE,
  precision = NULL,
  size = NULL,
  disabled = NULL,
  controls = TRUE,
  controls_position = "",
  placeholder = NULL,
  label = NULL,
  name = NULL,
  label_position = c("top", "left", "right"),
  label_width = NULL,
  label_suffix = NULL,
  required = FALSE,
  error = NULL,
  show_message = TRUE,
  inline_message = FALSE,
  align = NULL,
  aria_label = NULL,
  disabled_scientific = NULL,
  formatter = NULL,
  inputmode = NULL,
  parser = NULL,
  readonly = NULL,
  tabindex = NULL,
  validate_event = NULL,
  value_on_clear = NULL,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL,
  session = NULL
) {
  .el_check_bindings("el_input_number", environment())
  .el_check_choices("el_input_number", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_input_number")
  }
  ns_id <- .vue_ui_id(id, session)

  js_min <- .el_infinity(min)
  js_max <- .el_infinity(max)

  num_attrs <- list(
    "v-model" = "value",
    ":min" = "min",
    ":max" = "max",
    ":step" = "step",
    ":step-strictly" = "stepStrictly",
    ":controls" = "controls",
    ":controls-position" = "controlsPosition",
    "@change" = "handleChange"
  )

  # Forwarded to input$<id>_<event>; see .el_event_bindings().
  events <- .el_event_bindings(
    ns_id,
    "el_input_number",
    events,
    on = on
  )
  num_attrs <- c(num_attrs, events$attrs)
  vue_data <- list(
    value = value,
    min = js_min,
    max = js_max,
    step = step,
    stepStrictly = step_strictly,
    controls = controls,
    controlsPosition = controls_position
  )
  el_widget(
    props = .el_props(list(
      disabled = disabled,
      size = size,
      precision = precision,
      placeholder = placeholder,
      label = label,
      name = name,
      align = align,
      aria_label = aria_label,
      disabled_scientific = disabled_scientific,
      formatter = formatter,
      inputmode = inputmode,
      parser = parser,
      readonly = readonly,
      tabindex = tabindex,
      validate_event = validate_event,
      value_on_clear = value_on_clear
    )),
    # Reported as the value changes, debounced, as Shiny's own inputs are
    rate = list(policy = "debounce", delay = 250),
    label = label,
    label_position = label_position,
    label_width = label_width,
    label_suffix = label_suffix,
    required = required,
    error = error,
    show_message = show_message,
    inline_message = inline_message,
    id = ns_id,
    markup = htmltools::tag("el-input-number", num_attrs),
    data = vue_data,
    methods = c(
      events$methods,
      list(
        handleChange = JS(sprintf(
          "function(val) { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s', val); }",
          ns_id
        ))
      )
    ),
    mounted = .vue_mounted_report(stats::setNames("value", ns_id)),
    width = width,
    slots = slots
  )
}


#' @rdname el_input_number
#' @section Updating from the server:
#' Server-side update for [el_input_number()].
#'
#' Every other argument of [el_input_number()] that can change once it is
#' drawn is an argument here too, under the same name. One left `NULL`
#' stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_input_number()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_input_number(session, "age", value = 42)
#'   })
#' }
#' @export
update_el_input_number <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  value = NULL,
  min = NULL,
  max = NULL,
  disabled = NULL,
  label = NULL,
  error = NULL,
  step = NULL,
  step_strictly = NULL,
  precision = NULL,
  size = NULL,
  controls = NULL,
  controls_position = NULL,
  placeholder = NULL,
  name = NULL,
  align = NULL,
  aria_label = NULL,
  disabled_scientific = NULL,
  formatter = NULL,
  inputmode = NULL,
  parser = NULL,
  readonly = NULL,
  tabindex = NULL,
  validate_event = NULL,
  value_on_clear = NULL
) {
  .vue_check_session(session)
  ns_id <- session$ns(id)
  msg <- list(id = ns_id)
  if (!is.null(value)) {
    msg$value <- value
  }
  msg <- .el_form_item_update(msg, label, error)
  msg <- c(
    msg,
    .el_update_props(
      "el_input_number",
      Filter(
        Negate(is.null),
        list(
          min = .el_infinity(min),
          max = .el_infinity(max),
          disabled = disabled,
          step = step,
          step_strictly = step_strictly,
          precision = precision,
          size = size,
          controls = controls,
          controls_position = controls_position,
          placeholder = placeholder,
          name = name,
          align = align,
          aria_label = aria_label,
          disabled_scientific = disabled_scientific,
          formatter = formatter,
          inputmode = inputmode,
          parser = parser,
          readonly = readonly,
          tabindex = tabindex,
          validate_event = validate_event,
          value_on_clear = value_on_clear
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}

#' An R infinity as JavaScript's
#'
#' JSON has no infinity: `Inf` written as a number is `null`, or a large
#' double a writer may not keep exact. Element's own bounds are
#' `Infinity` and `-Infinity`, so an infinite bound is sent as that code.
#'
#' @param x A bound, or `NULL`.
#' @return `x`, or `JS("Infinity")` / `JS("-Infinity")`.
#' @noRd
.el_infinity <- function(x) {
  if (is.numeric(x) && length(x) == 1 && is.infinite(x)) {
    return(JS(if (x > 0) "Infinity" else "-Infinity"))
  }
  x
}
