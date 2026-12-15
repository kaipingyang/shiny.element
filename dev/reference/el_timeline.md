# Element Plus Timeline

A vertical sequence of events.

## Usage

``` r
el_timeline(
  id = NULL,
  ...,
  items = lifecycle::deprecated(),
  reverse = FALSE,
  html = FALSE,
  mode = NULL,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL
)

update_el_timeline(
  session = shiny::getDefaultReactiveDomain(),
  id,
  items = NULL,
  reverse = NULL,
  mode = NULL
)
```

## Arguments

- id:

  Timeline ID (auto-generated if NULL).

- ...:

  The children, as Element nests them, unnamed after the id – the
  entries, each an
  [`el_timeline_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_timeline_item.md)
  – or a list with the same fields: `content` and optionally
  `timestamp`, `type` (`"primary"`, `"success"`, `"warning"`, `"danger"`
  or `"info"`), `color`, `size` (`"normal"` or `"large"`),
  `hide_timestamp`, `icon` (an icon's name), `placement` (`"bottom"` or
  `"top"`, where the timestamp goes), `center` (centre the dot against
  the content) and `hollow` (draw the dot hollow). Or
  [`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
  of records with the entries' fields (`hideTimestamp` for
  `hide_timestamp`), followed in the browser. One unnamed list of them
  works too, as a list built in code.

- items:

  Deprecated in 0.4.0: the children as one list; give them in `...`.

- reverse:

  Show the entries newest first.

- html:

  Render each entry's `content` as HTML rather than text – a string of
  markup, or tags. Only use it with content you control: it goes through
  `v-html`, which does not escape anything.

- mode:

  Relative position of timeline and content. Element Plus's `mode`
  ('start' \| 'alternate' \| 'alternate-reverse' \| 'end').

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

  In `el_timeline()`, deprecated: inside a module, wrap `id` in `ns()`,
  as for any Shiny input; a session given here namespaces `id` once
  more, with a warning. In `update_el_timeline()`, the Shiny session,
  the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Details

Entries are rendered with `v-for` from a data field, so
`update_el_timeline()` can replace them – useful for a log that grows.
Content given as tags – `el_card(...)` – is drawn as markup in the
entry, and may hold this package's components: they are rendered there
as the timeline's children, with their own inputs and updates. A string
is text unless `html = TRUE`. Entries `update_el_timeline()` sends later
draw tags as HTML, with no components in them.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `html` (picks how entries are drawn); `width` (the mount point's
style). Given a binding, `items` takes Element's records,
`[{ value, label }]`, as it is; an R value is converted.

## Updating from the server

`update_el_timeline()` changes the component from the server.

Every other argument of `el_timeline()` that can change once it is drawn
is an argument here too, under the same name. One left `NULL` stays as
it is; `NA` returns it to Element's default.

`update_el_timeline()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
el_timeline(
  id = "log",
  list(content = "Order placed", timestamp = "2026-03-01", type = "primary"),
  list(
    content = "Order shipped",
    timestamp = "2026-03-02",
    type = "success",
    icon = "el-icon-check",
    size = "large"
  ),
  list(content = "Delivered", timestamp = "2026-03-04", color = "#0bbd87")
)
#> <div id="log" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="log_container" style="display: contents">
#>   <el-timeline v-bind="$optional(&#39;timeline&#39;)" :reverse="reverse">
#>     <el-timeline-item v-for="(item, index) in items" :key="index" :timestamp="item.timestamp" :type="item.type" :color="item.color" :size="item.size" :icon="item.icon" :placement="item.placement" :center="item.center" :hollow="item.hollow" :hide-timestamp="(item.hideTimestamp ?? item.hide_timestamp) ?? !item.timestamp"><span v-if="item.contentHtml" v-html="item.content"></span><template v-else>{{ item.content }}</template></el-timeline-item>
#>   </el-timeline>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"items":[{"content":"Order placed","timestamp":"2026-03-01","type":"primary"},{"content":"Order shipped","timestamp":"2026-03-02","type":"success","size":"large","icon":"el-icon-check"},{"content":"Delivered","timestamp":"2026-03-04","color":"#0bbd87"}],"reverse":false,"mode":null}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"timeline":{"mode":"mode"}},"evals":[]}</script>
#> </div>

# Newest first, timestamps above each entry
el_timeline(
  id = "log",
  reverse = TRUE,
  list(content = "Second", timestamp = "10:30", placement = "top"),
  list(content = "First", timestamp = "09:15", placement = "top")
)
#> <div id="log" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="log_container" style="display: contents">
#>   <el-timeline v-bind="$optional(&#39;timeline&#39;)" :reverse="reverse">
#>     <el-timeline-item v-for="(item, index) in items" :key="index" :timestamp="item.timestamp" :type="item.type" :color="item.color" :size="item.size" :icon="item.icon" :placement="item.placement" :center="item.center" :hollow="item.hollow" :hide-timestamp="(item.hideTimestamp ?? item.hide_timestamp) ?? !item.timestamp"><span v-if="item.contentHtml" v-html="item.content"></span><template v-else>{{ item.content }}</template></el-timeline-item>
#>   </el-timeline>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"items":[{"content":"Second","timestamp":"10:30","placement":"top"},{"content":"First","timestamp":"09:15","placement":"top"}],"reverse":true,"mode":null}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"timeline":{"mode":"mode"}},"evals":[]}</script>
#> </div>
if (interactive()) {
  # Append an entry to a growing log
  observeEvent(input$refresh, {
    log_entries(c(
      log_entries(),
      list(list(content = "Refreshed", timestamp = format(Sys.time(), "%H:%M")))
    ))
    update_el_timeline(session, "log", items = log_entries())
  })
}
```
