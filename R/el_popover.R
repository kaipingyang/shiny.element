#' Element Plus Popover
#'
#' A card shown on click or hover, with a title and body.
#'
#' @param id Popover ID. Auto-generated if `NULL`.
#' @param reference The element the popover hangs off. Any Shiny UI,
#'   including another shiny.element component, rendered there as the
#'   popover's child, keeping its own id and `update_el_*()`.
#' @param title Title of the card.
#' @param content Body text. For richer content pass `body`.
#' @param body Body markup, used instead of `content`. A component here is
#'   rendered there as a component of its own.
#' @param trigger How it opens: `"click"`, `"focus"`, `"hover"` (default) or
#'   `"contextmenu"`.
#' @param placement Where it appears: `"bottom"` (default), `"top"`, `"left"`,
#'   `"right"`, each also with `-start` and `-end`.
#' @param popover_width Width of the card, in pixels. Element's own `width`
#'   prop, named apart from `width` so the two are not confused.
#' @param disabled Whether the popover is suppressed.
#' @param offset Offset from the reference, in pixels.
#' @param transition Name of the transition to animate with.
#' @param popper_class Extra class name for the card.
#' @param popper_options Additional Popper.js options, as a named list.
#' @param width Component width, as a CSS unit.
#' @param append_to Which element the popover CONTENT appends to. Element
#'   Plus's `append-to` (CSSSelector / HTMLElement).
#' @param auto_close Timeout in milliseconds to hide tooltip, not valid in
#'   controlled mode. Element Plus's `auto-close` (number).
#' @param effect Tooltip theme, built-in theme: `dark` / `light`. Element
#'   Plus's `effect` ('dark' | 'light' / string).
#' @param hide_after Delay of disappear, in millisecond, not valid in
#'   controlled mode. Element Plus's `hide-after` (number).
#' @param persistent When popover inactive and `persistent` is `false` ,
#'   popover will be destroyed. Element Plus's `persistent` (boolean).
#' @param popper_style Custom style for popover. Element Plus's `popper-style`
#'   (string / object).
#' @param show_after Delay of appearance, in millisecond, not valid in
#'   controlled mode. Element Plus's `show-after` (number).
#' @param show_arrow Whether a tooltip arrow is displayed or not. For more
#'   info, please refer to ElPopper. Element Plus's `show-arrow` (boolean).
#' @param teleported Whether popover dropdown is teleported to the body.
#'   Element Plus's `teleported` (boolean).
#' @param trigger_keys When you click the mouse to focus on the trigger
#'   element, you can define a set of keyboard codes to control the display of
#'   popover through the keyboard, not valid in controlled mode. Element
#'   Plus's `trigger-keys` (Array).
#' @param ... Any other attribute of Element Plus's tooltip, which the popover
#'   inherits, in snake_case: `enterable = FALSE`, `offset = 20`.
#' @param virtual_ref A CSS selector, `"#help-icon"`, for an element elsewhere
#'   on the page that the popover is attached to, in place of a trigger of its
#'   own. Element Plus's `virtual-ref` takes the element itself; the selector
#'   is looked up in the browser.
#' @param virtual_triggering Whether virtual triggering is enabled. Element
#'   Plus's `virtual-triggering` (boolean); `TRUE` when `virtual_ref` is
#'   given.
#' @param visible Whether popover is visible. Element Plus's `visible`
#'   (boolean / null).
#' @param tabindex Tabindex of Popover. Element Plus's `tabindex` (number /
#'   string).
#' @param session In `el_popover()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_popover()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @template events
#' @template on
#' @section Shiny inputs:
#' `r .el_events_md("el_popover")`
#'
#' @return A Shiny UI element.
#' @examples
#' el_popover(
#'   "info",
#'   reference = el$button("Details"),
#'   title = "March",
#'   content = "Revenue up 4% on February."
#' )
#'
#' # Hover, with markup in the body
#' el_popover(
#'   "info",
#'   reference = el$button("Details"),
#'   body = shiny::tags$ul(shiny::tags$li("One"), shiny::tags$li("Two")),
#'   trigger = "hover",
#'   placement = "right"
#' )
#' @section Binding:
#' `r .el_args_md("el_popover")`
#'
#' @export
el_popover <- function(
  id = NULL,
  reference = NULL,
  title = NULL,
  content = NULL,
  body = NULL,
  trigger = NULL,
  placement = NULL,
  popover_width = NULL,
  disabled = NULL,
  offset = NULL,
  transition = NULL,
  popper_class = NULL,
  popper_options = NULL,
  tabindex = NULL,
  append_to = NULL,
  auto_close = NULL,
  effect = NULL,
  hide_after = NULL,
  persistent = NULL,
  popper_style = NULL,
  show_after = NULL,
  show_arrow = NULL,
  teleported = NULL,
  trigger_keys = NULL,
  virtual_ref = NULL,
  virtual_triggering = NULL,
  visible = NULL,
  ...,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL,
  session = NULL
) {
  .el_check_bindings("el_popover", environment())
  .el_check_choices("el_popover", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_popover")
  }
  ns_id <- .vue_ui_id(id, session)

  attrs <- list()
  events <- .el_event_bindings(
    ns_id,
    "el_popover",
    events,
    on = on
  )
  attrs <- c(attrs, events$attrs)

  # components in the reference and the body are rendered there as
  # children of this one (.vue_islands())
  children <- list(.el_resolve(body))
  if (!is.null(reference)) {
    children <- c(
      children,
      list(
        .vue_slot("reference", htmltools::tags$span(.el_resolve(reference)))
      )
    )
  }

  el_widget(
    data = list(),
    props = .el_props(
      list(
        popover_width = popover_width,
        title = title,
        content = content,
        trigger = trigger,
        placement = placement,
        disabled = disabled,
        offset = offset,
        transition = transition,
        popper_class = popper_class,
        popper_options = popper_options,
        tabindex = tabindex,
        append_to = append_to,
        auto_close = auto_close,
        effect = effect,
        hide_after = hide_after,
        persistent = persistent,
        popper_style = popper_style,
        show_after = show_after,
        show_arrow = show_arrow,
        teleported = teleported,
        trigger_keys = trigger_keys,
        virtual_ref = virtual_ref,
        virtual_triggering = virtual_triggering,
        visible = visible,
        ...
      ),
      fields = c(popover_width = "popoverWidth"),
      rename = c(popover_width = "width"),
      was = "pop"
    ),
    id = ns_id,
    markup = htmltools::tag("el-popover", c(attrs, children)),
    methods = events$methods,
    width = width,
    slots = slots
  )
}


#' @rdname el_popover
#' @section Updating from the server:
#' Server-side update for [el_popover()]. Setting `visible` opens or closes
#' the card, which then stays as set: Element Plus's popover is controlled by
#' its `visible` once that is given.
#'
#' `update_el_popover()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$explain, {
#'     update_el_popover(session, "info", content = summary_text(), visible = TRUE)
#'   })
#' }
#' @export
update_el_popover <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  title = NULL,
  content = NULL,
  disabled = NULL,
  visible = NULL,
  trigger = NULL,
  placement = NULL,
  popover_width = NULL,
  offset = NULL,
  transition = NULL,
  popper_class = NULL,
  popper_options = NULL,
  tabindex = NULL,
  append_to = NULL,
  auto_close = NULL,
  effect = NULL,
  hide_after = NULL,
  persistent = NULL,
  popper_style = NULL,
  show_after = NULL,
  show_arrow = NULL,
  teleported = NULL,
  trigger_keys = NULL,
  virtual_ref = NULL,
  virtual_triggering = NULL
) {
  .vue_check_session(session)
  .el_check_choices("el_popover", environment())
  ns_id <- session$ns(id)
  msg <- list(id = ns_id)
  msg <- c(
    msg,
    .el_update_props(
      "el_popover",
      Filter(
        Negate(is.null),
        list(
          title = title,
          content = content,
          disabled = disabled,
          visible = visible,
          trigger = trigger,
          placement = placement,
          popover_width = popover_width,
          offset = offset,
          transition = transition,
          popper_class = popper_class,
          popper_options = popper_options,
          tabindex = tabindex,
          append_to = append_to,
          auto_close = auto_close,
          effect = effect,
          hide_after = hide_after,
          persistent = persistent,
          popper_style = popper_style,
          show_after = show_after,
          show_arrow = show_arrow,
          teleported = teleported,
          trigger_keys = trigger_keys,
          virtual_ref = virtual_ref,
          virtual_triggering = virtual_triggering
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
