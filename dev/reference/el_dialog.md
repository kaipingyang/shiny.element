# Element Plus Dialog

A modal dialog.

## Usage

``` r
el_dialog(
  id = NULL,
  title = "",
  content = NULL,
  footer = NULL,
  visible = FALSE,
  width = "50%",
  top = "15vh",
  fullscreen = FALSE,
  modal = TRUE,
  close_on_click_modal = TRUE,
  close_on_press_escape = TRUE,
  show_close = TRUE,
  center = FALSE,
  lock_scroll = TRUE,
  custom_class = NULL,
  append_to_body = FALSE,
  destroy_on_close = FALSE,
  before_close = NULL,
  modal_penetrable = FALSE,
  close_icon = NULL,
  align_center = NULL,
  draggable = NULL,
  overflow = NULL,
  modal_class = NULL,
  header_class = NULL,
  body_class = NULL,
  footer_class = NULL,
  append_to = NULL,
  open_delay = NULL,
  close_delay = NULL,
  z_index = NULL,
  header_aria_level = "2",
  transition = NULL,
  events = NULL,
  session = NULL
)

update_el_dialog(
  session = shiny::getDefaultReactiveDomain(),
  id,
  visible = NULL,
  title = NULL,
  width = NULL,
  top = NULL,
  fullscreen = NULL,
  modal = NULL,
  close_on_click_modal = NULL,
  close_on_press_escape = NULL,
  show_close = NULL,
  center = NULL,
  lock_scroll = NULL,
  draggable = NULL,
  overflow = NULL,
  align_center = NULL,
  append_to_body = NULL,
  destroy_on_close = NULL,
  before_close = NULL,
  modal_penetrable = NULL,
  close_icon = NULL,
  modal_class = NULL,
  header_class = NULL,
  body_class = NULL,
  footer_class = NULL,
  append_to = NULL,
  open_delay = NULL,
  close_delay = NULL,
  z_index = NULL,
  header_aria_level = NULL,
  transition = NULL
)
```

## Arguments

- id:

  Dialog ID. Auto-generated UUID if `NULL`.

- title:

  Header text. `""` renders the header bar without a title.

- content:

  Dialog body. Any tag or tagList, including this package's own
  components.

- footer:

  Footer content, usually buttons. `NULL` for none.

- visible:

  Whether it starts open: Element Plus's `model-value`.

- width:

  Dialog width, e.g. `"50%"` or `"600px"`.

- top:

  Distance from the top of the viewport. Ignored when
  `fullscreen = TRUE` or `align_center = TRUE`.

- fullscreen:

  Fill the viewport.

- modal:

  Show the backdrop.

- close_on_click_modal:

  Close when the backdrop is clicked.

- close_on_press_escape:

  Close on Escape.

- show_close:

  Show the close button in the header.

- center:

  Centre the header and footer.

- lock_scroll:

  Whether the page stops scrolling while it is open.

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

- modal_penetrable:

  Let clicks through the backdrop to the page beneath, when
  `modal = FALSE`.

- close_icon:

  The close button's icon, by name. Default `"Close"`.

- align_center:

  Centre the dialog in the viewport, vertically too.

- draggable:

  Let the dialog be dragged by its header.

- overflow:

  With `draggable`, let it be dragged past the viewport. `align_center`,
  `draggable` and `overflow` left `NULL` are off, or a config provider's
  [el_config_provider(dialog
  =)](https://kaipingyang.github.io/shiny.element/dev/reference/el_config_provider.md).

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

- transition:

  The name of the transition it plays, instead of Element's
  `"dialog-fade"`.

- events:

  Element's events to report besides those reported unasked, by name:
  `events = "node_drop"` reports `input$<id>_node_drop`. The component's
  are listed under "Shiny inputs", and by
  [`el_events()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_events.md);
  a name it does not have is an error.

- session:

  In `el_dialog()`, deprecated: inside a module, wrap `id` in `ns()`, as
  for any Shiny input; a session given here namespaces `id` once more,
  with a warning. In `update_el_dialog()`, the Shiny session, the
  current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Details

Element Plus's own `el-dialog`. The body, the footer and a title of
markup may hold any Shiny UI and this package's components.

## Shiny inputs

|  |  |  |
|----|----|----|
| Input | Reported | Value |
| `input$<id>` | unasked | `TRUE` while it is open |
| `input$<id>_open` | `events = "open"` | triggers when the Dialog opens |
| `input$<id>_opened` | `events = "opened"` | triggers when the Dialog opening animation ends |
| `input$<id>_close` | `events = "close"` | triggers when the Dialog closes |
| `input$<id>_closed` | unasked | triggers when the Dialog closing animation ends |
| `input$<id>_open_auto_focus` | `events = "open_auto_focus"` | triggers after Dialog opens and content focused |
| `input$<id>_close_auto_focus` | `events = "close_auto_focus"` | triggers after Dialog closed and content focused |

The same list as `el_events("el_dialog")`, which says how an event's
arguments travel.

## Element methods

Callable with
[`call_el()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_el.md):
`resetPosition()` puts a dragged dialog back.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `content`, `footer` (content drawn by R); `custom_class` (a class
on the panel, drawn by R).

## Updating from the server

Server-side update for `el_dialog()`: whether it shows, its title and
width, and how it looks and behaves – `top`, `fullscreen`, `modal`,
`close_on_click_modal`, `close_on_press_escape`, `show_close`, `center`,
`lock_scroll`, `draggable`, `overflow`, `align_center`, and every other
of Element's props `el_dialog()` takes (`NA` for Element's default) – as
Element's props, reactive there.

`update_el_dialog()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
el_dialog(
  "d1",
  title = "Confirm",
  content = shiny::tags$p("Are you sure?"),
  footer = el_button("ok", "OK", type = "primary")
)
#> <div id="d1" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="d1_container" style="display: contents">
#>   <el-dialog v-bind="$optional(&#39;dialog&#39;)" v-model="visible" :title="title" @opened="elShown" @closed="svEmitClosed">
#>     <p>Are you sure?</p>
#>     <template v-slot:footer>
#>       <shiny-vue-host of="ok"></shiny-vue-host>
#>     </template>
#>   </el-dialog>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"visible":false,"title":"Confirm","width":"50%","top":"15vh","fullscreen":false,"modal":true,"closeOnClickModal":true,"closeOnPressEscape":true,"showClose":true,"center":false,"lockScroll":true,"appendToBody":false,"destroyOnClose":false,"beforeClose":null,"modalPenetrable":false,"closeIcon":null,"alignCenter":null,"draggable":null,"overflow":null,"modalClass":null,"headerClass":null,"bodyClass":null,"footerClass":null,"appendTo":null,"openDelay":null,"closeDelay":null,"zIndex":null,"headerAriaLevel":"2","transition":null},"methods":{"svEmitClosed":"function() { window.shinyVue.emit('d1', 'closed', arguments); }","elShown":"function() { if (window.jQuery) jQuery(document.body).trigger('shown'); }"}},"input":"visible","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"dialog":{"width":"width","top":"top","fullscreen":"fullscreen","modal":"modal","close-on-click-modal":"closeOnClickModal","close-on-press-escape":"closeOnPressEscape","show-close":"showClose","center":"center","lock-scroll":"lockScroll","append-to-body":"appendToBody","destroy-on-close":"destroyOnClose","before-close":"beforeClose","modal-penetrable":"modalPenetrable","close-icon":"closeIcon","align-center":"alignCenter","draggable":"draggable","overflow":"overflow","modal-class":"modalClass","header-class":"headerClass","body-class":"bodyClass","footer-class":"footerClass","append-to":"appendTo","open-delay":"openDelay","close-delay":"closeDelay","z-index":"zIndex","header-aria-level":"headerAriaLevel","transition":"transition"}},"evals":["options.methods.svEmitClosed","options.methods.elShown"]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div id="ok" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="ok_container" style="display: contents">
#>   <el-button v-bind="$optional(&#39;button&#39;)" :circle="circle" :loading="loading" :native-type="native_type" @click="handleClick">{{label}}</el-button>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"label":"OK","circle":false,"loading":false,"native_type":"button","count":0,"state":"ready","disabled":null,"size":null,"icon":null,"autofocus":false,"type":"primary","plain":null,"round":null,"autoInsertSpace":null,"bg":null,"color":null,"dark":null,"dashed":null,"link":null,"loadingIcon":null,"tag":null,"text":null},"methods":{"handleClick":"function() { if (this.disabled || this.loading || this.state === 'busy') return; this.count++; }"}},"input":"count","rate":null,"type":"shiny.action","use":["shinyElement.plugin"],"optional":{"button":{"disabled":"disabled","size":"size","icon":"icon","autofocus":"autofocus","type":"type","plain":"plain","round":"round","auto-insert-space":"autoInsertSpace","bg":"bg","color":"color","dark":"dark","dashed":"dashed","link":"link","loading-icon":"loadingIcon","tag":"tag","text":"text"}},"evals":["options.methods.handleClick"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-button v-bind="$optional(&#39;button&#39;)" :circle="circle" :loading="loading" :native-type="native_type" @click="handleClick">{{label}}</el-button></script>
#>     </div>
#>   </div>
#> </div>

# The body can hold other components
el_dialog(
  "d2",
  title = "Filters",
  draggable = TRUE,
  content = shiny::tagList(el_input("q"), el_switch("live"))
)
#> <div id="d2" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="d2_container" style="display: contents">
#>   <el-dialog v-bind="$optional(&#39;dialog&#39;)" v-model="visible" :title="title" @opened="elShown" @closed="svEmitClosed">
#>     <shiny-vue-host of="q"></shiny-vue-host>
#>     <shiny-vue-host of="live"></shiny-vue-host>
#>   </el-dialog>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"visible":false,"title":"Filters","width":"50%","top":"15vh","fullscreen":false,"modal":true,"closeOnClickModal":true,"closeOnPressEscape":true,"showClose":true,"center":false,"lockScroll":true,"appendToBody":false,"destroyOnClose":false,"beforeClose":null,"modalPenetrable":false,"closeIcon":null,"alignCenter":null,"draggable":true,"overflow":null,"modalClass":null,"headerClass":null,"bodyClass":null,"footerClass":null,"appendTo":null,"openDelay":null,"closeDelay":null,"zIndex":null,"headerAriaLevel":"2","transition":null},"methods":{"svEmitClosed":"function() { window.shinyVue.emit('d2', 'closed', arguments); }","elShown":"function() { if (window.jQuery) jQuery(document.body).trigger('shown'); }"}},"input":"visible","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"dialog":{"width":"width","top":"top","fullscreen":"fullscreen","modal":"modal","close-on-click-modal":"closeOnClickModal","close-on-press-escape":"closeOnPressEscape","show-close":"showClose","center":"center","lock-scroll":"lockScroll","append-to-body":"appendToBody","destroy-on-close":"destroyOnClose","before-close":"beforeClose","modal-penetrable":"modalPenetrable","close-icon":"closeIcon","align-center":"alignCenter","draggable":"draggable","overflow":"overflow","modal-class":"modalClass","header-class":"headerClass","body-class":"bodyClass","footer-class":"footerClass","append-to":"appendTo","open-delay":"openDelay","close-delay":"closeDelay","z-index":"zIndex","header-aria-level":"headerAriaLevel","transition":"transition"}},"evals":["options.methods.svEmitClosed","options.methods.elShown"]}</script>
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
    update_el_dialog(session, "confirm", visible = TRUE)
  })
}
```
