#' Element Plus Confirmation Bubble
#'
#' A small confirmation prompt anchored to the element that triggers it,
#' for actions that warrant a check but not a dialog.
#'
#' @param id Popconfirm ID. Auto-generated if `NULL`.
#' @param reference The element that opens the prompt. Any Shiny UI,
#'   including another shiny.element component, rendered there as this one's
#'   child, keeping its own id and `update_el_*()`.
#' @param title The question.
#' @param confirm_button_text,cancel_button_text Button labels.
#' @param confirm_button_type,cancel_button_type Button types, as in
#'   [el_button()]. Default `"primary"` and `"text"`.
#' @param icon Icon class shown beside the question.
#' @param icon_color Colour of that icon.
#' @param hide_icon Whether to leave the icon out. Default `FALSE`.
#' @param popconfirm_width Width of the prompt: pixels, or a CSS width; at
#'   least 150px. Element Plus's `width`, named apart from `width` (the
#'   component's own box) as [el_popover()]'s `popover_width` is.
#' @param ... Any other attribute of Element Plus's tooltip, which the popconfirm
#'   inherits, in snake_case: `enterable = FALSE`, `offset = 20`.
#' @param width Component width, as a CSS unit.
#' @param effect Tooltip theme, built-in theme: `dark` / `light`. Element
#'   Plus's `effect` ('dark' | 'light' / string).
#' @param placement Where the popup goes: `"top"`, `"bottom-start"` and
#'   the rest of the tooltip's placements. Passed through to its tooltip, as
#'   upstream passes it. Default `"bottom"`.
#' @param hide_after Delay of disappear, in millisecond. Element Plus's
#'   `hide-after` (number).
#' @param persistent When popconfirm inactive and `persistent` is `false` ,
#'   popconfirm will be destroyed. Element Plus's `persistent` (boolean).
#' @param teleported Whether popconfirm is teleported to the body. Element
#'   Plus's `teleported` (boolean).
#' @param session In `el_popconfirm()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_popconfirm()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @template on
#' @section Shiny inputs:
#' `r .el_events_md("el_popconfirm")`
#'
#' @return A Shiny UI element.
#' @examples
#' el_popconfirm(
#'   "del",
#'   reference = el$button(type = "danger", "Delete"),
#'   title = "Delete this row?"
#' )
#'
#' if (interactive()) {
#'   library(shiny)
#'   ui <- el_page(
#'     el_popconfirm(
#'       "del",
#'       reference = el$button(type = "danger", "Delete"),
#'       title = "Delete this row?"
#'     )
#'   )
#'   server <- function(input, output, session) {
#'     observeEvent(input$del_confirm, {
#'       showNotification("Deleted")
#'     })
#'   }
#'   shinyApp(ui, server)
#' }
#' @section Binding:
#' `r .el_args_md("el_popconfirm")`
#'
#' @export
el_popconfirm <- function(
  id = NULL,
  reference = NULL,
  title = NULL,
  confirm_button_text = NULL,
  cancel_button_text = NULL,
  confirm_button_type = NULL,
  cancel_button_type = NULL,
  icon = NULL,
  icon_color = NULL,
  hide_icon = NULL,
  effect = NULL,
  hide_after = NULL,
  persistent = NULL,
  teleported = NULL,
  popconfirm_width = NULL,
  ...,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL,
  placement = NULL
) {
  .el_check_bindings("el_popconfirm", environment())
  .el_check_choices("el_popconfirm", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_popconfirm")
  }
  ns_id <- .vue_ui_id(id, session)

  attrs <- list(
    # Element 2.13 emitted these as onConfirm and onCancel; 2.15 renamed them
    # to confirm and cancel. Bound under the old names they are simply never
    # heard, so the prompt still opens and closes but reports nothing.
    "@confirm" = "handleConfirm",
    "@cancel" = "handleCancel"
  )

  methods <- list(
    handleConfirm = JS(sprintf(
      "function() { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s_confirm', true, {priority: 'event'}); }",
      ns_id
    )),
    handleCancel = JS(sprintf(
      "function() { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s_cancel', true, {priority: 'event'}); }",
      ns_id
    ))
  )
  # a component given as the reference is rendered there as a child of
  # this one (.vue_islands())
  children <- if (is.null(reference)) {
    list()
  } else {
    list(
      .vue_slot("reference", htmltools::tags$span(.el_resolve(reference)))
    )
  }

  el_widget(
    data = list(),
    props = .el_props(
      list(
        title = title,
        confirm_button_text = confirm_button_text,
        cancel_button_text = cancel_button_text,
        confirm_button_type = confirm_button_type,
        cancel_button_type = cancel_button_type,
        icon = .el_icon_name(icon),
        icon_color = icon_color,
        hide_icon = hide_icon,
        effect = effect,
        hide_after = hide_after,
        persistent = persistent,
        teleported = teleported,
        placement = placement,
        popconfirm_width = popconfirm_width,
        ...
      ),
      rename = c(popconfirm_width = "width"),
      was = "pc"
    ),
    id = ns_id,
    markup = htmltools::tag("el-popconfirm", c(attrs, children)),
    methods = methods,
    width = width,
    slots = slots,
    on = on
  )
}


#' @rdname el_popconfirm
#' @section Updating from the server:
#' Server-side update for [el_popconfirm()].
#'
#' `update_el_popconfirm()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$row_click, {
#'     update_el_popconfirm(
#'       session,
#'       "del",
#'       title = paste0("Delete ", selected_name(), "?")
#'     )
#'   })
#' }
#' @export
update_el_popconfirm <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  title = NULL,
  confirm_button_text = NULL,
  cancel_button_text = NULL,
  confirm_button_type = NULL,
  cancel_button_type = NULL,
  icon = NULL,
  icon_color = NULL,
  hide_icon = NULL,
  effect = NULL,
  hide_after = NULL,
  persistent = NULL,
  teleported = NULL,
  placement = NULL
) {
  .vue_check_session(session)
  .el_check_choices("el_popconfirm", environment())
  ns_id <- session$ns(id)
  msg <- list(id = ns_id)
  msg <- c(
    msg,
    .el_update_props(
      "el_popconfirm",
      Filter(
        Negate(is.null),
        list(
          title = title,
          confirm_button_text = confirm_button_text,
          cancel_button_text = cancel_button_text,
          confirm_button_type = confirm_button_type,
          cancel_button_type = cancel_button_type,
          icon = icon,
          icon_color = icon_color,
          hide_icon = hide_icon,
          effect = effect,
          hide_after = hide_after,
          persistent = persistent,
          teleported = teleported,
          placement = placement
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
