#' Element Plus Steps Component
#'
#' @param id Steps ID (auto-generated if NULL)
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the steps, each an [el_step()] -- or a list with
#'   `title`, `description`,
#'   `icon` and `status`. `title`, `description` and `icon` may be markup
#'   rather than text, which fills the step's slot of that name.
#'   One unnamed list of them works too, as a list built in code.
#' @param steps Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param active Current active step index (0-based)
#' @param space Step spacing (number or percentage string)
#' @param direction Display direction ("horizontal" or "vertical")
#' @param process_status Status of current step
#' @param finish_status Status of finished steps
#' @param align_center Center align title and description
#' @param simple Apply simple style
#' @param session In `el_steps()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_steps()`, the Shiny session, the
#'   current one by default, as for [shiny::updateTextInput()].
#' @param width Component width, as a CSS unit -- `"200px"`, `"50%"`, or a
#'   number taken as pixels. Element's own markup carries it, so it behaves
#'   like the `width` argument of a Shiny input.
#' @param slots Named list of Element slot contents, such as
#'   `list(title = shiny::tags$b("Bold"))`. A shiny.element component
#'   given here is rendered in the slot as a component of its own. For a
#'   scoped slot, write the template with [template()].
#' @template events
#' @template on
#' @return A Shiny UI element.
#' @section Shiny inputs:
#' `r .el_events_md("el_steps")`
#'
#' @section Binding:
#' `r .el_args_md("el_steps")`
#'
#' @export
#' @examples
#' # Basic usage
#' el_steps(
#'   id = "my_steps",
#'   list(title = "Step 1"),
#'   list(title = "Step 2"),
#'   list(title = "Step 3")
#' )
#'
#' # With descriptions and icons
#' el_steps(
#'   id = "my_steps",
#'   active = 1,
#'   finish_status = "success",
#'   list(
#'     title = "Step 1",
#'     description = "Complete registration",
#'     icon = "el-icon-edit"
#'   ),
#'   list(
#'     title = "Step 2",
#'     description = "Upload documents",
#'     icon = "el-icon-upload"
#'   ),
#'   list(title = "Step 3", description = "Finish", icon = "el-icon-picture")
#' )
el_steps <- function(
  id = NULL,
  ...,
  steps = lifecycle::deprecated(),
  active = 0,
  space = NULL,
  direction = "horizontal",
  process_status = "process",
  finish_status = "finish",
  align_center = FALSE,
  simple = FALSE,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL,
  session = NULL
) {
  kids <- .el_children(list(...), steps, "el_steps", "steps", list(id = id))
  id <- kids$id
  steps <- kids$children
  rm(kids)
  .el_check_bindings("el_steps", environment())
  .el_check_items(steps, "steps", c("title", "description"))
  if (is.null(id)) {
    id <- .vue_auto_id("el_steps")
  }
  ns_id <- .vue_ui_id(id, session)

  # Generate el-step tags from list
  step_tags <- lapply(steps, function(step) {
    .el_check_choices("el_steps", environment())
    # Text goes in the attribute; markup -- an icon beside a title, a link in
    # a description -- goes in the step's slot of the same name.
    attrs <- list()
    for (field in c("title", "description", "icon")) {
      value <- step[[field]]
      if (is.null(value)) {
        next
      }
      if (is.character(value)) {
        attrs[[field]] <- value
      } else {
        attrs <- c(attrs, list(.vue_slot(field, value)))
      }
    }
    if (!is.null(step$status)) {
      attrs$status <- step$status
    }

    htmltools::tag("el-step", attrs)
  })

  # Build el-steps attributes
  steps_attrs <- list(
    ":active" = "active",
    ":direction" = "direction",
    ":process-status" = "processStatus",
    ":finish-status" = "finishStatus",
    ":align-center" = "alignCenter",
    ":simple" = "simple"
  )
  # Build Vue data object
  vue_data <- list(
    active = active,
    direction = direction,
    processStatus = process_status,
    finishStatus = finish_status,
    alignCenter = align_center,
    simple = simple
  )
  # Create component UI
  # Element Plus's change, as the active step moves
  events <- .el_event_bindings(
    ns_id,
    "el_steps",
    events,
    on = on
  )
  steps_attrs <- c(steps_attrs, events$attrs)
  el_widget(
    props = .el_props(list(space = space)),
    id = ns_id,
    markup = htmltools::tag("el-steps", c(steps_attrs, step_tags)),
    data = vue_data,
    methods = events$methods,
    watch = list(
      active = JS(sprintf(
        "function(newVal) { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%s', newVal); }",
        ns_id
      ))
    ),
    mounted = .vue_mounted_report(stats::setNames("active", ns_id)),
    width = width,
    slots = slots
  )
}

#' @rdname el_steps
#' @section Updating from the server:
#' `update_el_steps()` changes the component from the server.
#'
#' Every other argument of [el_steps()] that can change once it is
#' drawn is an argument here too, under the same name. One left `NULL`
#' stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_steps()` is called for its side effect and returns `NULL` invisibly.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_steps(session, "wizard", active = 2)
#'   })
#' }
#' @export
update_el_steps <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  active = NULL,
  process_status = NULL,
  finish_status = NULL,
  space = NULL,
  direction = NULL,
  align_center = NULL,
  simple = NULL
) {
  .vue_check_session(session)
  ns_id <- session$ns(id)
  message <- list(id = ns_id)
  if (!is.null(active)) {
    message$active <- active
  }
  if (!is.null(process_status)) {
    message$processStatus <- process_status
  }
  if (!is.null(finish_status)) {
    message$finishStatus <- finish_status
  }

  message <- c(
    message,
    .el_update_props(
      "el_steps",
      Filter(
        Negate(is.null),
        list(
          space = space,
          direction = direction,
          align_center = align_center,
          simple = simple
        )
      )
    )
  )
  .vue_send_update(session, message)
  invisible(NULL)
}
