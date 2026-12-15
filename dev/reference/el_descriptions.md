# Element Plus Descriptions

A read-only grid of labelled values – the detail view of a record.

## Usage

``` r
el_descriptions(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  title = NULL,
  extra = NULL,
  column = NULL,
  direction = NULL,
  border = NULL,
  size = NULL,
  label_width = NULL,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL
)

update_el_descriptions(
  session = shiny::getDefaultReactiveDomain(),
  id,
  title = NULL,
  extra = NULL,
  column = NULL,
  direction = NULL,
  border = NULL,
  size = NULL,
  label_width = NULL
)
```

## Arguments

- id:

  Component ID. Auto-generated if `NULL`.

- ...:

  The children, as Element nests them, unnamed after the id – the
  fields, each an
  [`el_descriptions_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_descriptions_item.md)
  – or a `list(label =, content =)` – or a named list or vector whose
  names are the labels. `content` may be any Shiny UI, a shiny.element
  component included, rendered there as a component of its own. An item
  may also carry Element Plus's item props: `span`, `rowspan`, `width`,
  `min_width`, `label_width`, `align`, `label_align`, `class_name` and
  `label_class_name`. A `label` that is markup rather than text fills
  the item's label slot. One unnamed list of them works too, as a list
  built in code.

- items:

  Deprecated in 0.4.0: the children as one list; give them in `...`.

- title:

  Heading above the grid.

- extra:

  Text at the heading's right end. For something interactive, use
  `slots = list(extra = ...)`.

- column:

  Items per row. Default `3`.

- direction:

  `"horizontal"` (default) puts each label beside its value;
  `"vertical"` puts it above.

- border:

  Whether to draw cell borders.

- size:

  Size: `"large"`, `"default"` or `"small"`; `NULL` follows the form or
  the page.

- label_width:

  Label width of every column. Element Plus's `label-width` (string /
  number).

- width:

  Component width, as a CSS unit.

- slots:

  Named list of Element slot contents: `title`, `extra`.

- on:

  Handlers of your own, for an event not reported or to send something
  else: a named list of
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  functions, one per event – Element's, or a DOM event with Vue's
  modifiers (`"keyup.enter"`). Each is called with `report` and the
  event's arguments; `report(name, value)` sets `input$<id>_<name>`. See
  [`el_widget()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_widget.md).

- session:

  In `el_descriptions()`, deprecated: inside a module, wrap `id` in
  `ns()`, as for any Shiny input; a session given here namespaces `id`
  once more, with a warning. In `update_el_descriptions()`, the Shiny
  session, the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `width` (the mount point's style).

## Updating from the server

Server-side update for `el_descriptions()`. The items themselves are
markup, so replace them by re-rendering; this changes the settings
around them.

`update_el_descriptions()` is called for its side effect and returns
`NULL` invisibly.

## Examples

``` r
el_descriptions(
  "user",
  title = "Account",
  border = TRUE,
  list(label = "Name", content = "Ada Lovelace"),
  list(label = "Plan", content = el_tag("plan", "Pro", type = "success")),
  list(label = "Address", content = "12 St James's Square, London", span = 2)
)
#> <div id="user" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="user_container" style="display: contents">
#>   <el-descriptions v-bind="$optional(&#39;descriptions&#39;)">
#>     <el-descriptions-item label="Name">Ada Lovelace</el-descriptions-item>
#>     <el-descriptions-item label="Plan">
#>       <shiny-vue-host of="plan"></shiny-vue-host>
#>     </el-descriptions-item>
#>     <el-descriptions-item label="Address" :span="2">12 St James's Square, London</el-descriptions-item>
#>   </el-descriptions>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"title":"Account","extra":null,"column":null,"direction":null,"border":true,"size":null,"labelWidth":null}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"descriptions":{"title":"title","extra":"extra","column":"column","direction":"direction","border":"border","size":"size","label-width":"labelWidth"}},"renamed":{"dTitle":"title","dExtra":"extra","dColumn":"column","dDirection":"direction","dBorder":"border","dSize":"size","dLabelWidth":"labelWidth"},"evals":[]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div id="plan" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="plan_container" style="display: contents">
#>   <el-tag v-bind="$optional(&#39;tag&#39;)" :type="type" :closable="closable" :effect="effect" :hit="hit" :disable-transitions="disableTransitions" @click="handleClick" @close="handleClose">{{label}}</el-tag>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"label":"Pro","type":"success","closable":false,"effect":"light","hit":false,"disableTransitions":false,"count":0,"size":null,"color":null,"round":null},"methods":{"handleClick":"function() { this.count++; }","handleClose":"function() { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('plan_close', 1, {priority: 'event'}); }"}},"input":"count","rate":null,"type":"shiny.action","use":["shinyElement.plugin"],"optional":{"tag":{"size":"size","color":"color","round":"round"}},"evals":["options.methods.handleClick","options.methods.handleClose"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-tag v-bind="$optional(&#39;tag&#39;)" :type="type" :closable="closable" :effect="effect" :hit="hit" :disable-transitions="disableTransitions" @click="handleClick" @close="handleClose">{{label}}</el-tag></script>
#>     </div>
#>   </div>
#> </div>

# The quick form: names are labels
el_descriptions("car", as.list(mtcars[1, 1:6]))
#> <div id="car" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="car_container" style="display: contents">
#>   <el-descriptions v-bind="$optional(&#39;descriptions&#39;)">
#>     <el-descriptions-item label="mpg">21</el-descriptions-item>
#>     <el-descriptions-item label="cyl">6</el-descriptions-item>
#>     <el-descriptions-item label="disp">160</el-descriptions-item>
#>     <el-descriptions-item label="hp">110</el-descriptions-item>
#>     <el-descriptions-item label="drat">3.9</el-descriptions-item>
#>     <el-descriptions-item label="wt">2.62</el-descriptions-item>
#>   </el-descriptions>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"title":null,"extra":null,"column":null,"direction":null,"border":null,"size":null,"labelWidth":null}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"descriptions":{"title":"title","extra":"extra","column":"column","direction":"direction","border":"border","size":"size","label-width":"labelWidth"}},"renamed":{"dTitle":"title","dExtra":"extra","dColumn":"column","dDirection":"direction","dBorder":"border","dSize":"size","dLabelWidth":"labelWidth"},"evals":[]}</script>
#> </div>
if (interactive()) {
  # inside a server function
  observeEvent(input$narrow, {
    update_el_descriptions(session, "user", column = 1)
  })
}
```
