#' Element Plus Anchor
#'
#' Links to sections of the page, the one in view marked as the page
#' scrolls.
#'
#' @param id Anchor ID. Auto-generated if `NULL`.
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the links, each an [el_anchor_link()] -- or a
#'   `list(title =, href = "#section")`, each
#'   with optional `children`, a list of links one level down.
#'   One unnamed list of them works too, as a list built in code.
#' @param links Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param container A CSS selector for the element that scrolls, when it is
#'   not the page.
#' @param offset Offset of the scroll position, in pixels.
#' @param bound Distance from the top at which a section counts as reached,
#'   in pixels. Default `15`.
#' @param duration Duration of the scroll, in milliseconds. Default `300`.
#' @param marker Whether to show the marker beside the current link.
#' @param type `"default"` or `"underline"`.
#' @param direction `"vertical"` (the default) or `"horizontal"`.
#' @param select_scroll_top Whether a link counts as current once its
#'   section is scrolled to the top.
#' @param width Component width, as a CSS unit.
#' @param slots Named list of Element slot contents.
#'
#' @template events
#' @template on
#' @section Shiny inputs:
#' `r .el_events_md("el_anchor")`
#'
#' @section Element methods:
#' Callable with [call_el()]: `scrollTo(href)`.
#'
#' @return A Shiny UI element.
#' @examples
#' el_anchor(
#'   "toc",
#'   list(title = "Basic usage", href = "#basic"),
#'   list(
#'     title = "API",
#'     href = "#api",
#'     children = list(
#'       list(title = "Attributes", href = "#attributes")
#'     )
#'   )
#' )
#' @section Binding:
#' `r .el_args_md("el_anchor")`
#'
#' @export
el_anchor <- function(
  id = NULL,
  ...,
  links = lifecycle::deprecated(),
  container = NULL,
  offset = NULL,
  bound = NULL,
  duration = NULL,
  marker = NULL,
  type = NULL,
  direction = NULL,
  select_scroll_top = NULL,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL
) {
  kids <- .el_children(list(...), links, "el_anchor", "links", list(id = id))
  id <- kids$id
  links <- kids$children
  rm(kids)
  .el_check_bindings("el_anchor", environment())
  .el_check_choices("el_anchor", environment())
  .el_check_items(links, "links", c("title", "href"))
  if (is.null(id)) {
    id <- .vue_auto_id("el_anchor")
  }
  ns_id <- .vue_ui_id(id, NULL)
  link_tags <- function(links) {
    lapply(links, function(l) {
      htmltools::tag(
        "el-anchor-link",
        c(
          list(title = l$title, href = l$href),
          if (length(l$children)) {
            list(.vue_slot("sub-link", link_tags(l$children)))
          }
        )
      )
    })
  }
  events <- .el_event_bindings(
    ns_id,
    "el_anchor",
    events,
    on = on,
    shapes = list(
      click = "function(e, href) { return href; }"
    )
  )
  el_widget(
    id = ns_id,
    markup = htmltools::tag(
      "el-anchor",
      c(
        list("@change" = "handleChange"),
        events$attrs,
        link_tags(links)
      )
    ),
    props = .el_props(list(
      container = container,
      offset = offset,
      bound = bound,
      duration = duration,
      marker = marker,
      type = type,
      direction = direction,
      select_scroll_top = select_scroll_top
    )),
    data = list(),
    methods = c(
      events$methods,
      list(
        handleChange = JS(sprintf(
          "function(href) { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s', href); }",
          ns_id
        ))
      )
    ),
    width = width,
    slots = slots
  )
}


#' @rdname el_anchor
#' @param session Shiny session; the current one by default, as for
#'   [shiny::updateTextInput()].
#' @section Updating from the server:
#' `update_el_anchor()` changes the component from the server: every argument of
#' [el_anchor()] that can change once it is drawn, under the same name. One left
#' `NULL` stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_anchor()` is called for its side effect and returns `NULL` invisibly.
#' @export
update_el_anchor <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  offset = NULL,
  bound = NULL,
  duration = NULL,
  marker = NULL,
  type = NULL,
  direction = NULL,
  select_scroll_top = NULL,
  container = NULL
) {
  .vue_check_session(session)
  .el_send_props_update(
    session,
    id,
    "el_anchor",
    list(
      offset = offset,
      bound = bound,
      duration = duration,
      marker = marker,
      type = type,
      direction = direction,
      select_scroll_top = select_scroll_top,
      container = container
    )
  )
}
