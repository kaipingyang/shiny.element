#' Element Plus Virtualized Table
#'
#' A table drawing only the rows and columns in view, for very large data.
#'
#' @param id Component ID. Auto-generated if `NULL`.
#' @param cache Number of rows rendered in advance to boost the performance.
#'   Element Plus's `cache`.
#' @param estimated_row_height The estimated row height for rendering dynamic
#'   height rows. Element Plus's `estimated-row-height`.
#' @param header_class Customized class name passed to header wrapper. Element
#'   Plus's `header-class`. Give it as [JS()].
#' @param header_props Customized props name passed to header component.
#'   Element Plus's `header-props`. Give it as [JS()].
#' @param header_cell_props Customized props name passed to header cell
#'   component. Element Plus's `header-cell-props`. Give it as [JS()].
#' @param header_height The height of the header is set by `height`. If given
#'   an array, it renders header rows equal to its length. Element Plus's
#'   `header-height`.
#' @param footer_height The height of the footer element, when provided, will
#'   be part to the calculation of the table's height. Element Plus's
#'   `footer-height`.
#' @param row_class Customized class name passed to row wrapper. Element
#'   Plus's `row-class`. Give it as [JS()].
#' @param row_key The key of each row, if not provided, will be the index of
#'   the row. Element Plus's `row-key`.
#' @param row_props Customized props name passed to row component. Element
#'   Plus's `row-props`. Give it as [JS()].
#' @param row_height The height of each row, used for calculating the total
#'   height of the table. Element Plus's `row-height`.
#' @param row_event_handlers A collection of handlers attached to each row.
#'   Element Plus's `row-event-handlers`.
#' @param cell_props Extra props passed to each cell (except header cells).
#'   Element Plus's `cell-props`. Give it as [JS()].
#' @param columns The columns, each an [el_table_v2_column()] -- or a
#'   `list(key =, dataKey =, title =, width =)` with Element Plus's other
#'   column fields. `NULL` makes one per
#'   variable of a data.frame `data`, 150 pixels wide.
#' @param data The rows: a data.frame, or a list of rows. Element Plus's
#'   `data`. A vector of one
#'   element travels as a single value, as in Shiny; wrap it in `I()` to
#'   keep it an array: `tags = I("red")`.
#' @param data_getter A method to customize data fetch from the data source.
#'   Element Plus's `data-getter`. Give it as [JS()].
#' @param fixed_data Data for rendering rows above the main content and below
#'   the header. Element Plus's `fixed-data`.
#' @param expand_column_key The column key indicates which row is expandable.
#'   Element Plus's `expand-column-key`.
#' @param expanded_row_keys An array of keys for expanded rows, can be used
#'   with `v-model`. Element Plus's `expanded-row-keys`.
#' @param default_expanded_row_keys An array of keys for default expanded
#'   rows, **NON REACTIVE**. Element Plus's `default-expanded-row-keys`.
#' @param fixed Flag indicates the table column's width to be fixed or
#'   flexible. Element Plus's `fixed`.
#' @param table_v2_width Width of the table, in pixels: Element Plus's
#'   `width`, which it needs as a number. Default `700`.
#' @param height Height of the table, in pixels. Default `400`.
#' @param auto_resize `TRUE` to size the table to its container, as Element
#'   Plus's `el-auto-resizer` does: `table_v2_width` and `height` are then
#'   ignored, and the container needs a height of its own.
#' @param max_height Maximum height of the table. Element Plus's `max-height`.
#' @param indent_size Horizontal indentation of tree table. Element Plus's
#'   `indent-size`.
#' @param h_scrollbar_size Indicates the horizontal scrollbar's size for the
#'   table, used to prevent the horizontal and vertical scrollbar to collapse.
#'   Element Plus's `h-scrollbar-size`.
#' @param v_scrollbar_size Indicates the vertical scrollbar's size for the
#'   table, used to prevent the horizontal and vertical scrollbar to collapse.
#'   Element Plus's `v-scrollbar-size`.
#' @param scrollbar_always_on If true, the scrollbar will always be shown
#'   instead of when mouse is placed above the table. Element Plus's
#'   `scrollbar-always-on`.
#' @param sort_by Sort indicator. Element Plus's `sort-by`.
#' @param sort_state Multiple sort indicator. Element Plus's `sort-state`.
#' @param selection `TRUE` for a checkbox column first, as Element's own
#'   table-v2 example draws one: rows ticked by their `row_key` (Element's
#'   default `id`), the header's checkbox ticking every row. With tree data
#'   (`children`), a parent ticks and unticks its rows and shows them all or
#'   some ticked. The ticked keys are reported as
#'   `input$<id>_selection_change` -- a parent whose rows are all ticked
#'   among them, as Element's tree reports checked keys -- and stay ticked
#'   when `data` is replaced; `update_el_table_v2(selected =)` sets them.
#' @param width Component width, as a CSS unit.
#' @param slots Named list of Element slot contents: `cell`, `header`,
#'   `header-cell`, `row`, `footer`, `empty`, `overlay`. A scoped slot is
#'   written with [template()].
#' @param methods Named list of [JS()] functions that the slot templates can
#'   call by name. Element Plus's own examples build cells, header rows and
#'   rows in JavaScript; such a function, given the slot's scope, can do the
#'   same and return the cells to draw (`Vue.h()`, `Vue.cloneVNode()`). Each
#'   is drawn with `<component :is="cell" />`.
#'
#' @template events
#' @template on
#' @section Shiny inputs:
#' `r .el_events_md("el_table_v2")`
#'
#' @section Element methods:
#' Callable with [call_el()]: `scrollTo()`, `scrollToLeft()`, `scrollToTop()`, `scrollToRow()`.
#'
#' @return A Shiny UI element.
#' @examples
#' el_table_v2(
#'   "big",
#'   data = data.frame(x = 1:10000, y = rnorm(10000)),
#'   width = 600,
#'   height = 400
#' )
#'
#' # cells edited in place, rows ticked by their key
#' el_table_v2(
#'   "tfl",
#'   data = data.frame(key = c("a", "b"), title = c("One", "Two")),
#'   row_key = "key",
#'   selection = TRUE,
#'   columns = list(el_table_v2_column("title", "Title", editable = TRUE))
#' )
#' @section Binding:
#' `r .el_args_md("el_table_v2")`
#'
#' @export
el_table_v2 <- function(
  id = NULL,
  cache = NULL,
  estimated_row_height = NULL,
  header_class = NULL,
  header_props = NULL,
  header_cell_props = NULL,
  header_height = NULL,
  footer_height = NULL,
  row_class = NULL,
  row_key = NULL,
  row_props = NULL,
  row_height = NULL,
  row_event_handlers = NULL,
  cell_props = NULL,
  columns = NULL,
  data = NULL,
  data_getter = NULL,
  fixed_data = NULL,
  expand_column_key = NULL,
  expanded_row_keys = NULL,
  default_expanded_row_keys = NULL,
  fixed = NULL,
  table_v2_width = NULL,
  height = NULL,
  max_height = NULL,
  indent_size = NULL,
  h_scrollbar_size = NULL,
  v_scrollbar_size = NULL,
  scrollbar_always_on = NULL,
  sort_by = NULL,
  sort_state = NULL,
  selection = FALSE,
  width = NULL,
  slots = NULL,
  methods = NULL,
  auto_resize = FALSE,
  events = NULL,
  on = NULL
) {
  .el_check_bindings("el_table_v2", environment())
  .el_check_choices("el_table_v2", environment())
  if (
    !is.null(methods) &&
      (!is.list(methods) ||
        is.null(names(methods)) ||
        any(!nzchar(names(methods))))
  ) {
    stop("`methods` must be a named list of JS() functions.", call. = FALSE)
  }
  if (is.null(id)) {
    id <- .vue_auto_id("el_table_v2")
  }
  ns_id <- .vue_ui_id(id, NULL)
  # A data.frame is rows; columns not given are one per variable
  if (is.data.frame(data)) {
    if (is.null(columns)) {
      columns <- lapply(names(data), function(n) {
        list(
          key = gsub(".", "_", n, fixed = TRUE),
          dataKey = gsub(".", "_", n, fixed = TRUE),
          title = n,
          width = 150
        )
      })
    }
    data <- .vue_rows(data)
  }
  if (is.null(table_v2_width)) {
    table_v2_width <- 700
  }
  if (is.null(height) && is.null(max_height) && !isTRUE(auto_resize)) {
    height <- 400
  }
  events <- .el_event_bindings(
    ns_id,
    "el_table_v2",
    events,
    on = on,
    # both fire on every frame of a scroll
    throttle = c("scroll", "rows-rendered")
  )
  attrs <- c(list(), events$attrs)
  props <- .el_props(
    list(
      cache = cache,
      estimated_row_height = estimated_row_height,
      header_class = header_class,
      header_props = header_props,
      header_cell_props = header_cell_props,
      header_height = header_height,
      footer_height = footer_height,
      row_class = row_class,
      row_key = row_key,
      row_props = row_props,
      row_height = row_height,
      row_event_handlers = row_event_handlers,
      cell_props = cell_props,
      columns = columns,
      data = data,
      data_getter = data_getter,
      fixed_data = fixed_data,
      expand_column_key = expand_column_key,
      expanded_row_keys = expanded_row_keys,
      default_expanded_row_keys = default_expanded_row_keys,
      fixed = fixed,
      table_v2_width = table_v2_width,
      height = height,
      max_height = max_height,
      indent_size = indent_size,
      h_scrollbar_size = h_scrollbar_size,
      v_scrollbar_size = v_scrollbar_size,
      scrollbar_always_on = scrollbar_always_on,
      sort_by = sort_by,
      sort_state = sort_state
    ),
    rename = c(table_v2_width = "width")
  )
  # The selection column and editable columns (inst/js/el-table-v2.js):
  # the columns Element is given are the user's, drawn through
  # shinyElementColumns, bound after the optional props so it wins; the
  # ticked keys and the cell being edited are the component's own.
  attrs <- c(attrs, list(":columns" = "shinyElementColumns"))
  own <- list(
    selection = .vue_flag(selection),
    selectedKeys = list(),
    editing = NULL
  )
  computed <- list(
    shinyElementColumns = JS(sprintf(
      "function() { return window.shinyElement.tableV2Columns(this, this.columns, '%s'); }",
      ns_id
    ))
  )
  receive <- list(
    # the field update_el_table_v2()'s rows are found by
    shinyVueRowKey = JS("function() { return this.rowKey || 'id'; }"),
    shinyVueReceive = JS(sprintf(
      paste0(
        "function(data) { if ('selected' in data) { ",
        "window.shinyElement.tableV2Select(this, data.selected, '%s'); ",
        "delete data.selected; } return data; }"
      ),
      ns_id
    ))
  )
  if (!isTRUE(auto_resize)) {
    return(el_widget(
      id = ns_id,
      markup = htmltools::tag("el-table-v2", attrs),
      data = own,
      props = props,
      methods = c(events$methods, methods, receive),
      computed = computed,
      width = width,
      slots = slots
    ))
  }
  # el-auto-resizer measures its box and hands the table its size through
  # its slot; the table's own slots go inside, on the table. Its width and
  # height are the resizer's, bound after the optional props, so they win.
  # ref="el": call_el() reaches the table, not the resizer around it
  table <- htmltools::tag(
    "el-table-v2",
    c(
      list(ref = "el"),
      attrs,
      list(":width" = "size.width", ":height" = "size.height")
    )
  )
  bound <- .el_bind_props(table, props)
  table <- bound$tag
  props <- bound$props
  filled <- if (length(slots)) {
    .el_slot_markup(
      slots,
      taken = c(names(props$data), names(events$methods), names(methods))
    )
  }
  table <- .el_append_children(table, filled$markup)
  el_widget(
    id = ns_id,
    markup = htmltools::tag(
      "el-auto-resizer",
      list(htmltools::tag("template", list("v-slot:default" = "size", table)))
    ),
    data = c(props$data, filled$data, own),
    props = props,
    methods = c(events$methods, methods, filled$methods, receive),
    computed = computed,
    watch = filled$watch,
    dependency = filled$dependencies,
    width = width
  )
}


#' @rdname el_table_v2
#' @section Updating from the server:
#' Server-side update for [el_table_v2()]: every argument that can change
#' once the table is drawn, under the same name. One left `NULL` stays as it
#' is; `NA` returns a prop to Element's default. Rows are given as for
#' [el_table_v2()], a data.frame or a list of rows; a data.frame without
#' `columns` keeps the table's columns. `methods`, `slots`, `width`,
#' `auto_resize` and `default_expanded_row_keys`, which Element reads only
#' when the table is created, are not here.
#'
#' Rows change in place by their `row_key`, as the table keeps no copy of
#' the data on the server: `insert` adds rows (at the end, or before the row
#' whose key is `at`), `replace` changes the rows whose keys are `at` --
#' only the columns it gives, the others kept, so `replace =
#' list(title = old)` puts back one refused edit -- and `delete` takes the
#' keys of the rows to remove. A row is looked for among the children of
#' tree data too. One of `data`, `insert`, `replace` and `delete` at a time.
#'
#' `update_el_table_v2()` is called for its side effect and returns `NULL` invisibly.
#' @param selected The keys of the rows to tick, with `selection = TRUE`;
#'   `character(0)` unticks them all.
#' @param insert,replace Rows, as for `data`: a data.frame, a list of rows,
#'   or one row as a named list.
#' @param delete The keys of the rows to delete.
#' @param at For `replace`, the keys of the rows it changes, one for each
#'   row; for `insert`, the key of the row the new rows go before.
#' @param session Shiny session; the current one by default, as for
#'   [shiny::updateTextInput()].
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$filter_on, {
#'     update_el_table_v2(id = "big", data = subset(big, keep))
#'   })
#'   # any other argument of el_table_v2()
#'   update_el_table_v2(id = "big", sort_state = list(id = "desc"))
#' }
#' @export
update_el_table_v2 <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  data = NULL,
  columns = NULL,
  sort_by = NULL,
  expanded_row_keys = NULL,
  cache = NULL,
  estimated_row_height = NULL,
  header_class = NULL,
  header_props = NULL,
  header_cell_props = NULL,
  header_height = NULL,
  footer_height = NULL,
  row_class = NULL,
  row_key = NULL,
  row_props = NULL,
  row_height = NULL,
  row_event_handlers = NULL,
  cell_props = NULL,
  data_getter = NULL,
  fixed_data = NULL,
  expand_column_key = NULL,
  fixed = NULL,
  table_v2_width = NULL,
  height = NULL,
  max_height = NULL,
  indent_size = NULL,
  h_scrollbar_size = NULL,
  v_scrollbar_size = NULL,
  scrollbar_always_on = NULL,
  sort_state = NULL,
  selection = NULL,
  selected = NULL,
  insert = NULL,
  replace = NULL,
  delete = NULL,
  at = NULL
) {
  .vue_check_session(session)
  edit <- .el_table_v2_edit(data, insert, replace, delete, at)
  props <- mget(
    c(
      "cache",
      "estimated_row_height",
      "header_class",
      "header_props",
      "header_cell_props",
      "header_height",
      "footer_height",
      "row_class",
      "row_key",
      "row_props",
      "row_height",
      "row_event_handlers",
      "cell_props",
      "data_getter",
      "fixed_data",
      "expand_column_key",
      "fixed",
      "table_v2_width",
      "height",
      "max_height",
      "indent_size",
      "h_scrollbar_size",
      "v_scrollbar_size",
      "scrollbar_always_on",
      "sort_state"
    ),
    environment()
  )
  msg <- c(
    list(id = session$ns(id)),
    .el_update_props(
      "el_table_v2",
      Filter(Negate(is.null), props),
      rename = c(table_v2_width = "width")
    )
  )
  if (is.data.frame(data)) {
    data <- .vue_rows(data)
  }
  if (!is.null(data)) {
    msg$data <- data
  }
  if (!is.null(columns)) {
    msg$columns <- columns
  }
  if (!is.null(sort_by)) {
    msg$sortBy <- sort_by
  }
  if (!is.null(expanded_row_keys)) {
    # an array in Element Plus, even of one key: jsonlite would write "a"
    msg$expandedRowKeys <- as.list(expanded_row_keys)
  }
  if (!is.null(selection)) {
    msg$selection <- .vue_flag(selection)
  }
  if (!is.null(selected)) {
    msg$selected <- as.list(selected)
  }
  if (!is.null(edit)) {
    msg[[".edit"]] <- edit
  }
  .vue_send_update(session, msg)
  invisible(NULL)
}

#' An update's rows, changed by key
#'
#' Checks `update_el_table_v2()`'s `insert`, `replace`, `delete` and `at`
#' and makes the bridge's `.edit` of them: by the table's `row_key`, in the
#' tree under `children`, a replaced row merged into the one it changes.
#' The key field is the table's own `rowKey`, known in the browser: `key =
#' TRUE` asks the component for it (`shinyVueRowKey()`), and `atKeys` says
#' `at` holds keys, not positions.
#'
#' @param data,insert,replace,delete,at As [update_el_table_v2()] takes them.
#' @return The `.edit`, or `NULL`.
#' @noRd
.el_table_v2_edit <- function(data, insert, replace, delete, at) {
  given <- c(
    insert = !is.null(insert),
    replace = !is.null(replace),
    delete = !is.null(delete)
  )
  if (!any(given)) {
    if (!is.null(at)) {
      stop("`at` goes with `insert` or `replace`.", call. = FALSE)
    }
    return(NULL)
  }
  if (sum(given) > 1L || !is.null(data)) {
    stop(
      "Give one of `data`, `insert`, `replace` and `delete` at a time.",
      call. = FALSE
    )
  }
  op <- names(given)[given]
  rows <- switch(op, insert = insert, replace = replace, delete = NULL)
  if (!is.null(rows)) {
    if (is.data.frame(rows)) {
      rows <- .vue_rows(rows)
    } else if (is.list(rows) && !is.null(names(rows))) {
      rows <- list(rows)
    }
  }
  if (op == "replace" && length(at) != length(rows)) {
    stop(
      "`replace` has ",
      length(rows),
      " rows for ",
      length(at),
      " keys in `at`.",
      call. = FALSE
    )
  }
  if (op == "insert" && length(at) > 1L) {
    stop("`at` is one key: the row the new rows go before.", call. = FALSE)
  }
  list(
    op = op,
    field = "data",
    rows = rows,
    at = I(as.list(if (op == "delete") delete else at)),
    key = TRUE,
    atKeys = TRUE,
    merge = op == "replace",
    children = "children"
  )
}
