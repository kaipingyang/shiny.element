#' Element Plus Drawer
#'
#' A panel that slides in from an edge of the viewport.
#'
#' Element Plus's own `el-drawer`. The body, the footer and a title of
#' markup may hold any Shiny UI and this package's components.
#'
#' @param id Drawer ID. Auto-generated UUID if `NULL`.
#' @param title Header text.
#' @param content Drawer body. Any tag or tagList, including this package's
#'   own components.
#' @param footer Footer content, usually buttons. `NULL` for none.
#' @param visible Whether it starts open: Element Plus's `model-value`.
#' @param direction Edge it slides from: `"rtl"` (from the right, the
#'   default), `"ltr"`, `"ttb"` or `"btt"`.
#' @param size Width for a horizontal drawer, height for a vertical one.
#' @param resizable Let the drawer be resized by dragging its inner edge.
#' @param modal Show the backdrop.
#' @param modal_penetrable Let clicks through the backdrop to the page
#'   beneath, when `modal = FALSE`.
#' @param with_header Show the header bar.
#' @param show_close Show the close button in the header.
#' @param close_on_click_modal Close when the backdrop is clicked. (Element
#'   UI's `wrapper-closable`.)
#' @param close_on_press_escape Close on Escape.
#' @param lock_scroll Whether the page stops scrolling while it is open.
#' @param custom_class Extra class name for the panel.
#' @param modal_class,header_class,body_class,footer_class Extra class names
#'   for the backdrop, the header, the body and the footer.
#' @param append_to A CSS selector for where the overlay goes when it opens,
#'   so a container's `overflow` or `transform` cannot clip it. Its
#'   components keep working; they are moved, not re-created.
#' @param append_to_body `append_to = "body"`.
#' @param open_delay,close_delay Milliseconds to wait before opening and
#'   closing.
#' @param z_index The overlay's z-index, instead of the next one Element Plus
#'   hands out.
#' @param header_aria_level The title's `aria-level`. Default `"2"`.
#' @param destroy_on_close Re-create the content each time it opens, and remove
#'   it when it closes: inputs inside start from their initial values again.
#' @param before_close `htmltools::JS()` function `function(done)`, run when
#'   the user closes it -- by the cross, the backdrop or Escape; call `done()`
#'   to let it close.
#' @param session In `el_drawer()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_drawer()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @template events
#' @section Shiny inputs:
#' `r .el_events_md("el_drawer")`
#'
#' @section Element methods:
#' Callable with [call_el()]: `handleClose()` closes it the way the user
#' would, through `before_close` (`closeDrawer()`, Element UI's name, too).
#'
#' @return A Shiny UI element.
#'
#' @examples
#' el_drawer("w1", title = "Settings", content = shiny::tags$p("Body"))
#'
#' # Sliding up from the bottom, holding other components
#' el_drawer(
#'   "w2",
#'   title = "Filters",
#'   direction = "btt",
#'   size = "40%",
#'   content = shiny::tagList(el_input("q"), el_switch("live"))
#' )
#' @section Binding:
#' `r .el_args_md("el_drawer")`
#'
#' @export
el_drawer <- function(
  id = NULL,
  title = "",
  content = NULL,
  visible = FALSE,
  direction = "rtl",
  size = "30%",
  modal = TRUE,
  with_header = TRUE,
  show_close = TRUE,
  close_on_press_escape = TRUE,
  custom_class = NULL,
  append_to_body = FALSE,
  destroy_on_close = FALSE,
  before_close = NULL,
  footer = NULL,
  resizable = FALSE,
  modal_penetrable = FALSE,
  close_on_click_modal = TRUE,
  lock_scroll = TRUE,
  modal_class = NULL,
  header_class = NULL,
  body_class = NULL,
  footer_class = NULL,
  append_to = NULL,
  open_delay = NULL,
  close_delay = NULL,
  z_index = NULL,
  header_aria_level = "2",
  events = NULL,
  session = NULL
) {
  .el_check_bindings("el_drawer", environment())
  .el_check_choices("el_drawer", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_drawer")
  }
  ns_id <- .vue_ui_id(id, session)
  if (!inherits(visible, "vue_binding")) {
    visible <- isTRUE(shiny::restoreInput(ns_id, visible))
  }
  .el_overlay_widget(
    "el-drawer",
    "el_drawer",
    ns_id,
    title = title,
    content = content,
    footer = footer,
    visible = visible,
    custom_class = custom_class,
    events = events,
    props = list(
      direction = direction,
      size = size,
      modal = modal,
      with_header = with_header,
      show_close = show_close,
      close_on_press_escape = close_on_press_escape,
      append_to_body = append_to_body,
      destroy_on_close = destroy_on_close,
      before_close = before_close,
      resizable = resizable,
      modal_penetrable = modal_penetrable,
      close_on_click_modal = close_on_click_modal,
      lock_scroll = lock_scroll,
      modal_class = modal_class,
      header_class = header_class,
      body_class = body_class,
      footer_class = footer_class,
      append_to = append_to,
      open_delay = open_delay,
      close_delay = close_delay,
      z_index = z_index,
      header_aria_level = header_aria_level
    )
  )
}


#' @rdname el_drawer
#' @section Updating from the server:
#' Server-side update for [el_drawer()]: whether it shows, its title, its
#' size, the edge it slides from (`direction`), and how it behaves -- `modal`,
#' `with_header`, `show_close`, `close_on_click_modal`,
#' `close_on_press_escape`, `lock_scroll`, and every other of Element's
#' props [el_drawer()] takes (`NA` for Element's default) -- as Element's
#' props, reactive there.
#'
#' `update_el_drawer()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_drawer(session, "settings", visible = TRUE)
#'   })
#' }
#' @export
update_el_drawer <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  visible = NULL,
  title = NULL,
  size = NULL,
  direction = NULL,
  modal = NULL,
  with_header = NULL,
  show_close = NULL,
  close_on_click_modal = NULL,
  close_on_press_escape = NULL,
  lock_scroll = NULL,
  append_to_body = NULL,
  destroy_on_close = NULL,
  before_close = NULL,
  resizable = NULL,
  modal_penetrable = NULL,
  modal_class = NULL,
  header_class = NULL,
  body_class = NULL,
  footer_class = NULL,
  append_to = NULL,
  open_delay = NULL,
  close_delay = NULL,
  z_index = NULL,
  header_aria_level = NULL
) {
  .vue_check_session(session)
  if (!is.null(direction)) {
    direction <- match.arg(direction, c("rtl", "ltr", "ttb", "btt"))
  }
  .el_overlay_update(
    session,
    id,
    "el_drawer",
    visible = visible,
    title = title,
    props = list(
      size = size,
      direction = direction,
      modal = modal,
      with_header = with_header,
      show_close = show_close,
      close_on_click_modal = close_on_click_modal,
      close_on_press_escape = close_on_press_escape,
      lock_scroll = lock_scroll,
      append_to_body = append_to_body,
      destroy_on_close = destroy_on_close,
      before_close = before_close,
      resizable = resizable,
      modal_penetrable = modal_penetrable,
      modal_class = modal_class,
      header_class = header_class,
      body_class = body_class,
      footer_class = footer_class,
      append_to = append_to,
      open_delay = open_delay,
      close_delay = close_delay,
      z_index = z_index,
      header_aria_level = header_aria_level
    )
  )
}
