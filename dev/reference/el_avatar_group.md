# Element Plus Avatar Group

Avatars overlapping in a row, the overflow collapsed into a count.

## Usage

``` r
el_avatar_group(
  ...,
  id = NULL,
  size = NULL,
  shape = NULL,
  collapse_avatars = NULL,
  collapse_avatars_tooltip = NULL,
  max_collapse_avatars = NULL,
  effect = NULL,
  placement = NULL,
  popper_class = NULL,
  popper_style = NULL,
  collapse_class = NULL,
  collapse_style = NULL,
  width = NULL,
  slots = NULL,
  on = NULL
)

update_el_avatar_group(
  session = shiny::getDefaultReactiveDomain(),
  id,
  size = NULL,
  shape = NULL,
  collapse_avatars = NULL,
  collapse_avatars_tooltip = NULL,
  max_collapse_avatars = NULL,
  effect = NULL,
  placement = NULL,
  popper_class = NULL,
  popper_style = NULL,
  collapse_class = NULL,
  collapse_style = NULL
)
```

## Arguments

- ...:

  Its content: any Shiny UI. Components of this package are rendered
  there as its children, each keeping its own id and `update_el_*()`.

- id:

  Component ID. Auto-generated if `NULL`.

- size:

  Control the size of avatars in this avatar-group. Element Plus's
  `size` (number / 'large' \| 'default' \| 'small').

- shape:

  Control the shape of avatars in this avatar-group. Element Plus's
  `shape` ('circle' \| 'square').

- collapse_avatars:

  Whether to collapse avatars. Element Plus's `collapse-avatars`
  (boolean).

- collapse_avatars_tooltip:

  Whether show all collapsed avatars when mouse hover text of the
  collapse-avatar. To use this, `collapse-avatars` must be true. Element
  Plus's `collapse-avatars-tooltip` (boolean).

- max_collapse_avatars:

  The max avatars number to be shown. To use this, `collapse-avatars`
  must be true. Element Plus's `max-collapse-avatars` (number).

- effect:

  Tooltip theme, built-in theme: `dark` / `light`. Element Plus's
  `effect` ('dark' \| 'light' / string).

- placement:

  Placement of tooltip. Element Plus's `placement` (enum).

- popper_class:

  Custom class name for tooltip. Element Plus's `popper-class` (string).

- popper_style:

  Custom style for tooltip. Element Plus's `popper-style` (string /
  object).

- collapse_class:

  Custom class name for the collapse-avatar. Element Plus's
  `collapse-class` (string).

- collapse_style:

  Custom style for the collapse-avatar. Element Plus's `collapse-style`
  (string / object).

- width:

  Component width, as a CSS unit.

- slots:

  Named list of Element slot contents. A scoped slot is written with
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

  Shiny session; the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Shiny inputs

None: it reports nothing.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `width` (the mount point's style).

## Updating from the server

`update_el_avatar_group()` changes the component from the server: every
argument of `el_avatar_group()` that can change once it is drawn, under
the same name. One left `NULL` stays as it is; `NA` returns it to
Element's default.

`update_el_avatar_group()` is called for its side effect and returns
`NULL` invisibly.

## Examples

``` r
el_avatar_group(
  el_avatar(src = "https://example.com/a.png"),
  el_avatar("B"),
  collapse_avatars = TRUE
)
#> <div id="el_avatar_group_ddbc6abc-5e01-4344-a9e3-c3fc23b213bb" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="el_avatar_group_ddbc6abc-5e01-4344-a9e3-c3fc23b213bb_container" style="display: contents">
#>   <el-avatar-group v-bind="$optional(&#39;avatar-group&#39;)">
#>     <shiny-vue-host of="el_avatar_47bbf00e-1e19-4988-ac86-15a7f643b4d2"></shiny-vue-host>
#>     <shiny-vue-host of="B"></shiny-vue-host>
#>   </el-avatar-group>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"size":null,"shape":null,"collapseAvatars":true,"collapseAvatarsTooltip":null,"maxCollapseAvatars":null,"effect":null,"placement":null,"popperClass":null,"popperStyle":null,"collapseClass":null,"collapseStyle":null},"methods":[]},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"avatar-group":{"size":"size","shape":"shape","collapse-avatars":"collapseAvatars","collapse-avatars-tooltip":"collapseAvatarsTooltip","max-collapse-avatars":"maxCollapseAvatars","effect":"effect","placement":"placement","popper-class":"popperClass","popper-style":"popperStyle","collapse-class":"collapseClass","collapse-style":"collapseStyle"}},"generated":true,"evals":[]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div id="el_avatar_47bbf00e-1e19-4988-ac86-15a7f643b4d2" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="el_avatar_47bbf00e-1e19-4988-ac86-15a7f643b4d2_container" style="display: contents">
#>   <el-avatar v-bind="$optional(&#39;avatar&#39;)" @error="svEmitError">{{content}}</el-avatar>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"content":null,"src":"https://example.com/a.png","icon":null,"size":null,"shape":null,"fit":null,"srcSet":null,"alt":null},"methods":{"svEmitError":"function() { window.shinyVue.emit('el_avatar_47bbf00e-1e19-4988-ac86-15a7f643b4d2', 'error', arguments); }"}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"avatar":{"src":"src","icon":"icon","size":"size","shape":"shape","fit":"fit","src-set":"srcSet","alt":"alt"}},"generated":true,"evals":["options.methods.svEmitError"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-avatar v-bind="$optional(&#39;avatar&#39;)" @error="svEmitError">{{content}}</el-avatar></script>
#>     </div>
#>     <div id="B" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="B_container" style="display: contents">
#>   <el-avatar v-bind="$optional(&#39;avatar&#39;)" @error="svEmitError">{{content}}</el-avatar>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"content":null,"src":null,"icon":null,"size":null,"shape":null,"fit":null,"srcSet":null,"alt":null},"methods":{"svEmitError":"function() { window.shinyVue.emit('B', 'error', arguments); }"}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"avatar":{"src":"src","icon":"icon","size":"size","shape":"shape","fit":"fit","src-set":"srcSet","alt":"alt"}},"evals":["options.methods.svEmitError"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-avatar v-bind="$optional(&#39;avatar&#39;)" @error="svEmitError">{{content}}</el-avatar></script>
#>     </div>
#>   </div>
#> </div>
```
