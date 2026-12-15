# A Vue component, as Shiny UI

`vue_app()` writes a Vue 3 component in R and places it on the page: the
arguments are Vue's own options, under Vue's own names, and the browser
mounts it as `Vue.createApp()` would – in the page's one root app's
context, so the page's plugins, stores and router reach it, and a
component placed in another is its child. Three things are added, as
Shiny needs them: `id`, where it goes and what the server calls it;
`input`, the field that is `input$<id>`; and `dependencies`. `use` is
Vue's `app.use()`.

## Usage

``` r
vue_app(
  id,
  template,
  data = list(),
  methods = NULL,
  computed = NULL,
  watch = NULL,
  emits = NULL,
  setup = NULL,
  components = NULL,
  ...,
  input = NULL,
  type = NULL,
  rate = NULL,
  outputs = NULL,
  use = NULL,
  dependencies = NULL,
  events = NULL,
  on = NULL,
  ns = NULL
)
```

## Arguments

- id:

  The component's id: `input$<id>`, and what
  [`update_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/update_vue.md)
  and
  [`call_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_vue.md)
  name. Inside a module, `ns("id")`.

- template:

  The template: htmltools tags, or a string.

- data:

  Named list: the initial state. A data.frame in it is rows. A vector of
  one element travels as a single value, as in Shiny; wrap it in
  [`I()`](https://rdrr.io/r/base/AsIs.html) to keep it an array:
  `tags = I("red")`.

- methods, computed, watch:

  Named lists of
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  functions.

- emits:

  Names of the events the component sends with `$emit()`.

- setup:

  A
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  function: Vue's Composition API.

- components:

  Named list of
  [`vue_component()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_component.md)s,
  for the template.

- ...:

  Any other option of Vue's, by Vue's name or its snake_case:
  `mounted = JS(...)`, `before_unmount = JS(...)`, `provide = JS(...)`.

- input:

  The field whose value is `input$<id>`, or several, for one value made
  of them. `NULL`: the component reports no value.

- type:

  An input handler for the value, as Shiny's inputs have: the name given
  to
  [`shiny::registerInputHandler()`](https://rdrr.io/pkg/shiny/man/registerInputHandler.html),
  which converts the value on its way into R – `"shiny.date"` makes a
  `"2026-01-31"` a `Date`.

- rate:

  How often the value is sent while it changes: `"debounce"` or
  `"throttle"` (250 ms), or `list(policy = "debounce", delay = 500)`, as
  Shiny's [`textInput()`](https://rdrr.io/pkg/shiny/man/textInput.html)
  debounces. `NULL` sends every change.

- outputs:

  Ids of outputs the component's `data` follows, rendered with
  [`render_vue_data()`](https://kaipingyang.github.io/shiny.element/dev/reference/render_vue_data.md):
  each render sets the fields it names, which must be in `data` (or
  `setup()`'s state). Inside a module, `ns("stats")`. While Shiny
  recalculates one, `$recalculating.<id>` is `true` in templates.

- use:

  Vue plugins to install: by the global name each is loaded under,
  `"MyPlugin"`, or with options, `list(MyPlugin = list(...))`; or
  written here,
  `JS("{ install(app) { app.config.errorHandler = ... } }")` – the way
  to reach the app's own configuration.

- dependencies:

  [`htmltools::htmlDependency()`](https://rstudio.github.io/htmltools/reference/htmlDependency.html)s
  the component needs: the plugins' scripts and stylesheets.

- events:

  Events of the template's root – a library's component there, or a DOM
  event – each reported as `input$<id>_<event>`, by its name in
  snake_case or Vue's: `events = "row_click"`. Arguments travel as
  `emits`' do – one as itself, several as `list(arg1, arg2, ...)`, a key
  pressed as `list(key, code, ctrl, shift, alt, meta)`, DOM objects
  dropped. The template must then be one tag.

- on:

  Handlers of your own for events of the template's root: a named list
  of
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  functions, each called with `report` and the event's arguments –
  `report(name, value)` sets `input$<id>_<name>` – or of Vue's inline
  statements, as strings (`"$vueStore.ui.open = true"`).

- ns:

  In a module, its
  [`shiny::NS()`](https://rdrr.io/pkg/shiny/man/NS.html) or its id, as
  [`shiny::conditionalPanel()`](https://rdrr.io/pkg/shiny/man/conditionalPanel.html)
  takes it: the template's `$inputs.size` is the module's `input$size`,
  `$vueStore.ui` its `vue_store(ns("ui"))`, `$find("tree")` its
  `ns("tree")` – and nothing outside the module, as Shiny narrows
  `input`. The `id` is given as `ns("id")`, as ever.

## Value

A tag, with its dependencies.

## What goes where

|  |  |
|----|----|
| Vue | Here |
| `createApp(options).mount('#app')` | `vue_app(id, ...)` |
| [`data()`](https://rdrr.io/r/utils/data.html), `methods`, `computed`, `watch`, `setup()`, `emits`, hooks | the same names; functions as [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md) |
| `beforeUnmount`, `inheritAttrs`, ... | Vue's name, or snake_case: `before_unmount` |
| `app.use(Plugin, options)` | `use = list(Plugin = options)` |
| `v-model` on the component (its value) | `input = "<field>"`: `input$<id>` |
| `this.$emit("picked", x)` | `input$<id>_picked`, for an event in `emits` |

Every function – a method, a watcher, `setup()` – is JavaScript, given
with
[`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md).
`data` is the initial state, as R writes it: a list becomes an object, a
data.frame its rows. After that the component changes it, and the server
does with
[`update_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/update_vue.md)
or
[`render_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_output.md).

## Shiny inputs

- `input$<id>` – the `input` field, on load, on change and after an
  update; several fields give one value, a named list of them.

- `input$<id>_<event>` – each event in `emits`, sent with `$emit()`: one
  argument as it is, several as a list (`arg1`, `arg2`, ...), none as
  `TRUE`.

## Data from users

Show it through `data` – `{{ field }}`, `:prop="field"` – which Vue
renders as text. Never paste it into the template: a template is code,
and `{{ }}` in it runs.

## See also

[`vue_component()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_component.md),
[`vue_store()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_store.md),
[`update_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/update_vue.md),
[`call_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_vue.md),
[`render_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_output.md).

## Examples

``` r
counter <- vue_app(
  "counter",
  template = htmltools::tags$button(`@click` = "n++", "Clicked {{ n }} times"),
  data = list(n = 0),
  input = "n"
)
if (interactive()) {
  library(shiny)
  shinyApp(
    fluidPage(counter, textOutput("n")),
    function(input, output) output$n <- renderText(input$counter)
  )
}
```
