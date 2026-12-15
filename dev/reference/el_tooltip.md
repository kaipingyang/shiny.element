# Element Plus Tooltip

A hint shown when the pointer rests on something.

## Usage

``` r
el_tooltip(
  id = NULL,
  reference = NULL,
  content = NULL,
  trigger = NULL,
  placement = NULL,
  effect = NULL,
  disabled = NULL,
  offset = NULL,
  hide_after = NULL,
  enterable = NULL,
  transition = NULL,
  popper_class = NULL,
  popper_options = NULL,
  append_to = NULL,
  aria_label = NULL,
  arrow_offset = NULL,
  auto_close = NULL,
  fallback_placements = NULL,
  focus_on_target = NULL,
  persistent = NULL,
  popper_style = NULL,
  raw_content = NULL,
  show_after = NULL,
  show_arrow = NULL,
  teleported = NULL,
  trigger_keys = NULL,
  virtual_ref = NULL,
  virtual_triggering = NULL,
  visible = NULL,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL,
  session = NULL
)

update_el_tooltip(
  session = shiny::getDefaultReactiveDomain(),
  id,
  content = NULL,
  disabled = NULL,
  visible = NULL,
  virtual_ref = NULL,
  trigger = NULL,
  placement = NULL,
  effect = NULL,
  offset = NULL,
  hide_after = NULL,
  enterable = NULL,
  transition = NULL,
  popper_class = NULL,
  popper_options = NULL,
  append_to = NULL,
  aria_label = NULL,
  arrow_offset = NULL,
  auto_close = NULL,
  fallback_placements = NULL,
  focus_on_target = NULL,
  persistent = NULL,
  popper_style = NULL,
  raw_content = NULL,
  show_after = NULL,
  show_arrow = NULL,
  teleported = NULL,
  trigger_keys = NULL,
  virtual_triggering = NULL
)
```

## Arguments

- id:

  Tooltip ID. Auto-generated if `NULL`.

- reference:

  The element the tooltip describes. Any Shiny UI, including another
  shiny.element component, rendered as the tooltip's child: see Details.

- content:

  Text of the hint.

- trigger:

  How it opens: `"hover"` (default), `"click"`, `"focus"` or
  `"contextmenu"`, or several of them as a character vector. Element
  Plus's `trigger`.

- placement:

  Where the hint appears: `"top"` (default), `"bottom"`, `"left"`,
  `"right"`, each also with `-start` and `-end`.

- effect:

  `"dark"` (default) or `"light"`.

- disabled:

  Whether the hint is suppressed.

- offset:

  Offset from the trigger, in pixels.

- hide_after:

  Hide it automatically after this many milliseconds. `0` (the default)
  keeps it until the pointer leaves.

- enterable:

  Whether the pointer may move onto the hint itself.

- transition:

  Name of the transition to animate with.

- popper_class:

  Extra class name for the hint.

- popper_options:

  Additional Popper.js options, as a named list.

- append_to:

  Which element the tooltip CONTENT appends to. Element Plus's
  `append-to` (CSSSelector / HTMLElement).

- aria_label:

  Same as `aria-label`. Element Plus's `aria-label` (string).

- arrow_offset:

  Controls the offset (padding) of the tooltip's arrow relative to the
  popper. Element Plus's `arrow-offset` (number).

- auto_close:

  Timeout in milliseconds to hide tooltip, not valid in controlled mode.
  Element Plus's `auto-close` (number).

- fallback_placements:

  List of possible positions for Tooltip popper.js. Element Plus's
  `fallback-placements` (`Placement[]`).

- focus_on_target:

  When triggering tooltips through hover, whether to focus the trigger
  element, which improves accessibility. Element Plus's
  `focus-on-target` (boolean).

- persistent:

  When tooltip inactive and `persistent` is `false` , tooltip will be
  destroyed. Element Plus's `persistent` (boolean).

- popper_style:

  Custom style for Tooltip's popper. Element Plus's `popper-style`
  (string / object).

- raw_content:

  Whether `content` is treated as HTML string. Element Plus's
  `raw-content` (boolean).

- show_after:

  Delay of appearance, in millisecond, not valid in controlled mode.
  Element Plus's `show-after` (number).

- show_arrow:

  Whether the tooltip content has an arrow. Element Plus's `show-arrow`
  (boolean).

- teleported:

  Whether tooltip content is teleported, if `true` it will be teleported
  to where `append-to` sets. Element Plus's `teleported` (boolean).

- trigger_keys:

  When you click the mouse to focus on the trigger element, you can
  define a set of keyboard codes to control the display of tooltip
  through the keyboard, not valid in controlled mode. Element Plus's
  `trigger-keys` (Array).

- virtual_ref:

  A CSS selector, `"#help-icon"`, for an element elsewhere on the page
  that the tooltip is attached to, in place of a trigger of its own.
  Element Plus's `virtual-ref` takes the element itself; the selector is
  looked up in the browser.

- virtual_triggering:

  Whether virtual triggering is enabled. Element Plus's
  `virtual-triggering` (boolean); `TRUE` when `virtual_ref` is given.

- visible:

  Visibility of Tooltip. Element Plus's `visible` (boolean).

- width:

  Component width, as a CSS unit.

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

  In `el_tooltip()`, deprecated: inside a module, wrap `id` in `ns()`,
  as for any Shiny input; a session given here namespaces `id` once
  more, with a warning. In `update_el_tooltip()`, the Shiny session, the
  current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Details

A component passed as `reference` is rendered as the tooltip's Vue
child, as its own element – a button is the tooltip's trigger itself,
the tip placed beside it. It keeps its id: it reports `input$<id>`, and
its `update_el_*()`,
[`call_el()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_el.md)
and shinyjs reach it. In the page that element is `#<id>_container`,
marked `[data-shiny-vue-of="<id>"]`; `#<id>` is its host, kept hidden,
which carries the binding.

## Shiny inputs

|  |  |  |
|----|----|----|
| Input | Reported | Value |
| `input$<id>_show` | `events = "show"` | Triggers when tooltip is shown. Passes trigger reason as argument. |
| `input$<id>_hide` | `events = "hide"` | Triggers when tooltip is hidden. Passes trigger reason as argument. |
| `input$<id>_before_show` | `events = "before_show"` | Triggers before tooltip is shown. Passes trigger reason as argument. |
| `input$<id>_before_hide` | `events = "before_hide"` | Triggers before tooltip is hidden. Passes trigger reason as argument. |

The same list as `el_events("el_tooltip")`, which says how an event's
arguments travel.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `reference` (content drawn by R); `width` (the mount point's
style).

## Updating from the server

Server-side update for `el_tooltip()`. Setting `visible` shows or hides
the hint, which then stays as set: Element Plus's tooltip is controlled
by its `visible` once that is given.

`update_el_tooltip()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
# A plain tag as the reference
el_tooltip(
  "hint",
  el$button(type = "primary", "Save"),
  content = "Writes to disk"
)
#> <div id="hint" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="hint_container" style="display: contents">
#>   <el-tooltip v-bind="$optional(&#39;tooltip&#39;)">
#>     <el-button type="primary">Save</el-button>
#>   </el-tooltip>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"content":"Writes to disk","placement":null,"effect":null,"disabled":null,"offset":null,"hideAfter":null,"enterable":null,"transition":null,"popperClass":null,"popperOptions":null,"appendTo":null,"ariaLabel":null,"arrowOffset":null,"autoClose":null,"fallbackPlacements":null,"focusOnTarget":null,"persistent":null,"popperStyle":null,"rawContent":null,"showAfter":null,"showArrow":null,"teleported":null,"trigger":null,"triggerKeys":null,"virtualRef":null,"virtualTriggering":null,"visible":null},"methods":[]},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"tooltip":{"content":"content","placement":"placement","effect":"effect","disabled":"disabled","offset":"offset","hide-after":"hideAfter","enterable":"enterable","transition":"transition","popper-class":"popperClass","popper-options":"popperOptions","append-to":"appendTo","aria-label":"ariaLabel","arrow-offset":"arrowOffset","auto-close":"autoClose","fallback-placements":"fallbackPlacements","focus-on-target":"focusOnTarget","persistent":"persistent","popper-style":"popperStyle","raw-content":"rawContent","show-after":"showAfter","show-arrow":"showArrow","teleported":"teleported","trigger":"trigger","trigger-keys":"triggerKeys","virtual-ref":{"field":"virtualRef","wrap":"elRef"},"virtual-triggering":"virtualTriggering","visible":"visible"}},"renamed":{"tipContent":"content","tipPlacement":"placement","tipEffect":"effect","tipDisabled":"disabled","tipOffset":"offset","tipHideAfter":"hideAfter","tipEnterable":"enterable","tipTransition":"transition","tipPopperClass":"popperClass","tipPopperOptions":"popperOptions","tipAppendTo":"appendTo","tipAriaLabel":"ariaLabel","tipArrowOffset":"arrowOffset","tipAutoClose":"autoClose","tipFallbackPlacements":"fallbackPlacements","tipFocusOnTarget":"focusOnTarget","tipPersistent":"persistent","tipPopperStyle":"popperStyle","tipRawContent":"rawContent","tipShowAfter":"showAfter","tipShowArrow":"showArrow","tipTeleported":"teleported","tipTrigger":"trigger","tipTriggerKeys":"triggerKeys","tipVirtualRef":"virtualRef","tipVirtualTriggering":"virtualTriggering","tipVisible":"visible"},"evals":[]}</script>
#> </div>

# Or a component, which keeps working
el_tooltip("hint", el_button("save", "Save"), content = "Writes to disk")
#> <div id="hint" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="hint_container" style="display: contents">
#>   <el-tooltip v-bind="$optional(&#39;tooltip&#39;)">
#>     <shiny-vue-host of="save"></shiny-vue-host>
#>   </el-tooltip>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"content":"Writes to disk","placement":null,"effect":null,"disabled":null,"offset":null,"hideAfter":null,"enterable":null,"transition":null,"popperClass":null,"popperOptions":null,"appendTo":null,"ariaLabel":null,"arrowOffset":null,"autoClose":null,"fallbackPlacements":null,"focusOnTarget":null,"persistent":null,"popperStyle":null,"rawContent":null,"showAfter":null,"showArrow":null,"teleported":null,"trigger":null,"triggerKeys":null,"virtualRef":null,"virtualTriggering":null,"visible":null},"methods":[]},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"tooltip":{"content":"content","placement":"placement","effect":"effect","disabled":"disabled","offset":"offset","hide-after":"hideAfter","enterable":"enterable","transition":"transition","popper-class":"popperClass","popper-options":"popperOptions","append-to":"appendTo","aria-label":"ariaLabel","arrow-offset":"arrowOffset","auto-close":"autoClose","fallback-placements":"fallbackPlacements","focus-on-target":"focusOnTarget","persistent":"persistent","popper-style":"popperStyle","raw-content":"rawContent","show-after":"showAfter","show-arrow":"showArrow","teleported":"teleported","trigger":"trigger","trigger-keys":"triggerKeys","virtual-ref":{"field":"virtualRef","wrap":"elRef"},"virtual-triggering":"virtualTriggering","visible":"visible"}},"renamed":{"tipContent":"content","tipPlacement":"placement","tipEffect":"effect","tipDisabled":"disabled","tipOffset":"offset","tipHideAfter":"hideAfter","tipEnterable":"enterable","tipTransition":"transition","tipPopperClass":"popperClass","tipPopperOptions":"popperOptions","tipAppendTo":"appendTo","tipAriaLabel":"ariaLabel","tipArrowOffset":"arrowOffset","tipAutoClose":"autoClose","tipFallbackPlacements":"fallbackPlacements","tipFocusOnTarget":"focusOnTarget","tipPersistent":"persistent","tipPopperStyle":"popperStyle","tipRawContent":"rawContent","tipShowAfter":"showAfter","tipShowArrow":"showArrow","tipTeleported":"teleported","tipTrigger":"trigger","tipTriggerKeys":"triggerKeys","tipVirtualRef":"virtualRef","tipVirtualTriggering":"virtualTriggering","tipVisible":"visible"},"evals":[]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div id="save" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="save_container" style="display: contents">
#>   <el-button v-bind="$optional(&#39;button&#39;)" :circle="circle" :loading="loading" :native-type="native_type" @click="handleClick">{{label}}</el-button>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"label":"Save","circle":false,"loading":false,"native_type":"button","count":0,"state":"ready","disabled":null,"size":null,"icon":null,"autofocus":false,"type":null,"plain":null,"round":null,"autoInsertSpace":null,"bg":null,"color":null,"dark":null,"dashed":null,"link":null,"loadingIcon":null,"tag":null,"text":null},"methods":{"handleClick":"function() { if (this.disabled || this.loading || this.state === 'busy') return; this.count++; }"}},"input":"count","rate":null,"type":"shiny.action","use":["shinyElement.plugin"],"optional":{"button":{"disabled":"disabled","size":"size","icon":"icon","autofocus":"autofocus","type":"type","plain":"plain","round":"round","auto-insert-space":"autoInsertSpace","bg":"bg","color":"color","dark":"dark","dashed":"dashed","link":"link","loading-icon":"loadingIcon","tag":"tag","text":"text"}},"evals":["options.methods.handleClick"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-button v-bind="$optional(&#39;button&#39;)" :circle="circle" :loading="loading" :native-type="native_type" @click="handleClick">{{label}}</el-button></script>
#>     </div>
#>   </div>
#> </div>

el_tooltip(
  "hint",
  reference = el$button(type = "danger", "Delete"),
  content = "This cannot be undone",
  placement = "right",
  effect = "light"
)
#> <div id="hint" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="hint_container" style="display: contents">
#>   <el-tooltip v-bind="$optional(&#39;tooltip&#39;)">
#>     <el-button type="danger">Delete</el-button>
#>   </el-tooltip>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"content":"This cannot be undone","placement":"right","effect":"light","disabled":null,"offset":null,"hideAfter":null,"enterable":null,"transition":null,"popperClass":null,"popperOptions":null,"appendTo":null,"ariaLabel":null,"arrowOffset":null,"autoClose":null,"fallbackPlacements":null,"focusOnTarget":null,"persistent":null,"popperStyle":null,"rawContent":null,"showAfter":null,"showArrow":null,"teleported":null,"trigger":null,"triggerKeys":null,"virtualRef":null,"virtualTriggering":null,"visible":null},"methods":[]},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"tooltip":{"content":"content","placement":"placement","effect":"effect","disabled":"disabled","offset":"offset","hide-after":"hideAfter","enterable":"enterable","transition":"transition","popper-class":"popperClass","popper-options":"popperOptions","append-to":"appendTo","aria-label":"ariaLabel","arrow-offset":"arrowOffset","auto-close":"autoClose","fallback-placements":"fallbackPlacements","focus-on-target":"focusOnTarget","persistent":"persistent","popper-style":"popperStyle","raw-content":"rawContent","show-after":"showAfter","show-arrow":"showArrow","teleported":"teleported","trigger":"trigger","trigger-keys":"triggerKeys","virtual-ref":{"field":"virtualRef","wrap":"elRef"},"virtual-triggering":"virtualTriggering","visible":"visible"}},"renamed":{"tipContent":"content","tipPlacement":"placement","tipEffect":"effect","tipDisabled":"disabled","tipOffset":"offset","tipHideAfter":"hideAfter","tipEnterable":"enterable","tipTransition":"transition","tipPopperClass":"popperClass","tipPopperOptions":"popperOptions","tipAppendTo":"appendTo","tipAriaLabel":"ariaLabel","tipArrowOffset":"arrowOffset","tipAutoClose":"autoClose","tipFallbackPlacements":"fallbackPlacements","tipFocusOnTarget":"focusOnTarget","tipPersistent":"persistent","tipPopperStyle":"popperStyle","tipRawContent":"rawContent","tipShowAfter":"showAfter","tipShowArrow":"showArrow","tipTeleported":"teleported","tipTrigger":"trigger","tipTriggerKeys":"triggerKeys","tipVirtualRef":"virtualRef","tipVirtualTriggering":"virtualTriggering","tipVisible":"visible"},"evals":[]}</script>
#> </div>
if (interactive()) {
  # inside a server function
  observeEvent(input$explain, {
    update_el_tooltip(session, "hint", content = why_disabled())
  })
}
```
