#' Element Plus Dropdown Menu
#'
#' A dropdown menu triggered by hover or click. Each menu item fires a
#' command that is reported as a Shiny input.
#'
#' @param id Dropdown ID. Auto-generated UUID if `NULL`.
#' @param trigger_label The dropdown's trigger. Text gets a down arrow after
#'   it; a tag -- an icon, an avatar -- is used as it is. Default
#'   `"Dropdown"`.
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the menu entries, each an [el_dropdown_item()] -- or a
#'   named list with the same fields:
#'   \describe{
#'     \item{command}{Command value sent to `input$<id>` on click. Required.}
#'     \item{label}{Display text. Defaults to `command`.}
#'     \item{icon}{Icon class string (e.g. `"el-icon-edit"`). Optional.}
#'     \item{disabled}{Whether the item is disabled. Default `FALSE`.}
#'     \item{divided}{Whether to show a divider above this item. Default
#'       `FALSE`.}
#'   }
#'   One unnamed list of them works too, as a list built in code.
#' @param items Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param trigger Trigger event: `"hover"` (default) or `"click"`.
#' @param type Button type when `split_button = TRUE`: `"primary"`, etc.
#' @param size Size: `"large"`, `"default"` or `"small"`; `NULL` follows the form or the page.
#' @param split_button Whether to render as a split button (main + dropdown
#'   arrow). Default `FALSE`.
#' @param hide_on_click Whether to close the menu after an item is clicked.
#'   Default `TRUE`.
#' @param placement Dropdown placement: `"bottom-end"` (default), `"bottom"`,
#'   `"bottom-start"`, `"top"`, `"top-start"`, `"top-end"`.
#' @param disabled Whether the entire dropdown is disabled. `NULL`, the default,
#'   leaves it to Element: not disabled.
#' @param append_to Which element the dropdown CONTENT appends to. Element
#'   Plus's `append-to` (CSSSelector / HTMLElement).
#' @param button_props Props for the button component, refer to Button
#'   Attributes. Element Plus's `button-props` (object).
#' @param effect Tooltip theme, built-in theme: `dark` / `light`. Element
#'   Plus's `effect` ('dark' | 'light' / string).
#' @param max_height The max height of menu. Element Plus's `max-height`
#'   (string / number).
#' @param persistent When dropdown inactive and `persistent` is `false` ,
#'   dropdown menu will be destroyed. Element Plus's `persistent` (boolean).
#' @param popper_class Custom class name for Dropdown's dropdown. Element
#'   Plus's `popper-class` (string / object).
#' @param popper_options Popper.js parameters. Element Plus's `popper-options`
#'   (object).
#' @param popper_style Custom style for Dropdown's dropdown. Element Plus's
#'   `popper-style` (string / object).
#' @param role The ARIA role attribute for the dropdown menu. Depending on the
#'   use case, you may want to change this to 'navigation'. Element Plus's
#'   `role` (enum).
#' @param show_arrow Whether the tooltip content has an arrow. Element Plus's
#'   `show-arrow` (boolean).
#' @param teleported Whether the dropdown popup is teleported to the body.
#'   Element Plus's `teleported` (boolean).
#' @param trigger_keys Specify which keys on the keyboard can trigger when
#'   pressed. Element Plus's `trigger-keys` (`string[]`).
#' @param virtual_ref A CSS selector, `"#help-icon"`, for an element elsewhere
#'   on the page that the dropdown is attached to, in place of a trigger of its
#'   own. Element Plus's `virtual-ref` takes the element itself; the selector
#'   is looked up in the browser.
#' @param virtual_triggering Whether virtual triggering is enabled. Element
#'   Plus's `virtual-triggering` (boolean); `TRUE` when `virtual_ref` is
#'   given.
#' @param session In `el_dropdown()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_dropdown()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param show_timeout Delay in ms before the menu appears, for `trigger = "hover"`.
#' @param hide_timeout Delay in ms before the menu hides, for `trigger = "hover"`.
#' @param tabindex Tab index of the dropdown trigger.
#' @param width Component width, as a CSS unit -- `"200px"`, `"50%"`, or a
#'   number taken as pixels. Element's own markup carries it, so it behaves
#'   like the `width` argument of a Shiny input.
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#'
#' @template events
#' @template on
#' @return An `htmltools` tagList with a Vue-managed dropdown component.
#'
#' @section Shiny inputs:
#' `r .el_events_md("el_dropdown")`
#'
#' @examples
#' el_dropdown(
#'   "dd1",
#'   "Actions",
#'   list(command = "edit", label = "Edit", icon = "el-icon-edit"),
#'   list(command = "copy", label = "Copy", icon = "el-icon-document"),
#'   list(
#'     command = "delete",
#'     label = "Delete",
#'     icon = "el-icon-delete",
#'     divided = TRUE
#'   )
#' )
#' @section Binding:
#' `r .el_args_md("el_dropdown")`
#'
#' @export
el_dropdown <- function(
  id = NULL,
  trigger_label = "Dropdown",
  ...,
  items = lifecycle::deprecated(),
  trigger = "hover",
  type = NULL,
  size = NULL,
  split_button = FALSE,
  hide_on_click = TRUE,
  placement = "bottom-end",
  disabled = NULL,
  show_timeout = NULL,
  hide_timeout = NULL,
  tabindex = NULL,
  append_to = NULL,
  button_props = NULL,
  effect = NULL,
  max_height = NULL,
  persistent = NULL,
  popper_class = NULL,
  popper_options = NULL,
  popper_style = NULL,
  role = NULL,
  show_arrow = NULL,
  teleported = NULL,
  trigger_keys = NULL,
  virtual_ref = NULL,
  virtual_triggering = NULL,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL,
  session = NULL
) {
  kids <- .el_children(
    list(...),
    items,
    "el_dropdown",
    "items",
    list(id = id, trigger_label = trigger_label)
  )
  id <- kids$id
  # the default trigger, also when the children came where it goes
  trigger_default <- missing(trigger_label) || is.null(kids$trigger_label)
  trigger_label <- kids$trigger_label %||% "Dropdown"
  items <- kids$children
  rm(kids)
  .el_check_bindings("el_dropdown", environment())
  .el_check_items(items, "items", c("command", "label"))
  .el_check_choices("el_dropdown", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_dropdown")
  }
  ns_id <- .vue_ui_id(id, session)

  # Build el-dropdown-item tags
  item_tags <- lapply(items, function(item) {
    cmd <- item$command
    lbl <- if (!is.null(item$label)) item$label else as.character(cmd)
    i_attrs <- list(":command" = jsonlite::toJSON(cmd, auto_unbox = TRUE))
    if (isTRUE(item$disabled)) {
      i_attrs[[":disabled"]] <- "true"
    }
    if (isTRUE(item$divided)) {
      i_attrs[[":divided"]] <- "true"
    }
    # An icon by name is the item's prop; a tag fills its icon slot
    icon_slot <- NULL
    if (is.character(item$icon)) {
      i_attrs[["icon"]] <- .el_icon_name(item$icon)
    } else if (!is.null(item$icon)) {
      icon_slot <- .vue_slot("icon", item$icon)
    }

    htmltools::tag("el-dropdown-item", c(i_attrs, list(lbl, icon_slot)))
  })

  menu_tag <- .vue_slot(
    "dropdown",
    htmltools::tag("el-dropdown-menu", item_tags)
  )

  # A component as the trigger -- el_button() -- is rendered there as a
  # child of the dropdown (.vue_islands()), its own element the trigger
  if (!is.character(trigger_label)) {
    trigger_label <- .el_resolve(trigger_label)
  }
  is_component <- inherits(trigger_label, "shiny.tag.list") &&
    any(vapply(
      trigger_label,
      function(p) {
        inherits(p, "shiny.tag") && "data-shiny-vue" %in% names(p$attribs)
      },
      logical(1)
    ))
  dd_attrs <- list(
    ":trigger" = "trigger",
    ":hide-on-click" = "hideOnClick",
    ":placement" = "placement",
    ":split-button" = "splitButton",
    "@command" = "handleCommand"
  )

  # Forwarded to input$<id>_<event>; see .el_event_bindings().
  events <- .el_event_bindings(
    ns_id,
    "el_dropdown",
    events,
    on = on
  )
  dd_attrs <- c(dd_attrs, events$attrs)
  vue_data <- list(
    trigger = trigger,
    hideOnClick = hide_on_click,
    placement = placement,
    splitButton = split_button,
    count = 0L
  )
  methods <- c(
    events$methods,
    list(
      handleCommand = JS(sprintf(
        "function(cmd) { this.count++; window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s', cmd, {priority: 'event'}); window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s_count', this.count); }",
        ns_id,
        ns_id
      ))
    )
  )

  # Trigger slot content
  trigger_content <- if (!is.null(virtual_ref) && trigger_default) {
    # attached to an element elsewhere on the page: no trigger of its own
    NULL
  } else if (isTRUE(split_button)) {
    # split button — label is the main button text
    trigger_label
  } else if (is.character(trigger_label)) {
    shiny::tags$span(
      class = "el-dropdown-link",
      trigger_label,
      htmltools::HTML(
        '<el-icon class="el-icon--right"><arrow-down /></el-icon>'
      )
    )
  } else if (inherits(trigger_label, "shiny.tag") || is_component) {
    # A tag is the trigger as given -- a button, an icon, an avatar -- with
    # no arrow added, as Element's own examples write it: Element puts its
    # focus and aria attributes on it
    trigger_label
  } else {
    # Element's trigger is one element
    shiny::tags$span(class = "el-dropdown-link", trigger_label)
  }

  el_widget(
    props = .el_props(list(
      disabled = disabled,
      type = type,
      size = size,
      show_timeout = show_timeout,
      hide_timeout = hide_timeout,
      tabindex = tabindex,
      append_to = append_to,
      button_props = button_props,
      effect = effect,
      max_height = max_height,
      persistent = persistent,
      popper_class = popper_class,
      popper_options = popper_options,
      popper_style = popper_style,
      role = role,
      show_arrow = show_arrow,
      teleported = teleported,
      trigger_keys = trigger_keys,
      virtual_ref = virtual_ref,
      virtual_triggering = virtual_triggering
    )),
    id = ns_id,
    markup = htmltools::tag(
      "el-dropdown",
      c(dd_attrs, list(trigger_content, menu_tag))
    ),
    data = vue_data,
    methods = methods,
    width = width,
    slots = slots
  )
}


#' @rdname el_dropdown
#' @section Updating from the server:
#' Server-side update for [el_dropdown()].
#'
#' Every other argument of [el_dropdown()] that can change once it is
#' drawn is an argument here too, under the same name. One left `NULL`
#' stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_dropdown()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_dropdown(session, "actions", disabled = TRUE)
#'   })
#' }
#' @export
update_el_dropdown <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  disabled = NULL,
  trigger = NULL,
  type = NULL,
  size = NULL,
  split_button = NULL,
  hide_on_click = NULL,
  placement = NULL,
  show_timeout = NULL,
  hide_timeout = NULL,
  tabindex = NULL,
  append_to = NULL,
  button_props = NULL,
  effect = NULL,
  max_height = NULL,
  persistent = NULL,
  popper_class = NULL,
  popper_options = NULL,
  popper_style = NULL,
  role = NULL,
  show_arrow = NULL,
  teleported = NULL,
  trigger_keys = NULL,
  virtual_ref = NULL,
  virtual_triggering = NULL
) {
  .vue_check_session(session)
  ns_id <- session$ns(id)
  msg <- list(id = ns_id)
  msg <- c(
    msg,
    .el_update_props(
      "el_dropdown",
      Filter(
        Negate(is.null),
        list(
          disabled = disabled,
          trigger = trigger,
          type = type,
          size = size,
          split_button = split_button,
          hide_on_click = hide_on_click,
          placement = placement,
          show_timeout = show_timeout,
          hide_timeout = hide_timeout,
          tabindex = tabindex,
          append_to = append_to,
          button_props = button_props,
          effect = effect,
          max_height = max_height,
          persistent = persistent,
          popper_class = popper_class,
          popper_options = popper_options,
          popper_style = popper_style,
          role = role,
          show_arrow = show_arrow,
          teleported = teleported,
          trigger_keys = trigger_keys,
          virtual_ref = virtual_ref,
          virtual_triggering = virtual_triggering
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
