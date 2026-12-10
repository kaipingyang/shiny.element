#' Element Plus Page Header
#'
#' A page title with a back link.
#'
#' @param id Header ID. Auto-generated if `NULL`.
#' @param title Text of the back link. Default `"Back"`.
#' @param content The page's own title, shown after the separator.
#' @param width Component width, as a CSS unit.
#' @param icon Icon component of page header. Element Plus's `icon` (string /
#'   Component). An icon's name, such as `"Search"`.
#' @param session In `el_page_header()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_page_header()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @template events
#' @template on
#' @section Shiny inputs:
#' `r .el_events_md("el_page_header")`
#'
#' @return A Shiny UI element.
#' @examples
#' el_page_header("hdr", content = "Sales for March")
#' el_page_header("hdr", title = "All reports", content = "Sales for March")
#'
#' if (interactive()) {
#'   library(shiny)
#'   ui <- el_page(
#'     el_page_header("hdr", content = "Detail"),
#'     verbatimTextOutput("where")
#'   )
#'   server <- function(input, output, session) {
#'     output$where <- renderPrint(input$hdr_back)
#'   }
#'   shinyApp(ui, server)
#' }
#' @section Binding:
#' `r .el_args_md("el_page_header")`
#'
#' @export
el_page_header <- function(
  id = NULL,
  title = NULL,
  content = NULL,
  icon = NULL,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL,
  session = NULL
) {
  .el_check_bindings("el_page_header", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_page_header")
  }
  ns_id <- .vue_ui_id(id, session)

  events <- .el_event_bindings(
    ns_id,
    "el_page_header",
    events,
    on = on
  )
  attrs <- events$attrs

  el_widget(
    props = .el_props(list(
      title = title,
      content = content,
      icon = .el_icon_name(icon)
    )),
    id = ns_id,
    markup = htmltools::tag("el-page-header", attrs),
    data = list(),
    methods = events$methods,
    width = width,
    slots = slots
  )
}


#' @rdname el_page_header
#' @section Updating from the server:
#' Server-side update for [el_page_header()].
#'
#' Every other argument of [el_page_header()] that can change once it is
#' drawn is an argument here too, under the same name. One left `NULL`
#' stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_page_header()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$row_click, {
#'     update_el_page_header(session, "hdr", content = selected_name())
#'   })
#' }
#' @export
update_el_page_header <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  title = NULL,
  content = NULL,
  icon = NULL
) {
  .vue_check_session(session)
  ns_id <- session$ns(id)
  msg <- list(id = ns_id)
  msg <- c(
    msg,
    .el_update_props(
      "el_page_header",
      Filter(
        Negate(is.null),
        list(
          title = title,
          content = content,
          icon = icon
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
