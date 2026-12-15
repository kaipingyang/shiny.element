# Element Plus Splitter

Panels side by side, or one above the other, resized by dragging the
bars between them. Give it
[`el_splitter_panel()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_splitter_panel.md)s.

## Usage

``` r
el_splitter(
  ...,
  id = NULL,
  layout = NULL,
  lazy = NULL,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL
)

update_el_splitter(
  session = shiny::getDefaultReactiveDomain(),
  id,
  layout = NULL,
  lazy = NULL
)
```

## Arguments

- ...:

  Its content: any Shiny UI. Components of this package are rendered
  there as its children, each keeping its own id and `update_el_*()`.

- id:

  Component ID. Auto-generated if `NULL`.

- layout:

  Layout direction of the splitter. Element Plus's `layout`
  ('horizontal' \| 'vertical').

- lazy:

  Whether to enable lazy mode. Element Plus's `lazy` (boolean).

- width:

  Component width, as a CSS unit.

- slots:

  Named list of Element slot contents. A scoped slot is written with
  [`template()`](https://kaipingyang.github.io/shiny.element/dev/reference/template.md).

- events:

  Element's events to report besides those reported unasked, by name:
  `events = "node_drop"` reports `input$<id>_node_drop`. The component's
  are listed under "Shiny inputs", and by
  [`el_events()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_events.md);
  a name it does not have is an error.

- on:

  Handlers of your own, for an event not reported or to send something
  else: a named list of
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  functions, one per event – Element's, or a DOM event with Vue's
  modifiers (`"keyup.enter"`). Each is called with `report` and the
  event's arguments; `report(name, value)` sets `input$<id>_<name>`. See
  [`el_widget()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_widget.md).

- session:

  Shiny session; the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Shiny inputs

|  |  |  |
|----|----|----|
| Input | Reported | Value |
| `input$<id>_resize_start` | `events = "resize_start"` | Triggered when starting to resize a panel, index is the drag bar index |
| `input$<id>_resize` | `events = "resize"` | the sizes, at most every 200 ms |
| `input$<id>_resize_end` | unasked | Triggered when panel resizing ends, index is the drag bar index |
| `input$<id>_collapse` | unasked | Triggered when a panel is collapsed, index is the drag bar index |

The same list as `el_events("el_splitter")`, which says how an event's
arguments travel.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `width` (the mount point's style).

## Updating from the server

`update_el_splitter()` changes the component from the server: every
argument of `el_splitter()` that can change once it is drawn, under the
same name. One left `NULL` stays as it is; `NA` returns it to Element's
default.

`update_el_splitter()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
el_splitter(el_splitter_panel("Left", size = "30%"), el_splitter_panel("Right"))
#> <div id="el_splitter_c3f8d7ee-9a34-4db5-b4c4-5f0b1c486231" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="el_splitter_c3f8d7ee-9a34-4db5-b4c4-5f0b1c486231_container" style="display: contents">
#>   <el-splitter v-bind="$optional(&#39;splitter&#39;)" @resize-end="svEmitResizeEnd" @collapse="svEmitCollapse">
#>     <shiny-vue-host of="el_splitter_panel_15f5e522-60fe-4997-ad84-43ba27afd914"></shiny-vue-host>
#>     <shiny-vue-host of="el_splitter_panel_9575a2e6-2992-48e7-9676-12899d4565ef"></shiny-vue-host>
#>   </el-splitter>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"layout":null,"lazy":null},"methods":{"svEmitResizeEnd":"function() { window.shinyVue.emit('el_splitter_c3f8d7ee-9a34-4db5-b4c4-5f0b1c486231', 'resize_end', arguments); }","svEmitCollapse":"function() { window.shinyVue.emit('el_splitter_c3f8d7ee-9a34-4db5-b4c4-5f0b1c486231', 'collapse', arguments); }"}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"splitter":{"layout":"layout","lazy":"lazy"}},"generated":true,"evals":["options.methods.svEmitResizeEnd","options.methods.svEmitCollapse"]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div id="el_splitter_panel_15f5e522-60fe-4997-ad84-43ba27afd914" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="el_splitter_panel_15f5e522-60fe-4997-ad84-43ba27afd914_container" style="display: contents">
#>   <el-splitter-panel v-bind="$optional(&#39;splitter-panel&#39;)">Left</el-splitter-panel>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"size":"30%","min":null,"max":null,"resizable":null,"collapsible":null},"methods":[]},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"splitter-panel":{"size":"size","min":"min","max":"max","resizable":"resizable","collapsible":"collapsible"}},"generated":true,"evals":[]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-splitter-panel v-bind="$optional(&#39;splitter-panel&#39;)">Left</el-splitter-panel></script>
#>     </div>
#>     <div id="el_splitter_panel_9575a2e6-2992-48e7-9676-12899d4565ef" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="el_splitter_panel_9575a2e6-2992-48e7-9676-12899d4565ef_container" style="display: contents">
#>   <el-splitter-panel v-bind="$optional(&#39;splitter-panel&#39;)">Right</el-splitter-panel>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"size":null,"min":null,"max":null,"resizable":null,"collapsible":null},"methods":[]},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"splitter-panel":{"size":"size","min":"min","max":"max","resizable":"resizable","collapsible":"collapsible"}},"generated":true,"evals":[]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-splitter-panel v-bind="$optional(&#39;splitter-panel&#39;)">Right</el-splitter-panel></script>
#>     </div>
#>   </div>
#> </div>
```
