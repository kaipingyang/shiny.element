#' Element Plus Dialog
#'
#' A modal dialog.
#'
#' Element Plus's own `el-dialog`. The body, the footer and a title of
#' markup may hold any Shiny UI and this package's components.
#'
#' @param id Dialog ID. Auto-generated UUID if `NULL`.
#' @param title Header text. `""` renders the header bar without a title.
#' @param content Dialog body. Any tag or tagList, including this package's
#'   own components.
#' @param footer Footer content, usually buttons. `NULL` for none.
#' @param visible Whether it starts open: Element Plus's `model-value`.
#' @param width Dialog width, e.g. `"50%"` or `"600px"`.
#' @param top Distance from the top of the viewport. Ignored when
#'   `fullscreen = TRUE` or `align_center = TRUE`.
#' @param fullscreen Fill the viewport.
#' @param modal Show the backdrop.
#' @param modal_penetrable Let clicks through the backdrop to the page
#'   beneath, when `modal = FALSE`.
#' @param close_on_click_modal Close when the backdrop is clicked.
#' @param close_on_press_escape Close on Escape.
#' @param show_close Show the close button in the header.
#' @param close_icon The close button's icon, by name. Default `"Close"`.
#' @param center Centre the header and footer.
#' @param align_center Centre the dialog in the viewport, vertically too.
#' @param draggable Let the dialog be dragged by its header.
#' @param overflow With `draggable`, let it be dragged past the viewport.
#'   `align_center`, `draggable` and `overflow` left `NULL` are off, or a
#'   config provider's [el_config_provider(dialog =)][el_config_provider].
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
#' @param transition The name of the transition it plays, instead of
#'   Element's `"dialog-fade"`.
#' @param destroy_on_close Re-create the content each time it opens, and remove
#'   it when it closes: inputs inside start from their initial values again.
#' @param before_close `htmltools::JS()` function `function(done)`, run when
#'   the user closes it -- by the cross, the backdrop or Escape; call `done()`
#'   to let it close.
#' @param session In `el_dialog()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_dialog()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @template events
#' @section Shiny inputs:
#' `r .el_events_md("el_dialog")`
#'
#' @section Element methods:
#' Callable with [call_el()]: `resetPosition()` puts a dragged dialog back.
#'
#' @return A Shiny UI element.
#'
#' @examples
#' el_dialog(
#'   "d1",
#'   title = "Confirm",
#'   content = shiny::tags$p("Are you sure?"),
#'   footer = el_button("ok", "OK", type = "primary")
#' )
#'
#' # The body can hold other components
#' el_dialog(
#'   "d2",
#'   title = "Filters",
#'   draggable = TRUE,
#'   content = shiny::tagList(el_input("q"), el_switch("live"))
#' )
#' @section Binding:
#' `r .el_args_md("el_dialog")`
#'
#' @export
el_dialog <- function(
  id = NULL,
  title = "",
  content = NULL,
  footer = NULL,
  visible = FALSE,
  width = "50%",
  top = "15vh",
  fullscreen = FALSE,
  modal = TRUE,
  close_on_click_modal = TRUE,
  close_on_press_escape = TRUE,
  show_close = TRUE,
  center = FALSE,
  lock_scroll = TRUE,
  custom_class = NULL,
  append_to_body = FALSE,
  destroy_on_close = FALSE,
  before_close = NULL,
  modal_penetrable = FALSE,
  close_icon = NULL,
  align_center = NULL,
  draggable = NULL,
  overflow = NULL,
  modal_class = NULL,
  header_class = NULL,
  body_class = NULL,
  footer_class = NULL,
  append_to = NULL,
  open_delay = NULL,
  close_delay = NULL,
  z_index = NULL,
  header_aria_level = "2",
  transition = NULL,
  events = NULL,
  session = NULL
) {
  .el_check_bindings("el_dialog", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_dialog")
  }
  ns_id <- .vue_ui_id(id, session)
  if (!inherits(visible, "vue_binding")) {
    visible <- isTRUE(shiny::restoreInput(ns_id, visible))
  }
  .el_overlay_widget(
    "el-dialog",
    "el_dialog",
    ns_id,
    title = title,
    content = content,
    footer = footer,
    visible = visible,
    custom_class = custom_class,
    events = events,
    props = list(
      width = width,
      top = top,
      fullscreen = fullscreen,
      modal = modal,
      close_on_click_modal = close_on_click_modal,
      close_on_press_escape = close_on_press_escape,
      show_close = show_close,
      center = center,
      lock_scroll = lock_scroll,
      append_to_body = append_to_body,
      destroy_on_close = destroy_on_close,
      before_close = before_close,
      modal_penetrable = modal_penetrable,
      close_icon = if (
        !is.null(close_icon) && !inherits(close_icon, "vue_binding")
      ) {
        .el_icon_name(close_icon)
      } else {
        close_icon
      },
      align_center = align_center,
      draggable = draggable,
      overflow = overflow,
      modal_class = modal_class,
      header_class = header_class,
      body_class = body_class,
      footer_class = footer_class,
      append_to = append_to,
      open_delay = open_delay,
      close_delay = close_delay,
      z_index = z_index,
      header_aria_level = header_aria_level,
      transition = transition
    )
  )
}


#' @rdname el_dialog
#' @section Updating from the server:
#' Server-side update for [el_dialog()]: whether it shows, its title and
#' width, and how it looks and behaves -- `top`, `fullscreen`, `modal`,
#' `close_on_click_modal`, `close_on_press_escape`, `show_close`, `center`,
#' `lock_scroll`, `draggable`, `overflow`, `align_center`, and every other
#' of Element's props [el_dialog()] takes (`NA` for Element's default) --
#' as Element's props, reactive there.
#'
#' `update_el_dialog()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_dialog(session, "confirm", visible = TRUE)
#'   })
#' }
#' @export
update_el_dialog <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  visible = NULL,
  title = NULL,
  width = NULL,
  top = NULL,
  fullscreen = NULL,
  modal = NULL,
  close_on_click_modal = NULL,
  close_on_press_escape = NULL,
  show_close = NULL,
  center = NULL,
  lock_scroll = NULL,
  draggable = NULL,
  overflow = NULL,
  align_center = NULL,
  append_to_body = NULL,
  destroy_on_close = NULL,
  before_close = NULL,
  modal_penetrable = NULL,
  close_icon = NULL,
  modal_class = NULL,
  header_class = NULL,
  body_class = NULL,
  footer_class = NULL,
  append_to = NULL,
  open_delay = NULL,
  close_delay = NULL,
  z_index = NULL,
  header_aria_level = NULL,
  transition = NULL
) {
  .vue_check_session(session)
  .el_overlay_update(
    session,
    id,
    "el_dialog",
    visible = visible,
    title = title,
    props = list(
      width = width,
      top = top,
      fullscreen = fullscreen,
      modal = modal,
      close_on_click_modal = close_on_click_modal,
      close_on_press_escape = close_on_press_escape,
      show_close = show_close,
      center = center,
      lock_scroll = lock_scroll,
      draggable = draggable,
      overflow = overflow,
      align_center = align_center,
      append_to_body = append_to_body,
      destroy_on_close = destroy_on_close,
      before_close = before_close,
      modal_penetrable = modal_penetrable,
      close_icon = if (!is.null(close_icon) && !identical(close_icon, NA)) {
        .el_icon_name(close_icon)
      } else {
        close_icon
      },
      modal_class = modal_class,
      header_class = header_class,
      body_class = body_class,
      footer_class = footer_class,
      append_to = append_to,
      open_delay = open_delay,
      close_delay = close_delay,
      z_index = z_index,
      header_aria_level = header_aria_level,
      transition = transition
    )
  )
}

#' A dialog or a drawer: Element's own, as a component
#'
#' What the overlay holds -- the content, a footer, a title of markup -- is
#' rendered in its slots: Shiny UI as islands, this package's components as
#' its children (`.vue_islands()`). Its value, `input$<id>`, is whether it
#' is open; Element's props are optional props, its events forwarded.
#'
#' @param tag `"el-dialog"` or `"el-drawer"`.
#' @param fn The R function's name, for its events and props.
#' @param ns_id The namespaced id.
#' @param title Text, or a tag (Element's `header` slot).
#' @param content,footer UI.
#' @param visible Whether it starts open, or a binding.
#' @param custom_class A class for the panel.
#' @param events The events asked for.
#' @param props Element's props, by their R names.
#' @return A Shiny UI element.
#' @noRd
.el_overlay_widget <- function(
  tag,
  fn,
  ns_id,
  title,
  content,
  footer,
  visible,
  custom_class,
  events,
  props
) {
  forwarded <- .el_event_bindings(ns_id, fn, events)
  # text as it is: not read by Vue as a template ({{ }})
  text <- function(x) {
    if (is.character(x)) {
      htmltools::tags$span(`v-pre` = NA, x)
    } else {
      .el_resolve(x)
    }
  }
  title_text <- is.null(title) ||
    is.character(title) ||
    inherits(title, "vue_binding")
  slots <- list()
  if (!title_text) {
    slots <- c(
      slots,
      list(.vue_slot(
        "header",
        htmltools::tags$span(
          role = "heading",
          class = paste0(tag, "__title"),
          title
        )
      ))
    )
  }
  if (!is.null(footer)) {
    slots <- c(slots, list(.vue_slot("footer", text(footer))))
  }
  markup <- htmltools::tag(
    tag,
    c(
      list(
        "v-model" = "visible",
        ":title" = "title",
        # Shiny looks again at what it shows, opened: an output held back
        # while it was hidden is drawn
        "@opened" = "elShown"
      ),
      if (!is.null(custom_class)) list(class = custom_class),
      forwarded$attrs,
      if (!is.null(content)) list(text(content)),
      slots
    )
  )
  el_widget(
    id = ns_id,
    markup = markup,
    props = .el_props(props),
    data = list(
      visible = .vue_flag(visible),
      title = if (title_text) title %||% "" else ""
    ),
    methods = c(
      forwarded$methods,
      list(
        elShown = JS(
          "function() { if (window.jQuery) jQuery(document.body).trigger('shown'); }"
        )
      )
    ),
    mounted = .vue_mounted_report(stats::setNames("visible", ns_id))
  )
}

#' The update of a dialog or a drawer
#'
#' @param session,id As for the updaters.
#' @param fn The R function's name, for its props.
#' @param visible,title The fields of its own.
#' @param props Element's props, by their R names; `NULL` left as they are,
#'   `NA` back to Element's default.
#' @return `NULL`, invisibly.
#' @noRd
.el_overlay_update <- function(session, id, fn, visible, title, props) {
  msg <- list(id = session$ns(id))
  if (!is.null(visible)) {
    msg$visible <- isTRUE(visible)
  }
  if (!is.null(title)) {
    msg$title <- title
  }
  # a dialog's width is its prop, not the mount point's style
  if (!is.null(props$width)) {
    msg$width <- props$width
  }
  props$width <- NULL
  msg <- c(msg, .el_update_props(fn, Filter(Negate(is.null), props)))
  .vue_send_update(session, msg)
  invisible(NULL)
}
