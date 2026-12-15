# Element Plus Breadcrumb

A trail of links showing where a page sits.

## Usage

``` r
el_breadcrumb(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  separator = NULL,
  separator_icon = NULL,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL
)

update_el_breadcrumb(
  session = shiny::getDefaultReactiveDomain(),
  id,
  items = NULL,
  separator = NULL,
  separator_icon = NULL
)
```

## Arguments

- id:

  Breadcrumb ID. Auto-generated if `NULL`.

- ...:

  The children, as Element nests them, unnamed after the id – the trail,
  a list of
  [`el_breadcrumb_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_breadcrumb_item.md)s
  – or of `list(label =, to =)`. `to` is optional and makes that step a
  link to a route of the page's
  [`vue_router()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_router.md),
  which the page needs; the last step is usually plain text. One unnamed
  list of them works too, as a list built in code.

- items:

  Deprecated in 0.4.0: the children as one list; give them in `...`.

- separator:

  Separator character. Default `"/"`.

- separator_icon:

  Icon component of icon separator. Element Plus's `separator-icon`
  (string / Component). An icon's name, such as `"Search"`.

- width:

  Component width, as a CSS unit.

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

  In `el_breadcrumb()`, deprecated: inside a module, wrap `id` in
  `ns()`, as for any Shiny input; a session given here namespaces `id`
  once more, with a warning. In `update_el_breadcrumb()`, the Shiny
  session, the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Shiny inputs

|              |          |                                      |
|--------------|----------|--------------------------------------|
| Input        | Reported | Value                                |
| `input$<id>` | unasked  | the `label` of the step last clicked |

The same list as `el_events("el_breadcrumb")`, which says how an event's
arguments travel.

Steps without a `to` are reported too, so a breadcrumb can drive
navigation inside a Shiny app without any routing.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `width` (the mount point's style).

## Updating from the server

Server-side update for `el_breadcrumb()`.

Every other argument of `el_breadcrumb()` that can change once it is
drawn is an argument here too, under the same name. One left `NULL`
stays as it is; `NA` returns it to Element's default.

`update_el_breadcrumb()` is called for its side effect and returns
`NULL` invisibly.

## Examples

``` r
el_breadcrumb(
  "trail",
  list(label = "Home"),
  list(label = "Reports"),
  list(label = "March")
)
#> <div id="trail" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="trail_container" style="display: contents">
#>   <el-breadcrumb v-bind="$optional(&#39;breadcrumb&#39;)">
#>     <el-breadcrumb-item v-for="(item, index) in items" :key="index" :to="item.to" :replace="item.replace" @click="handleClick(item)">{{item.label}}</el-breadcrumb-item>
#>   </el-breadcrumb>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"items":[{"label":"Home"},{"label":"Reports"},{"label":"March"}],"separator":null,"separatorIcon":null},"methods":{"handleClick":"function(item) { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('trail', item.label, {priority: 'event'}); }"}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"breadcrumb":{"separator":"separator","separator-icon":"separatorIcon"}},"evals":["options.methods.handleClick"]}</script>
#> </div>

# An arrow instead of a slash
el_breadcrumb(
  "trail",
  list(label = "Home"),
  list(label = "Detail"),
  separator_icon = "ArrowRight"
)
#> <div id="trail" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="trail_container" style="display: contents">
#>   <el-breadcrumb v-bind="$optional(&#39;breadcrumb&#39;)">
#>     <el-breadcrumb-item v-for="(item, index) in items" :key="index" :to="item.to" :replace="item.replace" @click="handleClick(item)">{{item.label}}</el-breadcrumb-item>
#>   </el-breadcrumb>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"items":[{"label":"Home"},{"label":"Detail"}],"separator":null,"separatorIcon":"ArrowRight"},"methods":{"handleClick":"function(item) { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('trail', item.label, {priority: 'event'}); }"}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"breadcrumb":{"separator":"separator","separator-icon":"separatorIcon"}},"evals":["options.methods.handleClick"]}</script>
#> </div>
if (interactive()) {
  # inside a server function
  observeEvent(input$open_detail, {
    update_el_breadcrumb(
      session,
      "trail",
      items = list(
        list(label = "Home"),
        list(label = "Detail")
      )
    )
  })
}
```
