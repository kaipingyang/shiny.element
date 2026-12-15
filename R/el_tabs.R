#' Element Plus Tabs
#'
#' A tabbed panel.
#'
#' Element Plus's own `el-tabs`. A tab may hold any Shiny UI and this
#' package's components; a tab not shown keeps what it holds on the page,
#' hidden, and a closed tab takes it off the page.
#'
#' @param id Tabs ID. Auto-generated UUID if `NULL`.
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the tabs, each an [el_tab_pane()] -- or a named list
#'   with the same fields:
#'   \describe{
#'     \item{name}{Unique tab identifier (string). Required.}
#'     \item{label}{Tab label. Required.}
#'     \item{content}{Tab body. Any tag or tagList, including this package's
#'       own components.}
#'     \item{disabled}{Whether the tab can be selected. Default `FALSE`.}
#'     \item{closable}{Whether this one tab can be closed, when `closable`
#'       is off for the rest.}
#'     \item{lazy}{Render the content only when the tab is first selected.
#'       Its components do not exist, and report nothing, until then.}
#'   }
#'   One unnamed list of them works too, as a list built in code.
#' @param tabs Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param selected,value Name of the initially selected tab; the first by
#'   default. `selected` is Shiny's name, as in [shiny::tabsetPanel()],
#'   `value` Element's (its `v-model`); give either.
#' @param type `NULL` for plain tabs, `"card"` or `"border-card"`.
#' @param tab_position `"top"` (default), `"right"`, `"bottom"` or `"left"`.
#' @param closable Show a close button on each tab. Closing removes the tab
#'   from the page; the server is told through `input$<id>_tab_remove`.
#' @param addable Show a "+" button; clicking it reports
#'   `input$<id>_tab_add`, and the server adds a tab with [insert_el_tab()].
#' @param editable `closable` and `addable` together.
#' @param before_leave `JS()` function
#'   `function(activeName, oldActiveName)` run before switching tabs; return
#'   `false`, or a promise that rejects, to stay put.
#' @param stretch Stretch the tabs to fill the available width.
#' @param add_icon The add button's icon, by name. Default `"Plus"`.
#' @param session In `el_tabs()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_tabs()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @template events
#' @return A Shiny UI element.
#'
#' @section Shiny inputs:
#' `r .el_events_md("el_tabs")`
#'
#' @examples
#' el_tabs(
#'   "t1",
#'   selected = "a",
#'   list(name = "a", label = "First", content = shiny::tags$p("One")),
#'   list(name = "b", label = "Second", content = shiny::tags$p("Two"))
#' )
#'
#' # A tab can hold other components
#' el_tabs(
#'   "t2",
#'   list(
#'     name = "data",
#'     label = "Data",
#'     content = el_table(data = head(iris, 3))
#'   ),
#'   list(name = "opts", label = "Options", content = el_switch("live"))
#' )
#' @section Binding:
#' `r .el_args_md("el_tabs")`
#'
#' @export
el_tabs <- function(
  id = NULL,
  ...,
  tabs = lifecycle::deprecated(),
  selected = NULL,
  type = NULL,
  tab_position = "top",
  closable = FALSE,
  addable = FALSE,
  editable = FALSE,
  stretch = FALSE,
  before_leave = NULL,
  add_icon = NULL,
  value = NULL,
  events = NULL,
  session = NULL
) {
  kids <- .el_children(list(...), tabs, "el_tabs", "tabs", list(id = id))
  id <- kids$id
  tabs <- kids$children
  rm(kids)
  .el_check_bindings("el_tabs", environment())
  # Element's editable is closable and addable together: a bound one binds
  # both, as an update's editable sets both
  if (inherits(editable, "vue_binding")) {
    closable <- editable
    addable <- editable
    editable <- FALSE
  }
  selected <- .vue_alias(selected, value, "selected", "value")
  .el_check_items(tabs, "tabs", c("name", "label"))
  .el_check_choices("el_tabs", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_tabs")
  }
  ns_id <- .vue_ui_id(id, session)
  if (isTRUE(editable)) {
    closable <- TRUE
    addable <- TRUE
  }
  names_vec <- vapply(tabs, function(t) as.character(t$name), character(1))
  if (!inherits(selected, "vue_binding")) {
    selected <- shiny::restoreInput(ns_id, selected)
    if (is.null(selected) || !selected %in% names_vec) {
      selected <- if (length(names_vec)) names_vec[1] else ""
    }
  }

  events <- .el_event_bindings(
    ns_id,
    "el_tabs",
    events,
    shapes = list(
      "tab-click" = "function(pane) { return pane.paneName; }",
      "edit" = "function(name, action) { return {target: name === undefined ? null : name, action: action}; }"
    )
  )
  # Element's own tabs; each tab's content is an island of its own
  # (.vue_islands()), placed in its pane -- the same for a tab the server
  # inserts later, and taken off the page with the tab when it is closed
  markup <- htmltools::tag(
    "el-tabs",
    c(
      list(
        "v-model" = "selected",
        ":type" = "type",
        ":tab-position" = "tabPosition",
        ":closable" = "closable",
        ":addable" = "addable",
        ":stretch" = "stretch",
        "@tab-remove" = "elRemoveTab"
      ),
      events$attrs,
      list(
        htmltools::tag(
          "el-tab-pane",
          list(
            "v-for" = "p in panes",
            ":key" = "p.name",
            ":name" = "p.name",
            ":label" = "p.label || ''",
            ":disabled" = "!!p.disabled",
            # unset unless the tab is closable on its own: the tabs' own
            # closable then decides, as Element's pane does
            ":closable" = "p.closable || undefined",
            ":lazy" = "!!p.lazy",
            htmltools::tag(
              "template",
              list(
                "v-if" = "p.labelHtml",
                "v-slot:label" = NA,
                htmltools::tags$span(`v-html` = "p.labelHtml")
              )
            ),
            htmltools::tag("shiny-island", list(":name" = "'tab:' + p.name"))
          )
        )
      ),
      lapply(tabs, .el_tab_content)
    )
  )
  el_widget(
    id = ns_id,
    markup = markup,
    props = .el_props(list(
      before_leave = before_leave,
      add_icon = if (!is.null(add_icon) && !inherits(add_icon, "vue_binding")) {
        .el_icon_name(add_icon)
      } else {
        add_icon
      }
    )),
    data = list(
      selected = selected,
      type = if (is.null(type)) "" else type,
      tabPosition = tab_position,
      closable = .vue_flag(closable),
      addable = .vue_flag(addable),
      stretch = .vue_flag(stretch),
      panes = unname(lapply(tabs, .el_tab_entry))
    ),
    methods = c(
      events$methods,
      list(
        # Closing a tab takes it off the page, as the server is told
        # (input$<id>_tab_remove); a closed selected tab hands the
        # selection to the first left
        elRemoveTab = JS(
          "function(name) { this.elDropPanes([name]); }"
        ),
        elDropPanes = JS(paste0(
          "function(names) { var self = this, host = this._shinyVueHost;",
          " this.panes = this.panes.filter(function(p) { return names.indexOf(p.name) < 0; });",
          " if (names.indexOf(this.selected) >= 0) this.selected = this.panes.length ? this.panes[0].name : '';",
          " this.$nextTick(function() { names.forEach(function(n) {",
          " var node = host && window.shinyVue.islandOf(host, 'tab:' + n);",
          " if (!node) return; if (window.Shiny && Shiny.unbindAll) Shiny.unbindAll(node);",
          " node.parentNode.removeChild(node); }); }); }"
        )),
        # remove_el_tab(): the panes deleted by name, and their content
        shinyVueEdited = JS(paste0(
          "function(e) { if (e.op === 'delete' && e.field === 'panes' && e.key === 'name') ",
          "this.elDropPanes([].concat(e.at)); }"
        ))
      )
    ),
    watch = list(
      # Shiny looks again at what the tab shown holds: an output held back
      # while it was hidden is drawn
      selected = JS(
        "function() { var el = this.$el; this.$nextTick(function() { if (window.jQuery && el) jQuery(el).trigger('shown'); }); }"
      )
    ),
    mounted = .vue_mounted_report(stats::setNames("selected", ns_id))
  )
}

#' A tab as the tabs' data hold it
#'
#' @param t A tab: `name`, `label` (text or a tag), `closable`, `disabled`,
#'   `lazy`.
#' @return A list: the label as text, or as HTML in `labelHtml`.
#' @noRd
.el_tab_entry <- function(t) {
  markup <- !is.null(t$label) && !is.character(t$label)
  list(
    name = as.character(t$name),
    label = if (!markup) t$label,
    labelHtml = if (markup) {
      as.character(htmltools::renderTags(t$label)$html)
    },
    closable = isTRUE(t$closable),
    disabled = isTRUE(t$disabled),
    lazy = isTRUE(t$lazy)
  )
}

#' A tab's content, as the island its pane shows
#'
#' Named `tab:<name>`; a lazy tab's is drawn and bound the first time it is
#' shown.
#'
#' @param t A tab.
#' @param lazy Whether to hold the content back until it is shown.
#' @return A tag marked `data-shiny-vue-island`.
#' @noRd
.el_tab_content <- function(t, lazy = isTRUE(t$lazy)) {
  htmltools::tags$div(
    `data-shiny-vue-island` = paste0("tab:", t$name),
    if (lazy) {
      htmltools::tag("template", list(`data-shiny-vue-lazy` = NA, t$content))
    } else {
      t$content
    }
  )
}

#' @rdname el_tabs
#' @section Updating from the server:
#' Server-side update for [el_tabs()]: the tab selected, and the tabs' look
#' -- `type` (`NA` for plain), `tab_position`, `closable`, `addable`,
#' `editable`, `stretch`, `before_leave` and `add_icon` (`NA` for Element's
#' defaults) -- as Element's props, all reactive there.
#'
#' `update_el_tabs()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_tabs(session, "section", selected = "data")
#'   })
#' }
#' @export
update_el_tabs <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  selected = NULL,
  type = NULL,
  tab_position = NULL,
  closable = NULL,
  addable = NULL,
  editable = NULL,
  stretch = NULL,
  before_leave = NULL,
  add_icon = NULL,
  value = NULL
) {
  .vue_check_session(session)
  selected <- .vue_alias(selected, value, "selected", "value")
  .el_check_choices(
    "el_tabs",
    list2env(Filter(
      Negate(is.null),
      list(type = if (!identical(type, NA)) type, tab_position = tab_position)
    ))
  )
  msg <- list(id = session$ns(id))
  if (!is.null(selected)) {
    msg$selected <- selected
  }
  # NA: Element's plain tabs
  if (!is.null(type)) {
    msg["type"] <- list(if (identical(type, NA)) "" else type)
  }
  if (!is.null(tab_position)) {
    msg$tabPosition <- tab_position
  }
  # Element's editable is closable and addable together
  if (isTRUE(editable)) {
    closable <- closable %||% TRUE
    addable <- addable %||% TRUE
  }
  if (!is.null(closable)) {
    msg$closable <- isTRUE(closable)
  }
  if (!is.null(addable)) {
    msg$addable <- isTRUE(addable)
  }
  if (!is.null(stretch)) {
    msg$stretch <- isTRUE(stretch)
  }
  # NA: Element's defaults (no guard, the plus icon)
  msg <- c(
    msg,
    .el_update_props(
      "el_tabs",
      Filter(
        Negate(is.null),
        list(
          before_leave = before_leave,
          add_icon = if (!is.null(add_icon) && !identical(add_icon, NA)) {
            .el_icon_name(add_icon)
          } else {
            add_icon
          }
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}


#' Add or remove a tab from the server
#'
#' Element's addable and editable tabs leave adding to the app: clicking "+"
#' reports `input$<id>_tab_add`, and the app decides what the new tab holds.
#' These are how, in the manner of [shiny::insertTab()] and
#' [shiny::removeTab()]. The content may hold any UI, this package's
#' components included.
#'
#' @param session Shiny session; the current one by default, as for
#'   [shiny::updateTextInput()].
#' @param id Tabs ID (un-namespaced).
#' @param tab The new tab: an [el_tab_pane()], as [bslib::nav_insert()]
#'   takes a `nav_panel()` -- or its name, with `label` and `content`.
#' @param label,content The new tab's label and content, when `tab` is a
#'   name.
#' @param name For `remove_el_tab()`, the name of the tab to remove.
#' @param closable Whether it can be closed. `NULL` follows the tabs'
#'   own setting.
#' @param select Whether to switch to it. Default `TRUE`.
#'
#' @return Called for its side effect; returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   library(shiny)
#'   ui <- el_page(el_tabs(
#'     "docs",
#'     editable = TRUE,
#'     el_tab_pane("Tab 1", tags$p("First"), name = "t1")
#'   ))
#'   server <- function(input, output, session) {
#'     n <- 1
#'     observeEvent(input$docs_tab_add, {
#'       n <<- n + 1
#'       insert_el_tab(
#'         session,
#'         "docs",
#'         el_tab_pane(paste("Tab", n), tags$p("New"), name = paste0("t", n))
#'       )
#'     })
#'   }
#'   shinyApp(ui, server)
#' }
#' @export
insert_el_tab <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  tab,
  label = NULL,
  content = NULL,
  closable = NULL,
  select = TRUE
) {
  .vue_check_session(session)
  if (inherits(tab, "el_tab_pane")) {
    label <- tab$label
    content <- tab$content
    closable <- tab$closable %||% closable
    name <- tab$name
  } else {
    name <- tab
    if (is.null(label)) {
      label <- name
    }
  }
  ns_id <- session$ns(id)
  # The content goes in through insertUI, which renders its dependencies and
  # binds what is inside, as an island in a holder of its own beside the
  # tabs' (.vue_islands()); the tab itself joins the tabs' panes, where its
  # pane shows that island
  shiny::insertUI(
    # an id may hold a dot or a colon, as Shiny's may: escaped, or `#a.b`
    # would look for an element `a` of class `b`
    selector = paste0("#", gsub("([^A-Za-z0-9_-])", "\\\\\\1", ns_id)),
    where = "beforeEnd",
    immediate = TRUE,
    session = session,
    ui = htmltools::tags$div(
      `data-shiny-vue-islands` = NA,
      style = "display: none",
      htmltools::tags$div(
        `data-shiny-island-of` = paste0("tab:", name),
        style = "display: contents",
        content
      )
    )
  )
  entry <- .el_tab_entry(list(name = name, label = label, closable = closable))
  msg <- list(
    id = ns_id,
    .edit = .vue_edit(list(panes = list(entry)), NULL, NULL, NULL, NULL)
  )
  if (isTRUE(select)) {
    msg$selected <- name
  }
  .vue_send_update(session, msg)
  invisible(NULL)
}

#' @rdname insert_el_tab
#' @export
remove_el_tab <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  name
) {
  .vue_check_session(session)
  .vue_send_update(
    session,
    list(
      id = session$ns(id),
      .edit = .vue_edit(NULL, NULL, list(panes = name), NULL, "name")
    )
  )
  invisible(NULL)
}
