#' Element Plus Breadcrumb
#'
#' A trail of links showing where a page sits.
#'
#' @param id Breadcrumb ID. Auto-generated if `NULL`.
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the trail, a list of [el_breadcrumb_item()]s -- or of
#'   `list(label =, to =)`. `to` is optional and makes that step a link to a
#'   route of the page's [vue_router()], which the page needs; the last step
#'   is usually plain text.
#'   One unnamed list of them works too, as a list built in code.
#' @param items Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param separator Separator character. Default `"/"`.
#' @param width Component width, as a CSS unit.
#' @param separator_icon Icon component of icon separator. Element Plus's
#'   `separator-icon` (string / Component). An icon's name, such as
#'   `"Search"`.
#' @param session In `el_breadcrumb()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_breadcrumb()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @template on
#' @section Shiny inputs:
#' `r .el_events_md("el_breadcrumb")`
#'
#' Steps without a `to` are reported too, so a breadcrumb can drive
#' navigation inside a Shiny app without any routing.
#'
#' @return A Shiny UI element.
#' @examples
#' el_breadcrumb(
#'   "trail",
#'   list(label = "Home"),
#'   list(label = "Reports"),
#'   list(label = "March")
#' )
#'
#' # An arrow instead of a slash
#' el_breadcrumb(
#'   "trail",
#'   list(label = "Home"),
#'   list(label = "Detail"),
#'   separator_icon = "ArrowRight"
#' )
#' @section Binding:
#' `r .el_args_md("el_breadcrumb")`
#'
#' @export
el_breadcrumb <- function(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  separator = NULL,
  separator_icon = NULL,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL
) {
  kids <- .el_children(
    list(...),
    items,
    "el_breadcrumb",
    "items",
    list(id = id)
  )
  id <- kids$id
  items <- kids$children
  rm(kids)
  .el_check_bindings("el_breadcrumb", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_breadcrumb")
  }
  ns_id <- .vue_ui_id(id, session)

  item_tag <- htmltools::tag(
    "el-breadcrumb-item",
    list(
      "v-for" = "(item, index) in items",
      ":key" = "index",
      ":to" = "item.to",
      ":replace" = "item.replace",
      "@click" = "handleClick(item)",
      htmltools::HTML("{{item.label}}")
    )
  )

  attrs <- list()

  el_widget(
    props = .el_props(list(
      separator = separator,
      separator_icon = .el_icon_name(separator_icon)
    )),
    id = ns_id,
    markup = htmltools::tag("el-breadcrumb", c(attrs, list(item_tag))),
    data = list(
      items = unname(items)
    ),
    methods = list(
      handleClick = JS(sprintf(
        "function(item) { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s', item.label, {priority: 'event'}); }",
        ns_id
      ))
    ),
    width = width,
    slots = slots,
    on = on
  )
}


#' @rdname el_breadcrumb
#' @section Updating from the server:
#' Server-side update for [el_breadcrumb()].
#'
#' Every other argument of [el_breadcrumb()] that can change once it is
#' drawn is an argument here too, under the same name. One left `NULL`
#' stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_breadcrumb()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$open_detail, {
#'     update_el_breadcrumb(
#'       session,
#'       "trail",
#'       items = list(
#'         list(label = "Home"),
#'         list(label = "Detail")
#'       )
#'     )
#'   })
#' }
#' @export
update_el_breadcrumb <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  items = NULL,
  separator = NULL,
  separator_icon = NULL
) {
  .vue_check_session(session)
  ns_id <- session$ns(id)
  msg <- list(id = ns_id)
  if (!is.null(items)) {
    msg$items <- unname(items)
  }
  msg <- c(
    msg,
    .el_update_props(
      "el_breadcrumb",
      Filter(
        Negate(is.null),
        list(
          separator = separator,
          separator_icon = separator_icon
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
