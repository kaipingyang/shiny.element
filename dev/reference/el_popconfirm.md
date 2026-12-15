# Element Plus Confirmation Bubble

A small confirmation prompt anchored to the element that triggers it,
for actions that warrant a check but not a dialog.

## Usage

``` r
el_popconfirm(
  id = NULL,
  reference = NULL,
  title = NULL,
  confirm_button_text = NULL,
  cancel_button_text = NULL,
  confirm_button_type = NULL,
  cancel_button_type = NULL,
  icon = NULL,
  icon_color = NULL,
  hide_icon = NULL,
  effect = NULL,
  hide_after = NULL,
  persistent = NULL,
  teleported = NULL,
  popconfirm_width = NULL,
  ...,
  width = NULL,
  slots = NULL,
  on = NULL,
  session = NULL,
  placement = NULL
)

update_el_popconfirm(
  session = shiny::getDefaultReactiveDomain(),
  id,
  title = NULL,
  confirm_button_text = NULL,
  cancel_button_text = NULL,
  confirm_button_type = NULL,
  cancel_button_type = NULL,
  icon = NULL,
  icon_color = NULL,
  hide_icon = NULL,
  effect = NULL,
  hide_after = NULL,
  persistent = NULL,
  teleported = NULL,
  placement = NULL
)
```

## Arguments

- id:

  Popconfirm ID. Auto-generated if `NULL`.

- reference:

  The element that opens the prompt. Any Shiny UI, including another
  shiny.element component, rendered there as this one's child, keeping
  its own id and `update_el_*()`.

- title:

  The question.

- confirm_button_text, cancel_button_text:

  Button labels.

- confirm_button_type, cancel_button_type:

  Button types, as in
  [`el_button()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_button.md).
  Default `"primary"` and `"text"`.

- icon:

  Icon class shown beside the question.

- icon_color:

  Colour of that icon.

- hide_icon:

  Whether to leave the icon out. Default `FALSE`.

- effect:

  Tooltip theme, built-in theme: `dark` / `light`. Element Plus's
  `effect` ('dark' \| 'light' / string).

- hide_after:

  Delay of disappear, in millisecond. Element Plus's `hide-after`
  (number).

- persistent:

  When popconfirm inactive and `persistent` is `false` , popconfirm will
  be destroyed. Element Plus's `persistent` (boolean).

- teleported:

  Whether popconfirm is teleported to the body. Element Plus's
  `teleported` (boolean).

- popconfirm_width:

  Width of the prompt: pixels, or a CSS width; at least 150px. Element
  Plus's `width`, named apart from `width` (the component's own box) as
  [`el_popover()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_popover.md)'s
  `popover_width` is.

- ...:

  Any other attribute of Element Plus's tooltip, which the popconfirm
  inherits, in snake_case: `enterable = FALSE`, `offset = 20`.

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

  In `el_popconfirm()`, deprecated: inside a module, wrap `id` in
  `ns()`, as for any Shiny input; a session given here namespaces `id`
  once more, with a warning. In `update_el_popconfirm()`, the Shiny
  session, the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

- placement:

  Where the popup goes: `"top"`, `"bottom-start"` and the rest of the
  tooltip's placements. Passed through to its tooltip, as upstream
  passes it. Default `"bottom"`.

## Value

A Shiny UI element.

## Shiny inputs

|                      |          |                               |
|----------------------|----------|-------------------------------|
| Input                | Reported | Value                         |
| `input$<id>_confirm` | unasked  | fires when the user confirms  |
| `input$<id>_cancel`  | unasked  | fires when the user backs out |

The same list as `el_events("el_popconfirm")`, which says how an event's
arguments travel.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `reference` (content drawn by R); `width` (the mount point's
style).

## Updating from the server

Server-side update for `el_popconfirm()`.

`update_el_popconfirm()` is called for its side effect and returns
`NULL` invisibly.

## Examples

``` r
el_popconfirm(
  "del",
  reference = el$button(type = "danger", "Delete"),
  title = "Delete this row?"
)
#> <div id="del" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="del_container" style="display: contents">
#>   <el-popconfirm v-bind="$optional(&#39;popconfirm&#39;)" @confirm="handleConfirm" @cancel="handleCancel">
#>     <template v-slot:reference>
#>       <span>
#>         <el-button type="danger">Delete</el-button>
#>       </span>
#>     </template>
#>   </el-popconfirm>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"title":"Delete this row?","confirmButtonText":null,"cancelButtonText":null,"confirmButtonType":null,"cancelButtonType":null,"icon":null,"iconColor":null,"hideIcon":null,"effect":null,"hideAfter":null,"persistent":null,"teleported":null,"placement":null,"width":null},"methods":{"handleConfirm":"function() { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('del_confirm', true, {priority: 'event'}); }","handleCancel":"function() { window.Shiny && Shiny.setInputValue && Shiny.setInputValue('del_cancel', true, {priority: 'event'}); }"}},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"popconfirm":{"title":"title","confirm-button-text":"confirmButtonText","cancel-button-text":"cancelButtonText","confirm-button-type":"confirmButtonType","cancel-button-type":"cancelButtonType","icon":"icon","icon-color":"iconColor","hide-icon":"hideIcon","effect":"effect","hide-after":"hideAfter","persistent":"persistent","teleported":"teleported","placement":"placement","width":"width"}},"renamed":{"pcTitle":"title","pcConfirmButtonText":"confirmButtonText","pcCancelButtonText":"cancelButtonText","pcConfirmButtonType":"confirmButtonType","pcCancelButtonType":"cancelButtonType","pcIcon":"icon","pcIconColor":"iconColor","pcHideIcon":"hideIcon","pcEffect":"effect","pcHideAfter":"hideAfter","pcPersistent":"persistent","pcTeleported":"teleported","pcPlacement":"placement","pcWidth":"width"},"evals":["options.methods.handleConfirm","options.methods.handleCancel"]}</script>
#> </div>

if (interactive()) {
  library(shiny)
  ui <- el_page(
    el_popconfirm(
      "del",
      reference = el$button(type = "danger", "Delete"),
      title = "Delete this row?"
    )
  )
  server <- function(input, output, session) {
    observeEvent(input$del_confirm, {
      showNotification("Deleted")
    })
  }
  shinyApp(ui, server)
}
if (interactive()) {
  # inside a server function
  observeEvent(input$row_click, {
    update_el_popconfirm(
      session,
      "del",
      title = paste0("Delete ", selected_name(), "?")
    )
  })
}
```
