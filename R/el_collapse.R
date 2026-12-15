#' Element Plus Collapse / Accordion
#'
#' Collapsible panels. Several can be open at once unless `accordion = TRUE`.
#'
#' Element Plus's own `el-collapse`. A panel may hold any Shiny UI and this
#' package's components, rendered there as the collapse's children; a closed
#' panel is hidden, not removed, so what it holds keeps its state.
#'
#' @param id Collapse ID. Auto-generated UUID if `NULL`.
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the panels, each an [el_collapse_item()] -- or a
#'   named list with the same fields:
#'   \describe{
#'     \item{name}{Unique panel identifier (string). Required.}
#'     \item{title}{Panel header text. Required.}
#'     \item{content}{Panel body. Any tag or tagList, including this package's
#'       own components.}
#'     \item{disabled}{Whether the header is disabled. Default `FALSE`.}
#'     \item{icon}{The expand icon, by name (default `"ArrowRight"`), or a tag.}
#'   }
#'   One unnamed list of them works too, as a list built in code.
#' @param items Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param value Character vector of initially open panel names. In accordion
#'   mode only the first is used.
#' @param accordion Single-open accordion mode. Default `FALSE`.
#' @param expand_icon_position Where each header's icon sits: `"right"` (the
#'   default) or `"left"`.
#' @param before_collapse [JS()] function `function(name)`, run before a
#'   panel opens or closes: return `false`, or a promise that resolves to
#'   `false`, to keep it as it is.
#' @param session In `el_collapse()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_collapse()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @return A Shiny UI element.
#'
#' @section Shiny inputs:
#' `r .el_events_md("el_collapse")`
#'
#' @examples
#' el_collapse(
#'   "col1",
#'   list(name = "p1", title = "Panel 1", content = shiny::tags$p("Content 1")),
#'   list(name = "p2", title = "Panel 2", content = shiny::tags$p("Content 2")),
#'   value = "p1"
#' )
#'
#' # A panel can hold other components
#' el_collapse(
#'   "col2",
#'   list(
#'     name = "f",
#'     title = "Filters",
#'     content = shiny::tagList(el_input("q"), el_switch("live"))
#'   )
#' )
#' @section Binding:
#' `r .el_args_md("el_collapse")`
#'
#' @export
el_collapse <- function(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  value = character(0),
  accordion = FALSE,
  expand_icon_position = "right",
  before_collapse = NULL,
  session = NULL
) {
  kids <- .el_children(list(...), items, "el_collapse", "items", list(id = id))
  id <- kids$id
  items <- kids$children
  rm(kids)
  .el_check_bindings("el_collapse", environment())
  .el_check_items(items, "items", c("name", "title"))
  .el_check_choices("el_collapse", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_collapse")
  }
  ns_id <- .vue_ui_id(id, session)
  value <- .vue_restore(ns_id, .vue_array(value))
  if (
    !inherits(accordion, "vue_binding") &&
      isTRUE(accordion) &&
      length(value) > 1
  ) {
    value <- value[1]
  }

  # Element's own collapse, its panels el-collapse-item: what a panel holds
  # -- Shiny UI, a component -- is rendered there (.vue_islands()), and a
  # closed one is hidden by Element's v-show, so what is in it stays
  panels <- lapply(items, function(item) {
    text <- function(x) {
      # text as it is: not read by Vue as a template ({{ }})
      if (is.character(x)) htmltools::tags$span(`v-pre` = NA, x) else x
    }
    attrs <- list(name = item$name)
    if (isTRUE(item$disabled)) {
      attrs[[":disabled"]] <- "true"
    }
    slots <- list()
    if (is.character(item$title)) {
      attrs$title <- item$title
    } else {
      slots <- c(slots, list(.vue_slot("title", item$title)))
    }
    if (inherits(item$icon, c("shiny.tag", "shiny.tag.list"))) {
      slots <- c(slots, list(.vue_slot("icon", item$icon)))
    } else if (!is.null(item$icon)) {
      attrs$icon <- .el_icon_name(item$icon)
    }
    htmltools::tag(
      "el-collapse-item",
      c(attrs, slots, list(text(item$content)))
    )
  })

  el_widget(
    id = ns_id,
    markup = htmltools::tag(
      "el-collapse",
      c(
        list(
          "v-model" = "value",
          ":accordion" = "accordion",
          ":expand-icon-position" = "expandIconPosition",
          "@change" = "handleChange"
        ),
        unname(panels)
      )
    ),
    props = .el_props(list(before_collapse = before_collapse)),
    data = list(
      value = value,
      accordion = .vue_flag(accordion),
      expandIconPosition = expand_icon_position
    ),
    methods = list(
      # Shiny looks again at what a panel opened shows: an output held back
      # while it was hidden is drawn
      handleChange = JS(
        "function() { var el = this.$el; this.$nextTick(function() { if (window.jQuery && el) jQuery(el).trigger('shown'); }); }"
      )
    ),
    mounted = .vue_mounted_report(stats::setNames("value", ns_id))
  )
}

#' @rdname el_collapse
#' @section Updating from the server:
#' Server-side update for [el_collapse()]: the open panels, `accordion`,
#' `expand_icon_position` and `before_collapse` (`NA` for none).
#'
#' `update_el_collapse()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_collapse(session, "panels", value = "filters")
#'   })
#' }
#' @export
update_el_collapse <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  value = NULL,
  accordion = NULL,
  expand_icon_position = NULL,
  before_collapse = NULL
) {
  .vue_check_session(session)
  msg <- list(id = session$ns(id))
  if (!is.null(value)) {
    msg$value <- as.list(value)
  }
  if (!is.null(accordion)) {
    msg$accordion <- isTRUE(accordion)
  }
  if (!is.null(expand_icon_position)) {
    msg$expandIconPosition <- match.arg(
      expand_icon_position,
      c("right", "left")
    )
  }
  # NA: none, every panel toggles
  if (!is.null(before_collapse)) {
    msg <- c(
      msg,
      .el_update_props("el_collapse", list(before_collapse = before_collapse))
    )
  }
  .vue_send_update(session, msg)
  invisible(NULL)
}
