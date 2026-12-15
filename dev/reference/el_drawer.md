# Element Plus Drawer

A panel that slides in from an edge of the viewport.

## Usage

``` r
el_drawer(
  id = NULL,
  title = "",
  content = NULL,
  visible = FALSE,
  direction = "rtl",
  size = "30%",
  modal = TRUE,
  with_header = TRUE,
  show_close = TRUE,
  close_on_press_escape = TRUE,
  custom_class = NULL,
  append_to_body = FALSE,
  destroy_on_close = FALSE,
  before_close = NULL,
  footer = NULL,
  resizable = FALSE,
  modal_penetrable = FALSE,
  close_on_click_modal = TRUE,
  lock_scroll = TRUE,
  modal_class = NULL,
  header_class = NULL,
  body_class = NULL,
  footer_class = NULL,
  append_to = NULL,
  open_delay = NULL,
  close_delay = NULL,
  z_index = NULL,
  header_aria_level = "2",
  events = NULL,
  session = NULL
)

update_el_drawer(
  session = shiny::getDefaultReactiveDomain(),
  id,
  visible = NULL,
  title = NULL,
  size = NULL,
  direction = NULL,
  modal = NULL,
  with_header = NULL,
  show_close = NULL,
  close_on_click_modal = NULL,
  close_on_press_escape = NULL,
  lock_scroll = NULL,
  append_to_body = NULL,
  destroy_on_close = NULL,
  before_close = NULL,
  resizable = NULL,
  modal_penetrable = NULL,
  modal_class = NULL,
  header_class = NULL,
  body_class = NULL,
  footer_class = NULL,
  append_to = NULL,
  open_delay = NULL,
  close_delay = NULL,
  z_index = NULL,
  header_aria_level = NULL
)
```

## Arguments

- id:

  Drawer ID. Auto-generated UUID if `NULL`.

- title:

  Header text.

- content:

  Drawer body. Any tag or tagList, including this package's own
  components.

- visible:

  Whether it starts open: Element Plus's `model-value`.

- direction:

  Edge it slides from: `"rtl"` (from the right, the default), `"ltr"`,
  `"ttb"` or `"btt"`.

- size:

  Width for a horizontal drawer, height for a vertical one.

- modal:

  Show the backdrop.

- with_header:

  Show the header bar.

- show_close:

  Show the close button in the header.

- close_on_press_escape:

  Close on Escape.

- custom_class:

  Extra class name for the panel.

- append_to_body:

  `append_to = "body"`.

- destroy_on_close:

  Re-create the content each time it opens, and remove it when it
  closes: inputs inside start from their initial values again.

- before_close:

  `htmltools::JS()` function `function(done)`, run when the user closes
  it – by the cross, the backdrop or Escape; call `done()` to let it
  close.

- footer:

  Footer content, usually buttons. `NULL` for none.

- resizable:

  Let the drawer be resized by dragging its inner edge.

- modal_penetrable:

  Let clicks through the backdrop to the page beneath, when
  `modal = FALSE`.

- close_on_click_modal:

  Close when the backdrop is clicked. (Element UI's `wrapper-closable`.)

- lock_scroll:

  Whether the page stops scrolling while it is open.

- modal_class, header_class, body_class, footer_class:

  Extra class names for the backdrop, the header, the body and the
  footer.

- append_to:

  A CSS selector for where the overlay goes when it opens, so a
  container's `overflow` or `transform` cannot clip it. Its components
  keep working; they are moved, not re-created.

- open_delay, close_delay:

  Milliseconds to wait before opening and closing.

- z_index:

  The overlay's z-index, instead of the next one Element Plus hands out.

- header_aria_level:

  The title's `aria-level`. Default `"2"`.

- events:

  Element's events to report besides those reported unasked, by name:
  `events = "node_drop"` reports `input$<id>_node_drop`. The component's
  are listed under "Shiny inputs", and by
  [`el_events()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_events.md);
  a name it does not have is an error.

- session:

  In `el_drawer()`, deprecated: inside a module, wrap `id` in `ns()`, as
  for any Shiny input; a session given here namespaces `id` once more,
  with a warning. In `update_el_drawer()`, the Shiny session, the
  current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Details

Element Plus's own `el-drawer`. The body, the footer and a title of
markup may hold any Shiny UI and this package's components.

## Shiny inputs

|  |  |  |
|----|----|----|
| Input | Reported | Value |
| `input$<id>` | unasked | `TRUE` while it is open |
| `input$<id>_open` | `events = "open"` | Triggered before Drawer opening animation begins |
| `input$<id>_opened` | `events = "opened"` | Triggered after Drawer opening animation ended |
| `input$<id>_close` | `events = "close"` | Triggered before Drawer closing animation begins |
| `input$<id>_closed` | unasked | Triggered after Drawer closing animation ended |
| `input$<id>_open_auto_focus` | `events = "open_auto_focus"` | triggers after Drawer opens and content focused |
| `input$<id>_close_auto_focus` | `events = "close_auto_focus"` | triggers after Drawer closed and content focused |
| `input$<id>_resize_start` | `events = "resize_start"` | the size, in pixels |
| `input$<id>_resize` | `events = "resize"` | the size, in pixels |
| `input$<id>_resize_end` | `events = "resize_end"` | the size, in pixels |

The same list as `el_events("el_drawer")`, which says how an event's
arguments travel.

## Element methods

Callable with
[`call_el()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_el.md):
`handleClose()` closes it the way the user would, through `before_close`
(`closeDrawer()`, Element UI's name, too).

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `content`, `footer` (content drawn by R); `custom_class` (a class
on the panel, drawn by R).

## Updating from the server

Server-side update for `el_drawer()`: whether it shows, its title, its
size, the edge it slides from (`direction`), and how it behaves –
`modal`, `with_header`, `show_close`, `close_on_click_modal`,
`close_on_press_escape`, `lock_scroll`, and every other of Element's
props `el_drawer()` takes (`NA` for Element's default) – as Element's
props, reactive there.

`update_el_drawer()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
el_drawer("w1", title = "Settings", content = shiny::tags$p("Body"))
#> <div id="w1" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="w1_container" style="display: contents">
#>   <el-drawer v-bind="$optional(&#39;drawer&#39;)" v-model="visible" :title="title" @opened="elShown" @closed="svEmitClosed">
#>     <p>Body</p>
#>   </el-drawer>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"visible":false,"title":"Settings","direction":"rtl","size":"30%","modal":true,"withHeader":true,"showClose":true,"closeOnPressEscape":true,"appendToBody":false,"destroyOnClose":false,"beforeClose":null,"resizable":false,"modalPenetrable":false,"closeOnClickModal":true,"lockScroll":true,"modalClass":null,"headerClass":null,"bodyClass":null,"footerClass":null,"appendTo":null,"openDelay":null,"closeDelay":null,"zIndex":null,"headerAriaLevel":"2"},"methods":{"svEmitClosed":"function() { window.shinyVue.emit('w1', 'closed', arguments); }","elShown":"function() { if (window.jQuery) jQuery(document.body).trigger('shown'); }"}},"input":"visible","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"drawer":{"direction":"direction","size":"size","modal":"modal","with-header":"withHeader","show-close":"showClose","close-on-press-escape":"closeOnPressEscape","append-to-body":"appendToBody","destroy-on-close":"destroyOnClose","before-close":"beforeClose","resizable":"resizable","modal-penetrable":"modalPenetrable","close-on-click-modal":"closeOnClickModal","lock-scroll":"lockScroll","modal-class":"modalClass","header-class":"headerClass","body-class":"bodyClass","footer-class":"footerClass","append-to":"appendTo","open-delay":"openDelay","close-delay":"closeDelay","z-index":"zIndex","header-aria-level":"headerAriaLevel"}},"evals":["options.methods.svEmitClosed","options.methods.elShown"]}</script>
#> </div>

# Sliding up from the bottom, holding other components
el_drawer(
  "w2",
  title = "Filters",
  direction = "btt",
  size = "40%",
  content = shiny::tagList(el_input("q"), el_switch("live"))
)
#> <div id="w2" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="w2_container" style="display: contents">
#>   <el-drawer v-bind="$optional(&#39;drawer&#39;)" v-model="visible" :title="title" @opened="elShown" @closed="svEmitClosed">
#>     <shiny-vue-host of="q"></shiny-vue-host>
#>     <shiny-vue-host of="live"></shiny-vue-host>
#>   </el-drawer>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"visible":false,"title":"Filters","direction":"btt","size":"40%","modal":true,"withHeader":true,"showClose":true,"closeOnPressEscape":true,"appendToBody":false,"destroyOnClose":false,"beforeClose":null,"resizable":false,"modalPenetrable":false,"closeOnClickModal":true,"lockScroll":true,"modalClass":null,"headerClass":null,"bodyClass":null,"footerClass":null,"appendTo":null,"openDelay":null,"closeDelay":null,"zIndex":null,"headerAriaLevel":"2"},"methods":{"svEmitClosed":"function() { window.shinyVue.emit('w2', 'closed', arguments); }","elShown":"function() { if (window.jQuery) jQuery(document.body).trigger('shown'); }"}},"input":"visible","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"drawer":{"direction":"direction","size":"size","modal":"modal","with-header":"withHeader","show-close":"showClose","close-on-press-escape":"closeOnPressEscape","append-to-body":"appendToBody","destroy-on-close":"destroyOnClose","before-close":"beforeClose","resizable":"resizable","modal-penetrable":"modalPenetrable","close-on-click-modal":"closeOnClickModal","lock-scroll":"lockScroll","modal-class":"modalClass","header-class":"headerClass","body-class":"bodyClass","footer-class":"footerClass","append-to":"appendTo","open-delay":"openDelay","close-delay":"closeDelay","z-index":"zIndex","header-aria-level":"headerAriaLevel"}},"evals":["options.methods.svEmitClosed","options.methods.elShown"]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div id="q" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="q_container" style="display: contents">
#>   <el-input v-bind="$optional(&#39;input&#39;)" v-model="value" :type="type" :readonly="readonly" :clearable="clearable" :show-password="showPassword" :show-word-limit="showWordLimit" :autosize="autosize" :prefix-icon="prefixIcon" :suffix-icon="suffixIcon" @change="handleChange"></el-input>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":"","type":"text","readonly":false,"clearable":false,"showPassword":false,"showWordLimit":false,"autosize":false,"prefixIcon":null,"suffixIcon":null,"disabled":null,"size":null,"placeholder":null,"maxlength":null,"rows":null,"label":null,"autocomplete":null,"autofocus":null,"name":null,"form":null,"minlength":null,"max":null,"min":null,"step":null,"resize":null,"tabindex":null,"validateEvent":null,"ariaLabel":null,"clearIcon":null,"countGraphemes":null,"formatter":null,"inputStyle":null,"inputmode":null,"parser":null,"wordLimitPosition":null},"methods":{"handleChange":"function(value) { }"}},"input":"value","rate":{"policy":"debounce","delay":250},"type":null,"use":["shinyElement.plugin"],"optional":{"input":{"disabled":"disabled","size":"size","placeholder":"placeholder","maxlength":"maxlength","rows":"rows","label":"label","autocomplete":"autocomplete","autofocus":"autofocus","name":"name","form":"form","minlength":"minlength","max":"max","min":"min","step":"step","resize":"resize","tabindex":"tabindex","validate-event":"validateEvent","aria-label":"ariaLabel","clear-icon":"clearIcon","count-graphemes":"countGraphemes","formatter":"formatter","input-style":"inputStyle","inputmode":"inputmode","parser":"parser","word-limit-position":"wordLimitPosition"}},"evals":["options.methods.handleChange"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-input v-bind="$optional(&#39;input&#39;)" v-model="value" :type="type" :readonly="readonly" :clearable="clearable" :show-password="showPassword" :show-word-limit="showWordLimit" :autosize="autosize" :prefix-icon="prefixIcon" :suffix-icon="suffixIcon" @change="handleChange"></el-input></script>
#>     </div>
#>     <div id="live" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="live_container" style="display: contents">
#>   <el-switch v-bind="$optional(&#39;switch&#39;)" v-model="value" :active-text="activeText" :inactive-text="inactiveText" :style="{ &#39;--el-switch-on-color&#39;: activeColor || undefined, &#39;--el-switch-off-color&#39;: inactiveColor || undefined, &#39;--el-switch-border-color&#39;: borderColor || undefined }" :active-value="activeValue" :inactive-value="inactiveValue" @change="handleChange"></el-switch>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":false,"activeText":"","inactiveText":"","activeColor":"","inactiveColor":"","activeValue":true,"inactiveValue":false,"disabled":null,"width":null,"name":null,"validateEvent":null,"activeActionIcon":null,"activeIcon":null,"ariaLabel":null,"beforeChange":null,"borderColor":null,"inactiveActionIcon":null,"inactiveIcon":null,"inlinePrompt":null,"loading":null,"size":null,"tabindex":null},"methods":{"handleChange":"function(value) { }"}},"input":"value","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"switch":{"disabled":"disabled","width":"width","name":"name","validate-event":"validateEvent","active-action-icon":"activeActionIcon","active-icon":"activeIcon","aria-label":"ariaLabel","before-change":"beforeChange","border-color":"borderColor","inactive-action-icon":"inactiveActionIcon","inactive-icon":"inactiveIcon","inline-prompt":"inlinePrompt","loading":"loading","size":"size","tabindex":"tabindex"}},"evals":["options.methods.handleChange"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-switch v-bind="$optional(&#39;switch&#39;)" v-model="value" :active-text="activeText" :inactive-text="inactiveText" :style="{ &#39;--el-switch-on-color&#39;: activeColor || undefined, &#39;--el-switch-off-color&#39;: inactiveColor || undefined, &#39;--el-switch-border-color&#39;: borderColor || undefined }" :active-value="activeValue" :inactive-value="inactiveValue" @change="handleChange"></el-switch></script>
#>     </div>
#>   </div>
#> </div>
if (interactive()) {
  # inside a server function
  observeEvent(input$go, {
    update_el_drawer(session, "settings", visible = TRUE)
  })
}
```
