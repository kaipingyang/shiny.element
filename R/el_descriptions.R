#' Element Plus Descriptions
#'
#' A read-only grid of labelled values -- the detail view of a record.
#'
#' @param id Component ID. Auto-generated if `NULL`.
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the fields, each an [el_descriptions_item()] -- or a
#'   `list(label =, content =)` -- or a named
#'   list or vector whose names are the labels. `content` may be any Shiny UI,
#'   a shiny.element component included, rendered there as a component of
#'   its own.
#'   An item may also carry Element Plus's item props: `span`, `rowspan`,
#'   `width`, `min_width`, `label_width`, `align`, `label_align`,
#'   `class_name` and `label_class_name`. A `label` that is markup rather
#'   than text fills the item's label slot.
#'   One unnamed list of them works too, as a list built in code.
#' @param items Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param title Heading above the grid.
#' @param extra Text at the heading's right end. For something interactive,
#'   use `slots = list(extra = ...)`.
#' @param column Items per row. Default `3`.
#' @param direction `"horizontal"` (default) puts each label beside its value;
#'   `"vertical"` puts it above.
#' @param border Whether to draw cell borders.
#' @param size Size: `"large"`, `"default"` or `"small"`; `NULL` follows the form or the page.
#' @param width Component width, as a CSS unit.
#' @param slots Named list of Element slot contents: `title`, `extra`.
#' @param label_width Label width of every column. Element Plus's
#'   `label-width` (string / number).
#' @param session In `el_descriptions()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_descriptions()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @template on
#' @return A Shiny UI element.
#' @examples
#' el_descriptions(
#'   "user",
#'   title = "Account",
#'   border = TRUE,
#'   list(label = "Name", content = "Ada Lovelace"),
#'   list(label = "Plan", content = el_tag("plan", "Pro", type = "success")),
#'   list(label = "Address", content = "12 St James's Square, London", span = 2)
#' )
#'
#' # The quick form: names are labels
#' el_descriptions("car", as.list(mtcars[1, 1:6]))
#' @section Binding:
#' `r .el_args_md("el_descriptions")`
#'
#' @export
el_descriptions <- function(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  title = NULL,
  extra = NULL,
  column = NULL,
  direction = NULL,
  border = NULL,
  size = NULL,
  label_width = NULL,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL
) {
  kids <- .el_children(
    list(...),
    items,
    "el_descriptions",
    "items",
    list(id = id)
  )
  id <- kids$id
  items <- kids$children
  rm(kids)
  .el_check_bindings("el_descriptions", environment())
  .el_check_choices("el_descriptions", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_descriptions")
  }
  ns_id <- .vue_ui_id(id, session)

  # children written one by one: an item, or a map of labels and contents
  # (`c(Name = "Ada")`), each made items before they are read as one list
  if (is.list(items) && is.null(names(items))) {
    items <- unlist(
      lapply(items, function(x) {
        if (
          is.list(x) &&
            !inherits(x, c("shiny.tag", "shiny.tag.list")) &&
            !is.null(x$label)
        ) {
          list(x)
        } else {
          .el_descriptions_items(x)
        }
      }),
      recursive = FALSE
    )
  }
  items <- .el_descriptions_items(items)

  # Items are markup rather than v-for, because each one's content is
  # arbitrary UI -- which may itself be a component, rendered there as a
  # child of this one (.vue_islands()).
  item_tags <- Map(
    function(it, content) {
      # A label may be markup too -- an icon beside the text, say -- which goes
      # in the item's label slot rather than its label attribute.
      label_ui <- !is.character(it$label)
      attrs <- if (label_ui) list() else list(label = it$label)
      if (label_ui) {
        attrs <- c(attrs, list(.vue_slot("label", it$label)))
      }
      for (key in c(
        "span",
        "rowspan",
        "width",
        "minWidth",
        "labelWidth",
        "align",
        "labelAlign",
        "className",
        "labelClassName"
      )) {
        if (!is.null(it[[key]])) {
          attrs[[paste0(":", .el_kebab_case(key))]] <-
            jsonlite::toJSON(it[[key]], auto_unbox = TRUE)
        }
      }
      htmltools::tag("el-descriptions-item", c(attrs, list(content)))
    },
    items,
    lapply(items, function(it) .el_resolve(it$content))
  )

  attrs <- list()

  el_widget(
    data = list(),
    props = .el_props(
      list(
        title = title,
        extra = extra,
        column = column,
        direction = direction,
        border = border,
        size = size,
        label_width = label_width
      ),
      was = "d"
    ),
    id = ns_id,
    markup = htmltools::tag("el-descriptions", c(attrs, unname(item_tags))),
    width = width,
    slots = slots,
    on = on
  )
}


#' Normalise descriptions items
#'
#' A named list or vector is the quick form: names are the labels. Keys
#' written in snake_case are turned to camelCase, as for table columns.
#'
#' @param items The items as given.
#' @return A list of items, each with `label` and `content`.
#' @noRd
.el_descriptions_items <- function(items) {
  if (!length(items)) {
    return(list())
  }
  if (
    is.null(names(items)) &&
      (is.atomic(items) || inherits(items, c("shiny.tag", "shiny.tag.list")))
  ) {
    stop(
      "`items` must be named, as in c(Name = \"Ada\"), or a list of ",
      "list(label = ..., content = ...).",
      call. = FALSE
    )
  }
  is_item <- function(x) {
    is.list(x) &&
      !inherits(x, c("shiny.tag", "shiny.tag.list")) &&
      !is.null(x$label)
  }
  if (!is.null(names(items)) && !all(vapply(items, is_item, logical(1)))) {
    items <- Map(
      function(label, content) {
        list(
          label = label,
          content = if (is.atomic(content)) format(content) else content
        )
      },
      names(items),
      items
    )
  }
  lapply(unname(items), function(it) {
    for (key in grep("_", names(it), value = TRUE)) {
      it[[.vue_camel(key)]] <- it[[key]]
      it[[key]] <- NULL
    }
    it
  })
}


#' Turn a camelCase name into kebab-case
#'
#' @param x A name.
#' @return The same name in kebab-case.
#' @noRd
.el_kebab_case <- function(x) {
  tolower(gsub("([a-z0-9])([A-Z])", "\\1-\\2", x))
}


#' @rdname el_descriptions
#' @section Updating from the server:
#' Server-side update for [el_descriptions()]. The items themselves are
#' markup, so replace them by re-rendering; this changes the settings around
#' them.
#'
#' `update_el_descriptions()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$narrow, {
#'     update_el_descriptions(session, "user", column = 1)
#'   })
#' }
#' @export
update_el_descriptions <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  title = NULL,
  extra = NULL,
  column = NULL,
  direction = NULL,
  border = NULL,
  size = NULL,
  label_width = NULL
) {
  .vue_check_session(session)
  .el_check_choices("el_descriptions", environment())
  msg <- list(id = session$ns(id))
  msg <- c(
    msg,
    .el_update_props(
      "el_descriptions",
      Filter(
        Negate(is.null),
        list(
          title = title,
          extra = extra,
          column = column,
          direction = direction,
          border = border,
          size = size,
          label_width = label_width
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
