# Element Plus Steps Component

Element Plus Steps Component

## Usage

``` r
el_steps(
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
)

update_el_steps(
  session = shiny::getDefaultReactiveDomain(),
  id,
  active = NULL,
  process_status = NULL,
  finish_status = NULL,
  space = NULL,
  direction = NULL,
  align_center = NULL,
  simple = NULL
)
```

## Arguments

- id:

  Steps ID (auto-generated if NULL)

- ...:

  The children, as Element nests them, unnamed after the id – the steps,
  each an
  [`el_step()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_step.md)
  – or a list with `title`, `description`, `icon` and `status`. `title`,
  `description` and `icon` may be markup rather than text, which fills
  the step's slot of that name. One unnamed list of them works too, as a
  list built in code.

- steps:

  Deprecated in 0.4.0: the children as one list; give them in `...`.

- active:

  Current active step index (0-based)

- space:

  Step spacing (number or percentage string)

- direction:

  Display direction ("horizontal" or "vertical")

- process_status:

  Status of current step

- finish_status:

  Status of finished steps

- align_center:

  Center align title and description

- simple:

  Apply simple style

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

  In `el_steps()`, deprecated: inside a module, wrap `id` in `ns()`, as
  for any Shiny input; a session given here namespaces `id` once more,
  with a warning. In `update_el_steps()`, the Shiny session, the current
  one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Shiny inputs

|  |  |  |
|----|----|----|
| Input | Reported | Value |
| `input$<id>_change` | `events = "change"` | triggers when the active step changes |

The same list as `el_events("el_steps")`, which says how an event's
arguments travel.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `steps` (the steps, drawn by R); `width` (the mount point's
style).

## Updating from the server

`update_el_steps()` changes the component from the server.

Every other argument of `el_steps()` that can change once it is drawn is
an argument here too, under the same name. One left `NULL` stays as it
is; `NA` returns it to Element's default.

`update_el_steps()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
# Basic usage
el_steps(
  id = "my_steps",
  list(title = "Step 1"),
  list(title = "Step 2"),
  list(title = "Step 3")
)
#> <div id="my_steps" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="my_steps_container" style="display: contents">
#>   <el-steps v-bind="$optional(&#39;steps&#39;)" :active="active" :direction="direction" :process-status="processStatus" :finish-status="finishStatus" :align-center="alignCenter" :simple="simple">
#>     <el-step title="Step 1"></el-step>
#>     <el-step title="Step 2"></el-step>
#>     <el-step title="Step 3"></el-step>
#>   </el-steps>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"active":0,"direction":"horizontal","processStatus":"process","finishStatus":"finish","alignCenter":false,"simple":false,"space":null},"methods":[],"watch":{"active":"function(newVal) { }"}},"input":"active","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"steps":{"space":"space"}},"evals":["options.watch.active"]}</script>
#> </div>

# With descriptions and icons
el_steps(
  id = "my_steps",
  active = 1,
  finish_status = "success",
  list(
    title = "Step 1",
    description = "Complete registration",
    icon = "el-icon-edit"
  ),
  list(
    title = "Step 2",
    description = "Upload documents",
    icon = "el-icon-upload"
  ),
  list(title = "Step 3", description = "Finish", icon = "el-icon-picture")
)
#> <div id="my_steps" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="my_steps_container" style="display: contents">
#>   <el-steps v-bind="$optional(&#39;steps&#39;)" :active="active" :direction="direction" :process-status="processStatus" :finish-status="finishStatus" :align-center="alignCenter" :simple="simple">
#>     <el-step title="Step 1" description="Complete registration" icon="el-icon-edit"></el-step>
#>     <el-step title="Step 2" description="Upload documents" icon="el-icon-upload"></el-step>
#>     <el-step title="Step 3" description="Finish" icon="el-icon-picture"></el-step>
#>   </el-steps>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"active":1,"direction":"horizontal","processStatus":"process","finishStatus":"success","alignCenter":false,"simple":false,"space":null},"methods":[],"watch":{"active":"function(newVal) { }"}},"input":"active","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"steps":{"space":"space"}},"evals":["options.watch.active"]}</script>
#> </div>
if (interactive()) {
  # inside a server function
  observeEvent(input$go, {
    update_el_steps(session, "wizard", active = 2)
  })
}
```
