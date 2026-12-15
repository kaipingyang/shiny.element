#' Element Plus Carousel
#'
#' A slideshow of items, horizontal or vertical.
#'
#' @param id Carousel ID (auto-generated if NULL).
#' @param ... The children, as Element nests them, unnamed after the id --
#'   the slides, each an [el_carousel_item()] -- or a list
#'   with `content` (a tag,
#'   tagList or string) and optionally `name`, used as the value reported when
#'   that slide is showing, and `label`, shown on its indicator. A slide's
#'   content may hold this package's components: they are rendered there as
#'   the carousel's children, each keeping its own id and `update_el_*()`.
#'   One unnamed list of them works too, as a list built in code.
#' @param items Deprecated in 0.4.0: the children as one list; give them in
#'   `...`.
#' @param height Slide height, e.g. `"300px"`.
#' @param initial_index Index of the slide shown first, 0-based.
#' @param autoplay Cycle through the slides on a timer.
#' @param interval Milliseconds between slides when `autoplay` is on.
#' @param trigger What switches slides when an indicator is used:
#'   `"hover"` (default) or `"click"`.
#' @param indicator_position `"outside"`, `"none"`, or NULL for inside.
#' @param arrow When to show the arrows: `"hover"` (default), `"always"` or
#'   `"never"`.
#' @param type `"card"` for the stacked card layout, or NULL for plain.
#' @param loop Return to the first slide after the last.
#' @param direction `"horizontal"` (default) or `"vertical"`.
#' @param card_scale When type is card, scaled size of secondary cards.
#'   Element Plus's `card-scale` (number).
#' @param motion_blur Infuse dynamism and smoothness into the carousel.
#'   Element Plus's `motion-blur` (boolean).
#' @param pause_on_hover Pause autoplay when hover. Element Plus's
#'   `pause-on-hover` (boolean).
#' @param session In `el_carousel()`, deprecated: inside a module, wrap `id` in
#'   `ns()`, as for any Shiny input; a session given here namespaces `id`
#'   once more, with a warning. In `update_el_carousel()`, the Shiny session, the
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
#' @section Shiny inputs:
#' `r .el_events_md("el_carousel")`
#'
#' @section Element methods:
#' Callable with [call_el()]:
#'
#' - `next()` -- Switch to the next slide
#' - `prev()` -- Switch to the previous slide
#' - `setActiveItem()` -- Manually switch slide
#'
#' @return A Shiny UI element.
#' @section Binding:
#' `r .el_args_md("el_carousel")`
#'
#' @export
#' @examples
#' el_carousel(
#'   id = "banner",
#'   height = "200px",
#'   list(name = "one", content = shiny::tags$h3("First slide")),
#'   list(name = "two", content = shiny::tags$h3("Second slide")),
#'   list(name = "three", content = shiny::tags$h3("Third slide"))
#' )
#'
#' # Card layout, switching on click rather than hover
#' el_carousel(
#'   id = "cards",
#'   type = "card",
#'   trigger = "click",
#'   height = "180px",
#'   lapply(1:4, function(i) list(content = paste("Card", i)))
#' )
el_carousel <- function(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  height = "300px",
  initial_index = 0,
  autoplay = TRUE,
  interval = 3000,
  trigger = "hover",
  indicator_position = NULL,
  arrow = "hover",
  type = NULL,
  loop = TRUE,
  direction = "horizontal",
  card_scale = NULL,
  motion_blur = NULL,
  pause_on_hover = NULL,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL
) {
  kids <- .el_children(list(...), items, "el_carousel", "items", list(id = id))
  id <- kids$id
  items <- kids$children
  rm(kids)
  .el_check_bindings("el_carousel", environment())
  .el_check_items(items, "items", c("content", "name"))
  .el_check_choices("el_carousel", environment())
  if (is.null(id)) {
    id <- .vue_auto_id("el_carousel")
  }
  ns_id <- .vue_ui_id(id, session)

  # Slides are generated in R rather than with v-for so their content can be
  # any htmltools markup rather than a string.
  # A component on a slide is rendered there as a child of the carousel
  # (.vue_islands())

  carousel_attrs <- list(
    ref = "carousel",
    ":height" = "height",
    ":initial-index" = "initialIndex",
    ":autoplay" = "autoplay",
    ":interval" = "interval",
    ":trigger" = "trigger",
    ":arrow" = "arrow",
    ":loop" = "loop",
    ":direction" = "direction",
    "@change" = "handleChange"
  )

  names_vec <- vapply(
    items,
    function(item) {
      if (is.null(item$name)) "" else as.character(item$name)
    },
    character(1)
  )

  vue_data <- list(
    height = height,
    initialIndex = initial_index,
    autoplay = autoplay,
    interval = interval,
    trigger = trigger,
    arrow = arrow,
    loop = loop,
    direction = direction,
    itemNames = as.list(names_vec),
    active = initial_index,
    activeName = if (length(names_vec) > initial_index + 1L) {
      names_vec[initial_index + 1L]
    } else {
      ""
    }
  )

  handle_change <- list(
    handleChange = JS(sprintf(
      paste0(
        "function(index) { var self = this; self.active = index; ",
        "self.activeName = self.itemNames[index] || ''; ",
        "window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%1$s', index); ",
        "window.Shiny && Shiny.setInputValue && Shiny.setInputValue('%1$s_name', self.activeName); }"
      ),
      ns_id
    ))
  )

  item_tags <- Map(
    function(item, content) {
      # name lets setActiveItem() pick a slide by name; label is shown on its
      # indicator
      attrs <- list()
      if (!is.null(item$name)) {
        attrs$name <- item$name
      }
      if (!is.null(item$label)) {
        attrs$label <- item$label
      }
      attrs$style <- item$style
      attrs$class <- item$class
      htmltools::tag("el-carousel-item", c(attrs, list(content)))
    },
    items,
    lapply(items, function(item) .el_resolve(item$content))
  )

  el_widget(
    props = .el_props(
      list(
        indicator_position = indicator_position,
        type = type,
        card_scale = card_scale,
        motion_blur = motion_blur,
        pause_on_hover = pause_on_hover
      ),
      fields = c(indicator_position = "indicatorPosition"),
      was = "carousel"
    ),
    id = ns_id,
    markup = htmltools::tag(
      "el-carousel",
      c(carousel_attrs, unname(item_tags))
    ),
    data = vue_data,
    # update_el_carousel(active =) moves the carousel rather than set a field
    methods = c(
      handle_change,
      list(
        shinyVueReceive = JS(paste0(
          "function(d) { if ('active' in d) { ",
          "if (this.$refs.carousel) this.$refs.carousel.setActiveItem(d.active); ",
          "delete d.active; } return d; }"
        ))
      )
    ),
    mounted = .vue_mounted_report(stats::setNames(
      c("active", "activeName"),
      paste0(ns_id, c("", "_name"))
    )),
    width = width,
    slots = slots,
    on = on
  )
}

#' @rdname el_carousel
#' @section Updating from the server:
#' `update_el_carousel()` changes the component from the server.
#'
#' Every other argument of [el_carousel()] that can change once it is
#' drawn is an argument here too, under the same name. One left `NULL`
#' stays as it is; `NA` returns it to Element's default.
#'
#' `update_el_carousel()` is called for its side effect and returns `NULL` invisibly.
#' @param active Index of the slide to show, 0-based.
#' @examples
#' if (interactive()) {
#'   # inside a server function
#'   observeEvent(input$go, {
#'     update_el_carousel(session, "banner", active = 2)
#'   })
#' }
#' @export
update_el_carousel <- function(
  session = shiny::getDefaultReactiveDomain(),
  id,
  active = NULL,
  autoplay = NULL,
  interval = NULL,
  height = NULL,
  initial_index = NULL,
  trigger = NULL,
  indicator_position = NULL,
  arrow = NULL,
  loop = NULL,
  direction = NULL,
  type = NULL,
  card_scale = NULL,
  motion_blur = NULL,
  pause_on_hover = NULL
) {
  .vue_check_session(session)
  .el_check_choices("el_carousel", environment())
  msg <- list(id = session$ns(id))
  # `initial-index` is read once at mount and has no watcher, so moving to a
  # slide is a method call; the handler does that part.
  if (!is.null(active)) {
    msg$active <- active
  }
  msg <- c(
    msg,
    .el_update_props(
      "el_carousel",
      Filter(
        Negate(is.null),
        list(
          autoplay = autoplay,
          interval = interval,
          height = height,
          initial_index = initial_index,
          trigger = trigger,
          indicator_position = indicator_position,
          arrow = arrow,
          loop = loop,
          direction = direction,
          type = type,
          card_scale = card_scale,
          motion_blur = motion_blur,
          pause_on_hover = pause_on_hover
        )
      )
    )
  )
  .vue_send_update(session, msg)
  invisible(NULL)
}
