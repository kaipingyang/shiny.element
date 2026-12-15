# Element Plus Carousel

A slideshow of items, horizontal or vertical.

## Usage

``` r
el_carousel(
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
)

update_el_carousel(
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
)
```

## Arguments

- id:

  Carousel ID (auto-generated if NULL).

- ...:

  The children, as Element nests them, unnamed after the id – the
  slides, each an
  [`el_carousel_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_carousel_item.md)
  – or a list with `content` (a tag, tagList or string) and optionally
  `name`, used as the value reported when that slide is showing, and
  `label`, shown on its indicator. A slide's content may hold this
  package's components: they are rendered there as the carousel's
  children, each keeping its own id and `update_el_*()`. One unnamed
  list of them works too, as a list built in code.

- items:

  Deprecated in 0.4.0: the children as one list; give them in `...`.

- height:

  Slide height, e.g. `"300px"`.

- initial_index:

  Index of the slide shown first, 0-based.

- autoplay:

  Cycle through the slides on a timer.

- interval:

  Milliseconds between slides when `autoplay` is on.

- trigger:

  What switches slides when an indicator is used: `"hover"` (default) or
  `"click"`.

- indicator_position:

  `"outside"`, `"none"`, or NULL for inside.

- arrow:

  When to show the arrows: `"hover"` (default), `"always"` or `"never"`.

- type:

  `"card"` for the stacked card layout, or NULL for plain.

- loop:

  Return to the first slide after the last.

- direction:

  `"horizontal"` (default) or `"vertical"`.

- card_scale:

  When type is card, scaled size of secondary cards. Element Plus's
  `card-scale` (number).

- motion_blur:

  Infuse dynamism and smoothness into the carousel. Element Plus's
  `motion-blur` (boolean).

- pause_on_hover:

  Pause autoplay when hover. Element Plus's `pause-on-hover` (boolean).

- width:

  Component width, as a CSS unit – `"200px"`, `"50%"`, or a number taken
  as pixels. Element's own markup carries it, so it behaves like the
  `width` argument of a Shiny input.

- slots:

  Named list of Element slot contents, such as
  `list(title = shiny::tags$b("Bold"))`. A shiny.element component given
  here is rendered in the slot as a component of its own. For a scoped
  slot, write the template with
  [`template()`](https://kaipingyang.github.io/shiny.element/dev/reference/template.md).

- on:

  Handlers of your own, for an event not reported or to send something
  else: a named list of
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  functions, one per event – Element's, or a DOM event with Vue's
  modifiers (`"keyup.enter"`). Each is called with `report` and the
  event's arguments; `report(name, value)` sets `input$<id>_<name>`. See
  [`el_widget()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_widget.md).

- session:

  In `el_carousel()`, deprecated: inside a module, wrap `id` in `ns()`,
  as for any Shiny input; a session given here namespaces `id` once
  more, with a warning. In `update_el_carousel()`, the Shiny session,
  the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

- active:

  Index of the slide to show, 0-based.

## Value

A Shiny UI element.

## Shiny inputs

|                   |          |                                        |
|-------------------|----------|----------------------------------------|
| Input             | Reported | Value                                  |
| `input$<id>`      | unasked  | the index of the slide showing, from 0 |
| `input$<id>_name` | unasked  | its `name`, if it has one              |

The same list as `el_events("el_carousel")`, which says how an event's
arguments travel.

## Element methods

Callable with
[`call_el()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_el.md):

- `next()` – Switch to the next slide

- `prev()` – Switch to the previous slide

- `setActiveItem()` – Manually switch slide

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `items` (the slides, drawn by R); `initial_index` (read by R as
the slides are drawn); `width` (the mount point's style).

## Updating from the server

`update_el_carousel()` changes the component from the server.

Every other argument of `el_carousel()` that can change once it is drawn
is an argument here too, under the same name. One left `NULL` stays as
it is; `NA` returns it to Element's default.

`update_el_carousel()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
el_carousel(
  id = "banner",
  height = "200px",
  list(name = "one", content = shiny::tags$h3("First slide")),
  list(name = "two", content = shiny::tags$h3("Second slide")),
  list(name = "three", content = shiny::tags$h3("Third slide"))
)
#> <div id="banner" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="banner_container" style="display: contents">
#>   <el-carousel v-bind="$optional(&#39;carousel&#39;)" ref="carousel" :height="height" :initial-index="initialIndex" :autoplay="autoplay" :interval="interval" :trigger="trigger" :arrow="arrow" :loop="loop" :direction="direction" @change="handleChange">
#>     <el-carousel-item name="one">
#>       <h3>First slide</h3>
#>     </el-carousel-item>
#>     <el-carousel-item name="two">
#>       <h3>Second slide</h3>
#>     </el-carousel-item>
#>     <el-carousel-item name="three">
#>       <h3>Third slide</h3>
#>     </el-carousel-item>
#>   </el-carousel>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"height":"200px","initialIndex":0,"autoplay":true,"interval":3000,"trigger":"hover","arrow":"hover","loop":true,"direction":"horizontal","itemNames":["one","two","three"],"active":0,"activeName":"one","indicatorPosition":null,"type":null,"cardScale":null,"motionBlur":null,"pauseOnHover":null},"methods":{"handleChange":"function(index) { var self = this; self.active = index; self.activeName = self.itemNames[index] || ''; window.Shiny && Shiny.setInputValue && Shiny.setInputValue('banner_name', self.activeName); }","shinyVueReceive":"function(d) { if ('active' in d) { if (this.$refs.carousel) this.$refs.carousel.setActiveItem(d.active); delete d.active; } return d; }"},"mounted":"function() { var self = this; var send = function() { window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"banner_name\", self.activeName); }; if (window.Shiny && Shiny.shinyapp && typeof Shiny.shinyapp.isConnected === 'function' && Shiny.shinyapp.isConnected()) { send(); } else if (window.jQuery) { jQuery(document).one('shiny:connected', send); } var prev = self._svReport; self._svReport = function() { if (prev) prev(); self.$nextTick(send); }; }"},"input":"active","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"carousel":{"indicator-position":"indicatorPosition","type":"type","card-scale":"cardScale","motion-blur":"motionBlur","pause-on-hover":"pauseOnHover"}},"renamed":{"carouselType":"type","carouselCardScale":"cardScale","carouselMotionBlur":"motionBlur","carouselPauseOnHover":"pauseOnHover"},"evals":["options.methods.handleChange","options.methods.shinyVueReceive","options.mounted"]}</script>
#> </div>

# Card layout, switching on click rather than hover
el_carousel(
  id = "cards",
  type = "card",
  trigger = "click",
  height = "180px",
  lapply(1:4, function(i) list(content = paste("Card", i)))
)
#> <div id="cards" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="cards_container" style="display: contents">
#>   <el-carousel v-bind="$optional(&#39;carousel&#39;)" ref="carousel" :height="height" :initial-index="initialIndex" :autoplay="autoplay" :interval="interval" :trigger="trigger" :arrow="arrow" :loop="loop" :direction="direction" @change="handleChange">
#>     <el-carousel-item>Card 1</el-carousel-item>
#>     <el-carousel-item>Card 2</el-carousel-item>
#>     <el-carousel-item>Card 3</el-carousel-item>
#>     <el-carousel-item>Card 4</el-carousel-item>
#>   </el-carousel>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"height":"180px","initialIndex":0,"autoplay":true,"interval":3000,"trigger":"click","arrow":"hover","loop":true,"direction":"horizontal","itemNames":["","","",""],"active":0,"activeName":"","indicatorPosition":null,"type":"card","cardScale":null,"motionBlur":null,"pauseOnHover":null},"methods":{"handleChange":"function(index) { var self = this; self.active = index; self.activeName = self.itemNames[index] || ''; window.Shiny && Shiny.setInputValue && Shiny.setInputValue('cards_name', self.activeName); }","shinyVueReceive":"function(d) { if ('active' in d) { if (this.$refs.carousel) this.$refs.carousel.setActiveItem(d.active); delete d.active; } return d; }"},"mounted":"function() { var self = this; var send = function() { window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"cards_name\", self.activeName); }; if (window.Shiny && Shiny.shinyapp && typeof Shiny.shinyapp.isConnected === 'function' && Shiny.shinyapp.isConnected()) { send(); } else if (window.jQuery) { jQuery(document).one('shiny:connected', send); } var prev = self._svReport; self._svReport = function() { if (prev) prev(); self.$nextTick(send); }; }"},"input":"active","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"carousel":{"indicator-position":"indicatorPosition","type":"type","card-scale":"cardScale","motion-blur":"motionBlur","pause-on-hover":"pauseOnHover"}},"renamed":{"carouselType":"type","carouselCardScale":"cardScale","carouselMotionBlur":"motionBlur","carouselPauseOnHover":"pauseOnHover"},"evals":["options.methods.handleChange","options.methods.shinyVueReceive","options.mounted"]}</script>
#> </div>
if (interactive()) {
  # inside a server function
  observeEvent(input$go, {
    update_el_carousel(session, "banner", active = 2)
  })
}
```
