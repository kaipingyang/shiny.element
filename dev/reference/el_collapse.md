# Element Plus Collapse / Accordion

Collapsible panels. Several can be open at once unless
`accordion = TRUE`.

## Usage

``` r
el_collapse(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  value = character(0),
  accordion = FALSE,
  expand_icon_position = "right",
  before_collapse = NULL,
  session = NULL
)

update_el_collapse(
  session = shiny::getDefaultReactiveDomain(),
  id,
  value = NULL,
  accordion = NULL,
  expand_icon_position = NULL,
  before_collapse = NULL
)
```

## Arguments

- id:

  Collapse ID. Auto-generated UUID if `NULL`.

- ...:

  The children, as Element nests them, unnamed after the id – the
  panels, each an
  [`el_collapse_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_collapse_item.md)
  – or a named list with the same fields:

  name

  :   Unique panel identifier (string). Required.

  title

  :   Panel header text. Required.

  content

  :   Panel body. Any tag or tagList, including this package's own
      components.

  disabled

  :   Whether the header is disabled. Default `FALSE`.

  icon

  :   The expand icon, by name (default `"ArrowRight"`), or a tag.

  One unnamed list of them works too, as a list built in code.

- items:

  Deprecated in 0.4.0: the children as one list; give them in `...`.

- value:

  Character vector of initially open panel names. In accordion mode only
  the first is used.

- accordion:

  Single-open accordion mode. Default `FALSE`.

- expand_icon_position:

  Where each header's icon sits: `"right"` (the default) or `"left"`.

- before_collapse:

  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  function `function(name)`, run before a panel opens or closes: return
  `false`, or a promise that resolves to `false`, to keep it as it is.

- session:

  In `el_collapse()`, deprecated: inside a module, wrap `id` in `ns()`,
  as for any Shiny input; a session given here namespaces `id` once
  more, with a warning. In `update_el_collapse()`, the Shiny session,
  the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Details

Element Plus's own `el-collapse`. A panel may hold any Shiny UI and this
package's components, rendered there as the collapse's children; a
closed panel is hidden, not removed, so what it holds keeps its state.

## Shiny inputs

|              |          |                              |
|--------------|----------|------------------------------|
| Input        | Reported | Value                        |
| `input$<id>` | unasked  | the names of the open panels |

The same list as `el_events("el_collapse")`, which says how an event's
arguments travel.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `items` (the panels, drawn by R).

## Updating from the server

Server-side update for `el_collapse()`: the open panels, `accordion`,
`expand_icon_position` and `before_collapse` (`NA` for none).

`update_el_collapse()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
el_collapse(
  "col1",
  list(name = "p1", title = "Panel 1", content = shiny::tags$p("Content 1")),
  list(name = "p2", title = "Panel 2", content = shiny::tags$p("Content 2")),
  value = "p1"
)
#> <div id="col1" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="col1_container" style="display: contents">
#>   <el-collapse v-bind="$optional(&#39;collapse&#39;)" v-model="value" :accordion="accordion" :expand-icon-position="expandIconPosition" @change="handleChange">
#>     <el-collapse-item name="p1" title="Panel 1">
#>       <p>Content 1</p>
#>     </el-collapse-item>
#>     <el-collapse-item name="p2" title="Panel 2">
#>       <p>Content 2</p>
#>     </el-collapse-item>
#>   </el-collapse>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":["p1"],"accordion":false,"expandIconPosition":"right","beforeCollapse":null},"methods":{"handleChange":"function() { var el = this.$el; this.$nextTick(function() { if (window.jQuery && el) jQuery(el).trigger('shown'); }); }"}},"input":"value","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"collapse":{"before-collapse":"beforeCollapse"}},"evals":["options.methods.handleChange"]}</script>
#> </div>

# A panel can hold other components
el_collapse(
  "col2",
  list(
    name = "f",
    title = "Filters",
    content = shiny::tagList(el_input("q"), el_switch("live"))
  )
)
#> <div id="col2" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="col2_container" style="display: contents">
#>   <el-collapse v-bind="$optional(&#39;collapse&#39;)" v-model="value" :accordion="accordion" :expand-icon-position="expandIconPosition" @change="handleChange">
#>     <el-collapse-item name="f" title="Filters">
#>       <shiny-vue-host of="q"></shiny-vue-host>
#>       <shiny-vue-host of="live"></shiny-vue-host>
#>     </el-collapse-item>
#>   </el-collapse>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":[],"accordion":false,"expandIconPosition":"right","beforeCollapse":null},"methods":{"handleChange":"function() { var el = this.$el; this.$nextTick(function() { if (window.jQuery && el) jQuery(el).trigger('shown'); }); }"}},"input":"value","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"collapse":{"before-collapse":"beforeCollapse"}},"evals":["options.methods.handleChange"]}</script>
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
    update_el_collapse(session, "panels", value = "filters")
  })
}
```
