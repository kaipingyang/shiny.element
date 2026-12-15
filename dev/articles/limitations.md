# What works, and what does not

Every component Element Plus 2.14.7 documents is wrapped, and every
documented attribute, event and slot is reachable from R – each
attribute bound to Element Plus’s own prop, or named in a short list of
aliases and exclusions below – and every method is callable by name.
What follows is the small print: the places where this package behaves
differently from Element in a browser, the few things Element Plus does
that R cannot, and why.

Coverage is measured rather than claimed. `tools/api-coverage.R` renders
every component and reads the markup back; `tools/api-coverage.py`
compares that with the API tables in Element’s own documentation. An
argument counts only when the markup binds it to the prop of the same
name; one that merely shares the name does not. Every method is also
run, once, on a live component in a browser test; the few that cannot be
called from R are listed below.

## Where the argument name differs from Element’s

Arguments are snake_case versions of Element Plus’s prop names, with a
few exceptions. Each is deliberate; the rest translate mechanically
(`show-overflow-tooltip` becomes `show_overflow_tooltip`).

| Element | Here | Why |
|----|----|----|
| `width` (popover, popconfirm) | `popover_width`, `popconfirm_width` | Every component takes `width` for its own size; this one sizes the card |
| `#reference` slot (tooltip) | `reference` | The element the tooltip describes, as for [`el_popover()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_popover.md); `trigger` is Element’s own, how it opens |
| `virtual-ref` | `virtual_ref`, a CSS selector | Element takes the element itself, which R cannot send; the selector is looked up in the browser |
| `model-value` | `value`, or `visible` (dialog, drawer, tour) | `v-model`’s prop is the component’s value, read back as `input$<id>`; whether an overlay is open is `visible`, as Element names it on the tooltip and popover |
| `width` (watermark, table-v2) | `watermark_width`, `table_v2_width` | As for the popover |

### Arguments and the keys inside them

One rule decides how a name is spelled:

- **A function’s arguments are snake_case** – Element Plus’s kebab-case
  props, with `-` turned into `_`. There is no camelCase spelling of
  them; the help pages and autocompletion would list every argument
  twice.
- **A key inside a list that goes to the browser as it is accepts both
  spellings.** The key ends up as a JavaScript property, so its
  JavaScript name is the canonical one and the snake_case one is an
  alias. This is what
  [`el_table()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_table.md)‘s
  column definitions,
  [`el_descriptions()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_descriptions.md)’
  and
  [`el_menu()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_menu.md)’s
  items, and
  [`el_form_field()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_field.md)’s
  props do:

``` r

el_table(
  data = mtcars[1:3, 1:2],
  columns = list(
    list(prop = "mpg", show_overflow_tooltip = TRUE), # R's spelling
    list(prop = "cyl", showOverflowTooltip = TRUE) # Element's
  )
)
```

- **Names you choose are never changed.** A field of your own in a
  template’s data, a method’s name, anything a template refers to,
  passes through exactly as written: `{{ item_count }}` needs a field
  called `item_count`, not `itemCount`.

### Two names for the choice components

[`el_select()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_select.md),
[`el_radio_group()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_radio_group.md),
[`el_checkbox_group()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_checkbox_group.md)
and
[`el_tabs()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tabs.md)
sit beside
[`selectInput()`](https://rdrr.io/pkg/shiny/man/selectInput.html),
[`radioButtons()`](https://rdrr.io/pkg/shiny/man/radioButtons.html),
[`checkboxGroupInput()`](https://rdrr.io/pkg/shiny/man/checkboxGroupInput.html)
and [`tabsetPanel()`](https://rdrr.io/pkg/shiny/man/tabsetPanel.html),
so they take Shiny’s names – and Element’s as well:

| Shiny’s name | Element’s name | Meaning                                     |
|--------------|----------------|---------------------------------------------|
| `choices`    | `options`      | what can be picked (not tabs: their `tabs`) |
| `selected`   | `value`        | what is picked                              |

Either works, in the components and in their `update_el_*()`, so code
reads naturally to someone coming from either side:

``` r

el_select(
  "city_shiny",
  choices = c(Beijing = "bj", Shanghai = "sh"),
  selected = "sh"
)
el_select(
  "city_element",
  options = c(Beijing = "bj", Shanghai = "sh"),
  value = "sh"
)
```

The same holds in the server:
`update_el_select(session, "city", selected = "bj")` and
`update_el_select(session, "city", value = "bj")` do one thing.

Given both names in one call, the two must agree; two different values
are an error rather than one quietly winning. The help pages document
each pair as one argument (`selected, value`). No other component has a
second name: everywhere else Shiny and Element already agree on `value`.

A component’s `v-model` is its `value` argument, the value it reports as
`input$<id>`. The overlays are the exception: whether a dialog, drawer,
tooltip, popover or tour is open is `visible` in each, Element’s own
name for it on the tooltip and popover, which `update_el_*(visible =)`
sets.

[`el_upload()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_upload.md)’s
`on-success`, `on-error` and `http-request` are taken: they are how
files reach Shiny. The other hooks (`on-change`, `on-progress`,
`before-upload`, …) are yours.

Where a name does differ, the component’s help page documents both.

## Checked arguments

An argument Element takes from a fixed set – a button’s `type`, an
input’s `size`, a tooltip’s `placement` – is checked against that set,
and a value outside it is an error naming the ones that are allowed:

    el_button("go", "Go", type = "primry")
    #> Error: `type` should be one of "default", "primary", "success", "warning",
    #> "danger", "info", "text", not "primry".

Element itself would draw the button in its default style and say
nothing. The sets are read from Element’s documentation, its source and
its stylesheet together, so a value any of them accepts is accepted
here. Matching is exact: `"prim"` is not taken for `"primary"`.

## Containers

Tabs, collapse, dialog and drawer are Element’s own components. What
they hold is placed in them as it is: this package’s components as their
Vue children, Shiny’s own UI – inputs, outputs, htmlwidgets – moved into
the pane that shows it, so a plot in a closed tab or panel is drawn when
it opens and what a hidden pane holds keeps its state. A dialog’s or
drawer’s body is drawn when it first opens, as Element’s is; the
components in it are bound from the start, and an update sent before is
shown once it opens. Stacking, focus, Escape and the keyboard are
Element’s.

What differs in the page: the element `#<id>` is the component’s host,
which has no box (`display: contents`); a dialog’s or drawer’s overlay
is `#<id> .el-overlay`, a component placed in another is
`#<id>_container`, marked `[data-shiny-vue-of="<id>"]`, and a tab and a
pane have Element’s ids, `tab-<name>` and `pane-<name>`.

## Browsers, CSP and the road ahead

Element Plus 2.14.7 on Vue 3.5 is bundled – both under active
development upstream. The page has one Vue application, and each
component Shiny places is mounted in its context on its own, so one that
fails to mount leaves the rest of the page working, and a component
removed by Shiny unmounts cleanly.

The bridge needs a browser that supports `display: contents`, `:scope`
selectors and regular-expression lookbehind – every current Chrome,
Edge, Firefox and Safari (16.4 and later); not Internet Explorer. A page
with a strict Content-Security-Policy must allow `'unsafe-eval'`: Vue
compiles templates in the browser, and functions given with
[`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
are evaluated there.

## Writing what Element Plus writes in JavaScript

Element Plus’s own examples build cells, header rows, messages and
spacers with render functions in JSX. The same goes through R:

- **[`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  code is evaluated in the browser**, so a prop, a column field or a
  message that upstream builds with `h()` takes
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  code calling `Vue.h()` – with Element Plus’s components as
  `ElementPlus.ElSwitch` and the like. A message whose content changes
  is a function returning the VNode, as upstream says.
- **Slots are templates.** A table’s `cell`, `header-cell` or `row` slot
  is written with
  [`template()`](https://kaipingyang.github.io/shiny.element/dev/reference/template.md),
  and `<component :is="cell" />` draws a cell Element handed the slot –
  merging new props into it, as `cloneVNode()` does.
- **`el_table_v2(methods =)`** gives its slot templates functions of
  your own, so upstream’s row and header functions port across nearly
  line for line.
- **`$setInput(name, value)`** in a template is Shiny’s
  `setInputValue()`, which Vue does not let a template reach: a checkbox
  in a table cell can report the rows ticked.
- **`virtual_ref`** is a CSS selector for the element a tooltip, popover
  or dropdown attaches to; one matching several elements gives them a
  single popup that follows the pointer. The target may come later –
  drawn by [`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) –
  or be replaced: the popup attaches to whatever matches when it
  appears.

The table-v2, tree, message-box, notification, space and tooltip pages
show each of these on Element Plus’s own examples.

## What R cannot do

Every example in Element Plus’s documentation has an R version. A
directive, such as `v-popover`, is template syntax on another element,
so it is written in a
[`vue_app()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_app.md)
template, as upstream writes it; `virtual_ref` does the same with no
template.

A few things are different by construction:

- **A component’s own instance stays in the browser.** Of the 151
  methods Element Plus documents, three take an object only the browser
  can make: the calendar’s `pickDay()` and
  `calculateValidatedDateRange()` take day.js dates – set the day with
  `update_el_calendar(value =)` instead – and the upload’s
  `handleStart()` takes a file the user picked. The objects a component
  already holds are named from R: a table’s rows
  ([`el_table_row()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_table_row.md)),
  an upload’s files
  ([`el_upload_file()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_table_row.md))
  and a tree’s nodes
  ([`el_tree_node()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_table_row.md)).
  A method’s callback argument is left out: Element’s promise form,
  where it has one, is what
  [`call_el()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_el.md)
  uses. The rest are each run in a browser test
  (`test-browser-methods.R`).
- **[`el_config_provider()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_config_provider.md)’s
  `z-index` and `namespace` are the page’s:** `el_page(z_index =)`, and
  the bundled stylesheet is built for the `el-` namespace. Its `locale`
  and other settings – `message` included, which reaches
  [`el_message()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_message.md)
  – work as upstream’s do, for the components inside it.
- **[`el_upload()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_upload.md)’s
  `on-success`, `on-error` and `http-request`** are how files reach
  Shiny, so they are taken. Releasing an upload that was interrupted
  reaches into Shiny’s own upload context, for which Shiny has no public
  interface; `test-el_upload.R` checks the installed Shiny still has it,
  and if a future one does not, the partial upload stays until the
  session ends and a warning says so.

## Attributes not bound, and why

`tools/api-coverage.py` lists each upstream attribute not bound to a
prop of its own name, with the reason (`EXCLUDED`, `ALIASES`). They fall
into a few kinds:

- **Owned by a group.** A checkbox or radio inside a group takes its
  value, `true-value`, `false-value` and ARIA from the group, which
  binds them.
- **Deprecated upstream, with the replacement bound.** The
  `auto-complete` spellings of select and input; `popper-append-to-body`
  of autocomplete; the `label` of switch, rate, color picker and time
  picker, which upstream marks as an old name for `aria-label` – here
  `label` is the Shiny label above the control, and `aria_label` is
  bound.
- **Any element’s.** `class`, `style` and `prefix-cls` on space and
  table-v2; `model-modifiers`, which are template syntax.
- **Cross-references.** Rows in upstream’s tables that point to another
  component’s: tree select takes the select’s and the tree’s attributes
  (`...` for those without an argument), popover and popconfirm the
  tooltip’s (`...` likewise).
- **Aliases.** `options` for `choices` in the choice components, drawn
  as child options rather than through the prop; a select’s `props`,
  which renames the fields of its choices in R for the same reason.
- **The page’s.** ConfigProvider’s `z-index` and `namespace`, as above.

## Other notes

**Element’s i18n covers the component text, not yours.**
`el_page(locale =)` switches Element’s own strings – a date picker’s
month names, a table’s “No Data”. Text you pass in is yours to
translate.

**A component inside a
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) is
re-created, not updated.** That is Shiny’s behaviour rather than this
package’s, but it matters more here: the new instance starts from its
arguments, so anything the user had changed is lost. Prefer
`update_el_*()` where you can.

**A table-v2’s `scrollToRow()` also scrolls it sideways.** In Element
Plus 2.14.7, with `fixed = TRUE` and columns wider than the table, the
default strategy scrolls to the last column when the table was at the
first: the grid behind it is one column as wide as all of them, and the
horizontal position is put back only when it was not zero. Element
Plus’s own demo does the same. Pass a strategy,
`call_el(id = "tbl", method = "scrollToRow", args = list(10, "start"))`,
and the row goes to the top with the columns left where they were.
