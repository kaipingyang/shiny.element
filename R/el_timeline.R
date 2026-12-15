#' Element Plus Timeline
#'
#' A vertical sequence of events.
#'
#' Entries are rendered with `v-for` from a data field, so
#' [update_el_timeline()] can replace them -- useful for a log that grows.
#' Content given as tags -- `el_card(...)` -- is drawn as markup in the
#' entry, and may hold this package's components: they are rendered there as
#' the timeline's children, with their own inputs and updates. A string is
#' text unless `html = TRUE`. Entries [update_el_timeline()] sends later
#' draw tags as HTML, with no components in them.
#'
#' @param id Timeline ID (auto-generated if NULL).
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the entries, each an [el_timeline_item()] -- or a list
#'   with the same fields: `content` and
#'   optionally `timestamp`, `type` (`"primary"`, `"success"`, `"warning"`,
#'   `"danger"` or `"info"`), `color`, `size` (`"normal"` or `"large"`),
#'   `hide_timestamp`,
#'   `icon` (an icon's name), `placement` (`"bottom"` or `"top"`, where the
#'   timestamp goes), `center` (centre the dot against the content) and
#'   `hollow` (draw the dot hollow).
#'   Or [v_bind()] of records with the entries' fields (`hideTimestamp` for
#'   `hide_timestamp`), followed in the browser.
#'   One unnamed list of them works too, as a list built in code.
#' @param items Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param reverse Show the entries newest first.
#' @param html Render each entry's `content` as HTML rather than text --
#'   a string of markup, or tags. Only use it with content you control: it
#'   goes through `v-html`, which does not escape anything.
#' @param mode Relative position of timeline and content. Element Plus's
#'   `mode` ('start' | 'alternate' | 'alternate-reverse' | 'end').
#' @param session In `el_timeline()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_timeline()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param width Component width, as a CSS unit -- `"200px"`, `"50%"`, or a
#'   number taken as pixels. Element's own markup carries it, so it behaves
#'   like the `width` argument of a Shiny input.
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @template on
#' @return A Shiny UI element.
#' @section Binding:
#' `r .el_args_md("el_timeline")`
#'
#' @export
#' @examples
#' el_timeline(
#'   id = "log",
#'   list(content = "Order placed", timestamp = "2026-03-01", type = "primary"),
#'   list(
#'     content = "Order shipped",
#'     timestamp = "2026-03-02",
#'     type = "success",
#'     icon = "el-icon-check",
#'     size = "large"
#'   ),
#'   list(content = "Delivered", timestamp = "2026-03-04", color = "#0bbd87")
#' )
#'
#' # Newest first, timestamps above each entry
#' el_timeline(
#'   id = "log",
#'   reverse = TRUE,
#'   list(content = "Second", timestamp = "10:30", placement = "top"),
#'   list(content = "First", timestamp = "09:15", placement = "top")
#' )
el_timeline <- function(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  reverse = FALSE,
  html = FALSE,
  mode = NULL,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL
) {
  kids <- .el_children(list(...), items, "el_timeline", "items", list(id = id))
  id <- kids$id
  items <- kids$children
  rm(kids)
  .el_check_bindings("el_timeline", environment())
  .el_check_choices("el_timeline", environment())
  # entries from R, or a v_bind() of records with the fields the template
  # reads: content, timestamp, type, color, size, icon, placement, center,
  # hollow, hideTimestamp
  items <- .el_data_arg("el_timeline", "items", items, .el_timeline_items)
  if (is.null(id)) {
    id <- .vue_auto_id("el_timeline")
  }
  ns_id <- .vue_ui_id(id, session)

  # One v-for over a data field, so update_el_timeline() can replace the lot.
  # An entry whose content is tags is markup the app built: drawn in the
  # template under a key the entry carries, so a component in it is the
  # timeline's Vue child (.vue_islands()), as in upstream's
  # <el-timeline-item><el-card>; a string stays text unless `html`, and
  # tags the server sends later are drawn as HTML
  markup <- list()
  if (!inherits(items, "vue_binding")) {
    for (i in seq_along(items)) {
      if (isTRUE(items[[i]]$contentHtml) && !is.character(items[[i]]$content)) {
        k <- paste0("c", i)
        markup[[k]] <- .el_resolve(items[[i]]$content)
        items[[i]]$content <- NULL
        items[[i]]$contentHtml <- NULL
        items[[i]]$markup <- k
      }
    }
  }
  body <- htmltools::tagList(
    lapply(seq_along(markup), function(i) {
      cond <- stats::setNames(
        list(sprintf("item.markup === '%s'", names(markup)[i])),
        if (i == 1L) "v-if" else "v-else-if"
      )
      htmltools::tag("template", c(cond, list(markup[[i]])))
    }),
    htmltools::HTML(paste0(
      if (length(markup)) '<template v-else>',
      if (html) {
        '<span v-html="item.content"></span>'
      } else {
        paste0(
          '<span v-if="item.contentHtml" v-html="item.content"></span>',
          '<template v-else>{{ item.content }}</template>'
        )
      },
      if (length(markup)) '</template>'
    ))
  )

  item_tag <- htmltools::tag(
    "el-timeline-item",
    list(
      "v-for" = "(item, index) in items",
      ":key" = "index",
      ":timestamp" = "item.timestamp",
      ":type" = "item.type",
      ":color" = "item.color",
      ":size" = "item.size",
      ":icon" = "item.icon",
      ":placement" = "item.placement",
      ":center" = "item.center",
      ":hollow" = "item.hollow",
      ":hide-timestamp" = "(item.hideTimestamp ?? item.hide_timestamp) ?? !item.timestamp",
      body
    )
  )

  vue_data <- list(
    items = items,
    reverse = reverse
  )

  el_widget(
    props = .el_props(list(
      mode = mode
    )),
    id = ns_id,
    markup = htmltools::tag(
      "el-timeline",
      list(":reverse" = "reverse", item_tag)
    ),
    data = vue_data,
    width = width,
    slots = slots,
    on = on
  )
}

#' Keep only the fields an entry actually sets
#'
#' A `v-for` binding reading a missing property gets `undefined`, which is what
#' makes Element fall back to a prop's default. Filling the gaps with NA would
#' send JSON null instead, and null is a value: an entry without `placement`
#' then matched neither `placement === 'top'` nor `'bottom'`, so its timestamp
#' rendered nowhere at all.
#'
#' @param items A list of entries.
#' @return The entries with unknown and empty fields dropped.
#' @noRd
.el_timeline_items <- function(items) {
  fields <- c(
    "content",
    "timestamp",
    "hide_timestamp",
    "type",
    "color",
    "size",
    "icon",
    "placement",
    "center",
    "hollow"
  )
  lapply(items, function(item) {
    kept <- item[intersect(fields, names(item))]
    kept <- kept[!vapply(kept, is.null, logical(1))]
    if (inherits(kept$content, c("shiny.tag", "shiny.tag.list", "html"))) {
      kept$contentHtml <- TRUE
    }
    kept
  })
}

#' @rdname el_timeline
#' @section Updating from the server:
#' `update_el_timeline()` changes the component from the server.
#'
#' Every other argument of [el_timeline()] that can change once it is
#' drawn is an argument here too, under the same name. One left `NULL`
#' stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_timeline()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # Append an entry to a growing log
#'   observeEvent(input$refresh, {
#'     log_entries(c(
#'       log_entries(),
#'       list(list(content = "Refreshed", timestamp = format(Sys.time(), "%H:%M")))
#'     ))
#'     update_el_timeline(session, "log", items = log_entries())
#'   })
#' }
#' @export
update_el_timeline <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  items = NULL,
  reverse = NULL,
  mode = NULL
) {
  .vue_check_session(session)
  msg <- list(id = session$ns(id))
  if (!is.null(items)) {
    msg$items <- .el_timeline_items(items)
  }
  msg <- c(
    msg,
    .el_update_props(
      "el_timeline",
      Filter(
        Negate(is.null),
        list(
          reverse = reverse,
          mode = mode
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
