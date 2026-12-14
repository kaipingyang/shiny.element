#' Element Plus Tooltip
#'
#' A hint shown when the pointer rests on something.
#'
#' @details
#' A component passed as `reference` is rendered as the tooltip's Vue child,
#' as its own element -- a button is the tooltip's trigger itself, the tip
#' placed beside it. It keeps its id: it reports `input$<id>`, and its
#' `update_el_*()`, `call_el()` and shinyjs reach it. In the page that element
#' is `#<id>_container`, marked `[data-shiny-vue-of="<id>"]`; `#<id>` is its
#' host, kept hidden, which carries the binding.
#'
#' @param id Tooltip ID. Auto-generated if `NULL`.
#' @param reference The element the tooltip describes. Any Shiny UI, including
#'   another shiny.element component, rendered as the tooltip's child: see
#'   Details.
#' @param content Text of the hint.
#' @param trigger How it opens: `"hover"` (default), `"click"`, `"focus"` or
#'   `"contextmenu"`, or several of them as a character vector. Element Plus's
#'   `trigger`.
#' @param placement Where the hint appears: `"top"` (default), `"bottom"`,
#'   `"left"`, `"right"`, each also with `-start` and `-end`.
#' @param effect `"dark"` (default) or `"light"`.
#' @param disabled Whether the hint is suppressed.
#' @param offset Offset from the trigger, in pixels.
#' @param hide_after Hide it automatically after this many milliseconds. `0`
#'   (the default) keeps it until the pointer leaves.
#' @param enterable Whether the pointer may move onto the hint itself.
#' @param transition Name of the transition to animate with.
#' @param popper_class Extra class name for the hint.
#' @param popper_options Additional Popper.js options, as a named list.
#' @param width Component width, as a CSS unit.
#' @param append_to Which element the tooltip CONTENT appends to. Element
#'   Plus's `append-to` (CSSSelector / HTMLElement).
#' @param aria_label Same as `aria-label`. Element Plus's `aria-label`
#'   (string).
#' @param arrow_offset Controls the offset (padding) of the tooltip's arrow
#'   relative to the popper. Element Plus's `arrow-offset` (number).
#' @param auto_close Timeout in milliseconds to hide tooltip, not valid in
#'   controlled mode. Element Plus's `auto-close` (number).
#' @param fallback_placements List of possible positions for Tooltip
#'   popper.js. Element Plus's `fallback-placements` (`Placement[]`).
#' @param focus_on_target When triggering tooltips through hover, whether to
#'   focus the trigger element, which improves accessibility. Element Plus's
#'   `focus-on-target` (boolean).
#' @param persistent When tooltip inactive and `persistent` is `false` ,
#'   tooltip will be destroyed. Element Plus's `persistent` (boolean).
#' @param popper_style Custom style for Tooltip's popper. Element Plus's
#'   `popper-style` (string / object).
#' @param raw_content Whether `content` is treated as HTML string. Element
#'   Plus's `raw-content` (boolean).
#' @param show_after Delay of appearance, in millisecond, not valid in
#'   controlled mode. Element Plus's `show-after` (number).
#' @param show_arrow Whether the tooltip content has an arrow. Element Plus's
#'   `show-arrow` (boolean).
#' @param teleported Whether tooltip content is teleported, if `true` it will
#'   be teleported to where `append-to` sets. Element Plus's `teleported`
#'   (boolean).
#' @param trigger_keys When you click the mouse to focus on the trigger
#'   element, you can define a set of keyboard codes to control the display of
#'   tooltip through the keyboard, not valid in controlled mode. Element
#'   Plus's `trigger-keys` (Array).
#' @param virtual_ref A CSS selector, `"#help-icon"`, for an element elsewhere
#'   on the page that the tooltip is attached to, in place of a trigger of its
#'   own. Element Plus's `virtual-ref` takes the element itself; the selector
#'   is looked up in the browser.
#' @param virtual_triggering Whether virtual triggering is enabled. Element
#'   Plus's `virtual-triggering` (boolean); `TRUE` when `virtual_ref` is
#'   given.
#' @param visible Visibility of Tooltip. Element Plus's `visible` (boolean).
#' @param session In `el_tooltip()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_tooltip()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @return A Shiny UI element.
#' @template events
#' @template on
#' @section Shiny inputs:
#' `r .el_events_md("el_tooltip")`
#'
#' @examples
#' # A plain tag as the reference
#' el_tooltip(
#'   "hint",
#'   el$button(type = "primary", "Save"),
#'   content = "Writes to disk"
#' )
#'
#' # Or a component, which keeps working
#' el_tooltip("hint", el_button("save", "Save"), content = "Writes to disk")
#'
#' el_tooltip(
#'   "hint",
#'   reference = el$button(type = "danger", "Delete"),
#'   content = "This cannot be undone",
#'   placement = "right",
#'   effect = "light"
#' )
#' @section Binding:
#' `r .el_args_md("el_tooltip")`
#'
#' @export
el_tooltip <- function(
  id = NULL,
  reference = NULL,
  content = NULL,
  trigger = NULL,
  placement = NULL,
  effect = NULL,
  disabled = NULL,
  offset = NULL,
  hide_after = NULL,
  enterable = NULL,
  transition = NULL,
  popper_class = NULL,
  popper_options = NULL,
  append_to = NULL,
  aria_label = NULL,
  arrow_offset = NULL,
  auto_close = NULL,
  fallback_placements = NULL,
  focus_on_target = NULL,
  persistent = NULL,
  popper_style = NULL,
  raw_content = NULL,
  show_after = NULL,
  show_arrow = NULL,
  teleported = NULL,
  trigger_keys = NULL,
  virtual_ref = NULL,
  virtual_triggering = NULL,
  visible = NULL,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL,
  session = NULL
) {
  .el_check_bindings("el_tooltip", environment())
  .el_check_choices("el_tooltip", environment())
  if (!is.null(trigger) && !is.character(trigger)) {
    stop(
      "`trigger` is how the tooltip opens (\"hover\", \"click\", ...); ",
      "give the element it describes as `reference`.",
      call. = FALSE
    )
  }
  if (is.null(id)) {
    id <- .vue_auto_id("el_tooltip")
  }
  ns_id <- .vue_ui_id(id, session)

  attrs <- list()

  events <- .el_event_bindings(
    ns_id,
    "el_tooltip",
    events,
    on = on
  )
  attrs <- c(attrs, events$attrs)

  el_widget(
    data = list(),
    props = .el_props(
      list(
        content = content,
        placement = placement,
        effect = effect,
        disabled = disabled,
        offset = offset,
        hide_after = hide_after,
        enterable = enterable,
        transition = transition,
        popper_class = popper_class,
        popper_options = popper_options,
        append_to = append_to,
        aria_label = aria_label,
        arrow_offset = arrow_offset,
        auto_close = auto_close,
        fallback_placements = fallback_placements,
        focus_on_target = focus_on_target,
        persistent = persistent,
        popper_style = popper_style,
        raw_content = raw_content,
        show_after = show_after,
        show_arrow = show_arrow,
        teleported = teleported,
        trigger = trigger,
        trigger_keys = trigger_keys,
        virtual_ref = virtual_ref,
        virtual_triggering = virtual_triggering,
        visible = visible
      ),
      was = "tip"
    ),
    id = ns_id,
    # a component given as the reference is rendered as the tooltip's
    # child, its trigger (.vue_islands())
    markup = htmltools::tag("el-tooltip", c(attrs, list(reference))),
    methods = events$methods,
    width = width,
    slots = slots
  )
}


#' @rdname el_tooltip
#' @section Updating from the server:
#' Server-side update for [el_tooltip()]. Setting `visible` shows or hides
#' the hint, which then stays as set: Element Plus's tooltip is controlled by
#' its `visible` once that is given.
#'
#' `update_el_tooltip()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$explain, {
#'     update_el_tooltip(session, "hint", content = why_disabled())
#'   })
#' }
#' @export
update_el_tooltip <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  content = NULL,
  disabled = NULL,
  visible = NULL,
  virtual_ref = NULL,
  trigger = NULL,
  placement = NULL,
  effect = NULL,
  offset = NULL,
  hide_after = NULL,
  enterable = NULL,
  transition = NULL,
  popper_class = NULL,
  popper_options = NULL,
  append_to = NULL,
  aria_label = NULL,
  arrow_offset = NULL,
  auto_close = NULL,
  fallback_placements = NULL,
  focus_on_target = NULL,
  persistent = NULL,
  popper_style = NULL,
  raw_content = NULL,
  show_after = NULL,
  show_arrow = NULL,
  teleported = NULL,
  trigger_keys = NULL,
  virtual_triggering = NULL
) {
  .vue_check_session(session)
  .el_check_choices("el_tooltip", environment())
  ns_id <- session$ns(id)
  msg <- list(id = ns_id)
  msg <- c(
    msg,
    .el_update_props(
      "el_tooltip",
      Filter(
        Negate(is.null),
        list(
          content = content,
          disabled = disabled,
          visible = visible,
          virtual_ref = virtual_ref,
          trigger = trigger,
          placement = placement,
          effect = effect,
          offset = offset,
          hide_after = hide_after,
          enterable = enterable,
          transition = transition,
          popper_class = popper_class,
          popper_options = popper_options,
          append_to = append_to,
          aria_label = aria_label,
          arrow_offset = arrow_offset,
          auto_close = auto_close,
          fallback_placements = fallback_placements,
          focus_on_target = focus_on_target,
          persistent = persistent,
          popper_style = popper_style,
          raw_content = raw_content,
          show_after = show_after,
          show_arrow = show_arrow,
          teleported = teleported,
          trigger_keys = trigger_keys,
          virtual_triggering = virtual_triggering
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
