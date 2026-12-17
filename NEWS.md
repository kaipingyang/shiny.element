# shiny.element (development version)

## Breaking changes

* The components holding children take them as Element nests them,
  unnamed after the id: `el_menu("m", el_menu_item("A", "1"),
  el_sub_menu(...))`, `el_tabs("t", el_tab_pane("A", ...))`, and so
  `el_breadcrumb()`, `el_carousel()`, `el_collapse()`,
  `el_descriptions()`, `el_dropdown()` (after `trigger_label`),
  `el_timeline()`, `el_steps()`, `el_tour()` and `el_anchor()`. Their
  list arguments -- `items`, `tabs`, `steps`, `links` -- are
  soft-deprecated, to go in 0.5.0; one list of children given unnamed is
  read as that argument was (`el_menu("m", my_items)`), and a call with
  no id may start with its children. What breaks is a call giving the
  arguments after the list by position, and a misspelt argument, now an
  error rather than ignored. `update_el_*()` keep their `items =`.
  The children are read as htmltools reads a tag's: `NULL` is dropped
  (`if (cond) el_step(...)`), and a list among them -- what `lapply()`
  makes -- is spliced, so `el_menu("m", el_menu_item(...), lapply(...))`
  draws every item; a map of labels and contents may stand beside
  `el_descriptions_item()`s.

* The fields of `el_tooltip()`, `el_popover()`, `el_popconfirm()`,
  `el_badge()`, `el_button_group()`, `el_carousel()`, `el_descriptions()`,
  `el_empty()`, `el_result()` and `el_skeleton()` carry Element's prop names,
  without the prefix that kept them apart from a component folded into them
  (`tipContent` is `content`, `skLoading` is `loading`): the component inside
  is a component of its own now. Only code that names a field itself is
  affected -- `update_vue(session, "tip", tipContent = ...)`, a template or a
  handler reading `tipContent`. An update by the old name still reaches the
  field, and is soft-deprecated: `update_vue()` says so with lifecycle, the
  browser's console once. lifecycle joins Imports. The update functions
  of these components take every argument their UI functions hold in data
  (`update_el_tooltip(placement =)`, `update_el_popover(trigger =)`,
  `update_el_carousel(type =)`, `update_el_empty(image_size =)`, ...).

* The page has one root Vue app, with Pinia and the router installed on
  it once; each host is rendered with `Vue.render()` in a context made
  from the root's, as Element mounts its message boxes. A component
  library's components a plugin registers through `use =` are now
  registered once, on the root, so every host on the page sees them;
  `globalProperties`, mixins and provides stay the host's own.

* A component placed in another (a button in a tooltip, an input in a
  form item, anything in a slot) is a real Vue child of the outer one,
  no longer folded into its instance. `el_widget(absorbed =)` is gone.
  The child's element in the page is `#<id>_container`, also marked
  `[data-shiny-vue-of=<id>]`; its host stays hidden and carries the
  binding, so `update_el_*()` and shinyjs reach it as before.

* `el_collapse()`, `el_tabs()`, `el_dialog()` and `el_drawer()` render
  Element's own components instead of markup with a Shiny binding of
  their own (the three binding scripts are deleted). What changes in the
  page and in what they report:
  * a dialog's or drawer's overlay is `#<id> .el-overlay`, and its body
    is drawn on first open, as Element's `rendered`. The components in
    it are bound from the start: they report their value, and an update
    sent before the first open is shown once it opens;
  * a tab's and a pane's ids are Element's, `tab-<name>` and
    `pane-<name>`, with its keyboard (arrows, Delete);
  * `input$<collapse>` lists the open panels in the order they were
    opened, as Element's `activeNames` does, no longer in the panels'
    order.

## New features

* `el_form_item()` holds the package's own components, as upstream's
  `<el-form-item prop>` holds `<el-input v-model>`:
  `el_form(el_form_item("Name", el_input("name"), rules = el_rule(...)))`.
  The component's value is the form's `model[prop]` (new `prop =`, the
  component's id by default), kept in step both ways, checked by the item's
  new `rules =` and reported on submit; the form's `size` and `disabled`
  reach it, and it keeps its own `input$<id>` and `update_el_*()`. An item
  with no component holds markup. The Vue layer's `<shiny-vue-host>` takes
  `v-model` for this, following the nested component's value.

* `el_table_v2()` edits cells, ticks rows and changes rows by key, as
  Element's own table-v2 examples build them with cell renderers, so they
  need no JavaScript: `el_table_v2_column(editable =, editor =)` (as
  `el_table_column()`'s, reported as `input$<id>_cell_edit` by the row's
  key), `selection = TRUE` (the ticked keys in
  `input$<id>_selection_change`, kept when the data is replaced; with tree
  data a parent ticks its rows and shows them half ticked, and is reported
  when all are, as Element's tree), and `update_el_table_v2(insert =,
  replace =, delete =, at =, selected =)` by `row_key` -- `replace`
  changing only the columns it gives, in a tree too. At 5000 rows an edit,
  a tick or a row from the server takes 13 to 94 ms.

* `update_el_dialog()` and `update_el_drawer()` set every Element prop
  (`NA` for Element's default), not only those the binding knew; a title
  of markup goes in Element's `header` slot.

* `update_el_tabs()` sets `before_leave` and `add_icon`, Element's props.

* What Vue and Element pass down a tree reaches a nested component: a
  form's `size` and `disabled` and a config provider's settings reach it,
  a tooltip's trigger is the button itself.

* A closed collapse panel or tab holding a plot or an htmlwidget draws it
  when opened.

* `el_select()`'s options are one list, as upstream's grouped select
  iterates them: a group is an item with `options` of its own. So a
  `v_bind()` of `choices` takes groups too, Element's
  `[{ label, options: [...] }]`, and options and groups keep the order
  they are given in (ungrouped ones came first).

* `el_message()`, `el_notification()`, `el_message_box()` and
  `el_loading()` work on any page with a component: their handlers come
  with every component, as Element Plus does, not only with `el_page()`
  and `use_element()`.

* `el_table()` warns of two mistakes that drew without an error: a
  column's `cell` given as a string with tags in it (a string is text, its
  tags escaped; markup goes in `HTML()` or tags), and `selection = TRUE`
  beside a column of `type = "selection"` (two checkbox columns).

## Bug fixes

* DESCRIPTION names the oldest shiny, bslib, htmltools and sass the package
  is tested on: shiny 1.8.1, bslib 0.7.0, htmltools 0.5.8, sass 0.4.9. On
  shiny before 1.9 a table output with `loading = TRUE` faded under its mask,
  as Shiny's fixed `.recalculating` opacity overrode it; it no longer does.

* A component in an `el_timeline()` entry's content -- `el_timeline_item(el_button(...))`
  -- is drawn in the entry as the timeline's child, and works: it was given
  to `v-html`, which Vue does not compile, so it never mounted.

* A page mounts faster: Element Plus's components and icons are installed
  once on the page's root app instead of once per component (300 inputs
  mount in about 400 ms after the page is parsed, against about 580 ms in
  0.3.2).

* `disabled` is unset by default in `el_button()`, `el_cascader()`,
  `el_checkbox_group()`, `el_color_picker()`, `el_date_picker()`,
  `el_dropdown()`, `el_input()`, `el_input_number()`, `el_link()`,
  `el_pagination()`, `el_radio_group()`, `el_rate()`, `el_select()`,
  `el_slider()`, `el_switch()` and `el_upload()`, as Element's
  `default: undefined` and the other components already had it: a
  disabled Element form now disables them, where the `false` each sent
  overrode it. One given `disabled = FALSE` keeps it, as the prop wins
  upstream. `update_el_*(disabled = NA)` unsets it again, and
  `shinyjs::enable()` puts back what `disable()` found rather than
  `false`. A loading `el_switch()` is drawn disabled, as Element's is: the
  `false` it sent had kept it clickable.

* `el_input_number()`'s infinite bounds are Element's `Infinity`, not
  `1e308`, which yyjsonr wrote inexactly on macOS arm64 (the R CMD check
  failure there); `update_el_input_number(max = Inf)` sent `null`.

* `shinyVue.ask()` waits for Shiny's connection, so a lazy tree's or
  cascader's first question, asked as it mounts, is no longer lost.

* `render_vue()` patches a component held in a host's holder by id,
  rather than leaving it stale.

* `el_page(loading = TRUE)`'s mask counts the hosts on the page, not the
  nested ones, so it lifts when the page has mounted.

## Documentation

* The popover page has upstream's `v-popover` directive example, written
  in a `vue_app()` template as upstream writes it: every example in Element
  Plus's documentation now has an R version.

* The Shiny guide's "Nesting components" and the articles on combinations,
  limitations and the architecture describe a component placed in another
  as its Vue child, and the containers as Element's own components; the
  help pages that said a component is folded into a wrapper and loses its
  `update_el_*()` are corrected.

* `el_table()`'s help says that Element's table draws every row again on
  one changed value, and that `el_table_v2()` suits tables of several
  hundred rows or more.

* The installed package is smaller: the internal helpers' help pages are
  no longer installed (their docs stay in the source), and VueUse's two
  files are packed, taken out into `tempdir()` the first time
  `vueuse_dependency()` is used, as the rarer locales are.

# shiny.element 0.3.2

Components that follow one another in the browser: Vue's directives as R
functions -- `v_bind()`, `v_model()`, `v_on()` for a component's
arguments, `v_if()`, `v_for()` and the rest for templates -- with
`vue_store()` (Pinia), `vue_router()`, `vue_ref()` and its kin, VueUse;
an arguments registry saying what each argument can follow; and most of
the site's examples running in the page, as upstream's.

## Breaking changes

* `vue_store(data =)` is deprecated, for `state`, Pinia's name: it still
  works, with a warning, and goes in 0.5.0 -- a minor release after the
  one that deprecates it, as the README's lifecycle says.

* A store is `$vueStore.<id>` in templates, no longer `$store.<id>`: the
  name follows the function that makes it, as `vue_ref()` and the rest
  will, and leaves `$store` to Vuex. `$store` still works this version,
  saying once in the console that it is `$vueStore` now; it goes in
  0.5.0.

## New features

* `vue_app(ns =)`: in a module, the template's `$inputs`, `$vueStore`
  (and `$vueRef` and the rest) and `$find()` are the module's, as Shiny's
  `conditionalPanel(ns =)` narrows `input` -- strictly, a name outside the
  module not reached. Template directives take no `ns`: the component
  owning the template does.

* Data arguments R converts follow `v_bind()` too, in Element's own form,
  as DT's `JS()` beside its R values: `el_select()`, `el_radio_group()`,
  `el_checkbox_group()` `choices`; `el_mention()`, `el_segmented()`,
  `el_select_v2()` `options`; `el_autocomplete(suggestions =)`,
  `el_pagination(page_sizes =)`, `el_image_viewer(url_list =)`,
  `el_timeline(items =)`. An R value is converted as before; a binding's
  `[{ value, label }]` reaches Element as it is. Vue's development build
  says when a bound list is not records. A table's `columns` too, as
  el-table-column's props (`[{ prop, label, width }]`), drawn with
  Element's cells.

* `el_config_provider(locale =)` follows a `v_bind()` of a locale object,
  as upstream's `computed(() => zhCn or en)`:
  `"$vueStore.ui.zh ? ElementPlusLocaleZhCn : ElementPlusLocaleEn"`. The
  files of the locales the expression names come with it. It took the
  expression for a locale's name.

* `v_bind()` and `v_model()`, Vue's two bindings for a component's
  arguments: components follow one another in the browser, with no round
  trip to the server. `v_bind("<expr>")` is one way, any expression over
  the page's state -- `$vueStore.<id>` (a `vue_store()`), `$inputs.<id>`
  (another component's value), `$route` -- as `:prop="..."`;
  `v_model("$vueStore.<id>.<field>")` is both ways, as `v-model`. Any of
  a component's props, its value, and what an update can set of a dialog,
  drawer, tabs or collapse can be bound. The server still sees every
  `input$<id>` and may update a bound field. `$inputs` is now filled by
  the components themselves, at once and with no Shiny on the page. An
  argument R reads to draw a component -- a label, the choices, a class --
  says it cannot be bound rather than drop the binding. Like every
  `v_*()`, `v_bind()` takes one Vue expression, a string, as written
  between `:prop="..."`'s quotes -- `v_bind("'large'")` for the text,
  `v_bind("1")` for the number; a constant is the R value itself, given
  with no `v_bind()`, and anything but a string is an error saying what
  to write. A bare name the page lacks, `v_bind("large")`, says in the
  console how to give the text.

* Vue's template syntax as R functions, as htmltools has its tags:
  `v_if()`, `v_else_if()`, `v_else()`, `v_show()`, `v_for(expr, key =)`,
  `v_slot()`, `v_html()`, `v_text()`, `v_once()`, `v_pre()`, `v_memo()`,
  `v_directive()` for one's own, and `v_bind()`, `v_model()`, `v_on()` in a
  template too (`el$space(size = v_bind("size"))` is `:size="size"`, an R
  value a literal); `vtags$` for Vue's built-in components
  (`transition`, `keep_alive`, `teleport`, `component`, `router_view` and
  the rest). Given unnamed, a directive is its attributes; nothing else in
  a template is touched, and backtick attributes work as before.

* Vue's reactivity for the page, in Shiny's shapes: `vue_ref()` (Vue's
  `ref()`, Shiny's `reactiveVal()`), `vue_reactive()`, `vue_computed()`
  and `vue_watch()`, read as `$vueRef.<id>`, `$vueReactive.<id>`,
  `$vueComputed.<id>` and in `setup()` as `shinyVue.useRef()` and the
  rest; `input = TRUE` reports one, `update_vue()` sets it.

* `$find(id)` in templates and statements is a component, to call its
  methods in the browser as `call_el()` does from the server:
  `on = list(input = v_on("$find('tree').filter($event)"))`. The table,
  tree, dropdown, scrollbar and image examples that called methods from
  the server do it in the browser now, live on the site.

* `on =` takes Vue's inline statements as well as `JS()` functions:
  `on = list(click = "$vueStore.ui.open = true")`, as `@click="..."` in a
  template; `v_on(statement, ns =)` is one in a module.

* Modules: `v_bind()`, `v_model()` and `v_on()` take `ns`, and evaluate
  their expression as written with the module's names -- `$inputs.size`
  its input, `$vueStore.ui` its `vue_store(ns("ui"))` -- as `input$size`
  is inside `moduleServer()`. A store defined twice on a page -- a module
  drawn twice that did not namespace it -- says so in the console.

* `vue_store()` is a Pinia store (Pinia 4.1.0, bundled), defined with
  Pinia's own parts: `state`, `getters` and `actions`, or a `setup`
  function. Templates reach getters and actions as they do the state
  (`$vueStore.cart.total`, `$vueStore.cart.add(1)`); a component's `setup()` gets
  the store with `shinyVue.useStore()`; `input` may name a getter;
  `call_vue()` runs an action from the server, its value as
  `input$<id>_<action>`. `update_vue()`, `outputs` and bookmarks work as
  before.

* `vueuse_dependency()` brings VueUse 15.0.0 -- the version Element Plus is
  built with, which it uses inside but does not expose -- as the global
  `VueUse`, for a component's `setup()`. The five component examples
  Element writes with it now do as Element's do: the statistic's total
  counts up (`useTransition`), the date and colour picker panels' divider
  turns horizontal when narrow (`useElementSize`), the typography and border
  pages read the sizes and radii from the theme (`useCssVar`).

* `vue_router()` gives a page vue-router, installed in every component's
  Vue app, with the route as `input$<id>` and `update_vue_router()` for the
  server. With it, `el_menu(router = TRUE)` and a breadcrumb step's `to`
  navigate, as Element Plus documents; they did nothing before, for want of
  a router. The menu's active item follows the route -- clicks, the
  browser's back and forward, the server. The route lives in the URL's hash,
  leaving the query string to Shiny's bookmarks, which restore it.
  `routes =` gives paths components of their own, rendered by a
  `<router-view>`, with the path's params as `input$<id>_params`;
  `guard = "server"` has every navigation ask the server first
  (`input$<id>_guard`, answered with `vue_answer()`: go, stay, or go
  elsewhere), `guard = JS()` a guard in the browser.

* `el_page(loading = TRUE)` covers the page with Element's own loading mask
  until every component has been drawn and Shiny is connected (10 seconds
  at most). `loading = FALSE` leaves it out; a page drawn by `renderUI()`
  never shows one.
* A page starts faster:
  * its theme is compiled once per machine rather than in every new R
    process: `el_page()` takes it from sass's cache, where bslib's own
    drawing compiled it again each time (1.5-2 s before the first page);
  * the default `el_theme()` ships compiled, for the bslib and sass on CRAN,
    so a machine that never drew it does not compile it either;
  * a component's dependencies are made once per session, and its options
    written by yyjsonr instead of jsonlite: 100 components are built in
    0.6 s, from 1.6 s.

## Bug fixes

* An argument R draws with -- a select's `multiple`, a dialog's `footer`,
  a carousel's `items` -- refuses a `v_bind()` with its reason, named with
  its function: "'multiple' of el_select() cannot follow v_bind() or
  v_model(): one value or an array picks the template." Twenty-three
  arguments failed instead with an unrelated error further on (a
  carousel's `initial_index`: "non-numeric argument to binary operator").
  What each argument is, is one registry now, and each help page has a
  "Binding" section written from it, naming the arguments that do not
  bind and why. The Vue layer's own functions refuse likewise: a
  `vue_app()` template or a `vue_store()` state given `v_bind()` was
  drawn with the binding dropped, saying nothing; a `vue_ref()` value
  followed it, where Vue's `ref()` holds a value and following an
  expression is `vue_computed()`. Items made in R -- `el_tab_pane()`,
  `el_collapse_item()`, `el_option()` and the rest -- refuse too: a bound
  pane label was written into the tab's id, a panel title shown as the
  expression's text. A component's frame -- `id`, `session`, `events`,
  `on`, `slots` -- refuses a binding by its own name.

* `el_tabs(editable =)` and `el_collapse(before_collapse =)` follow a
  `v_bind()`, as `?v_bind` promised of what a container's `update_*()`
  sets: they said R read them to draw the component. A bound `editable`
  binds closable and addable together, as an update's does; a bound
  `before_collapse` is the function itself, as upstream's
  `:before-collapse`. A test now holds every container's `update_*()`
  arguments to being bindable.

* `vue_watch()` and `vue_computed()` check their own `source` and `expr`
  and say so by those names; they were checked as `v_bind()`'s, and took
  an R value, a constant to watch.

* A bound argument no longer deep-watches and compares the value as JSON
  on every change: the value is the state's own object, so the component
  sees what changes inside it, and the bridge follows what the expression
  reads -- a table bound to thousands of rows costs no copy per change. A
  binding's names are made once, not at every evaluation.

* `el_infinite_scroll(on = list(load = ...))` is called: Element's infinite
  scroll is a directive and emits no `load`, so the handler waited on an
  event that never came. It is the directive's handler now, after the one
  reporting `input$<id>_load`, as upstream's `v-infinite-scroll="load"`.

* An `on` handler written as a function expression or a method path --
  `"(pattern, prefix) => ..."`, `"$vueStore.cart.add"` -- is called with
  all the event's arguments, as Vue's compiler does with `@search="..."`;
  it was run as a statement, and so never called. The test is Vue's own
  (`isMemberExpression`, `fnExpRE`), in R for `on` and in the bridge for
  `v_on(ns =)`.

* A `v_bind()` value reaches the component as it is, as upstream's
  `:prop="value"`: the bridge copied it as it copies what Shiny is sent,
  which dropped functions (a column's formatter), turned a `Date` into
  `{}` and a component (an icon) into nothing. The server's in-place
  changes to a bound field (`update_vue(insert =, set =)`, the table's
  row edits) change that component's own copy, never the state it
  follows.

* A `v_bind()` or `v_model()` the page cannot read -- a `$vueStore` it does
  not have, `$route` with no `vue_router()`, a path that runs through
  nothing -- said nothing: the field stayed unset and the page showed
  nothing, which reads as the component's own doing. It now says so once in
  the console, naming the store or the router that is missing -- once the
  page has drawn what it starts with, and at a few quiet moments after, so
  a store or a router a `renderUI()` draws later is waited for, not
  reported; one that comes later still is said missing "(yet)", by its full
  id, a module's prefix included.

* A `vue_router()` that reaches the page after components using it have
  mounted -- drawn later than them, inserted on a click -- names them: Vue
  installs a plugin at mount, so their templates never see `$route`, and
  the router was silent about it. Components using no router are not
  named, and a `v_bind()` of `$route` follows a router drawn later. A
  component whose child uses the router -- `vue_app(components =)` with a
  `<router-link>` -- is named too.

* `v_bind()` given a function -- a tree's `render_content` -- set it: the
  bridge compared the function with the unset field as JSON, where both
  are nothing, and kept the field unset.

* `template()` takes `v_on()`, `v_if()` and the other directives, as a
  slot is a template.

* In the articles, a template's `$find(id)` finds a component by the id
  its example gave it, as `v_on()`'s does: the tree's "Custom node
  content" example is live, no longer a screenshot of an app.

* A `vue_app()` placed inside an Element component built as a Vue app --
  `el_scrollbar()`, `el_splitter_panel()`, a popover's body and the like
  -- never mounted: it was left in the component's template, where Vue
  drops its `<script>`s, and nothing said so. It is now an island of the
  component, as Shiny's own inputs and outputs already were (since 0.3.0).

* A locale reaches the dates too. Element Plus's date and time components
  take the week's first day and the names of months and days from Day.js,
  whose locale, as Element Plus's guide says, has to be loaded and set apart
  from Element's own: `el_page(locale = "zh-cn")` showed a Chinese picker
  whose week began on Sunday and a `format = "MMMM"` month in English. The
  locale now sets Day.js's as well, from Day.js 1.11.20's files, bundled
  (Kurmanji and Malagasy have none).
* Clearing a select now reports `NULL` to the server. Element sets a
  cleared select to `undefined`, which JSON has no form for, so the update
  was never sent and `input$<id>` kept the value the user had just cleared.
  Any component's value, store field or `shinyVue.useInput()` that becomes
  `undefined` now reports `NULL`, as an empty selection does.
* `value_on_clear = JS("null")` makes a cleared select, cascader, picker
  or input number hold `null`, as Element documents. Every optional prop
  was bound through `x === null ? undefined : x`, so `null` became
  Element's default. Props now bind as one group per component,
  `v-bind="$optional('<tag>')"`, where unset (`NULL`, `NA`) is the default
  and `JS("null")` a `null`; the pages are smaller too (`el_select()`'s
  from 5757 characters to 4400).
* `update_el_*()` checks an enumerated argument as the UI function does:
  `update_el_button(type = "primay")` is an error, as `el_button(type =
  "primay")` is, where it was sent and silently ignored (`type` and
  `size` of the alert, avatar, button, date picker, image, input,
  progress and tag). `update_el_tree_select(data =)` sends a data frame
  as rows, as `el_tree_select()` does, not as columns.

## Documentation

* Thirty more of the site's examples run in the page, as upstream's do,
  instead of being pictures of an app: mention's remote options, infinite
  scroll, dynamic tabs and tags, a form's items and alignment, the config
  provider's language, lazy trees and tree selects, a table's search and
  rows, table-v2's sorting, sticky rows and filter, and upload's (posting
  to upstream's mock service). Where upstream draws a list of items with
  `v-for` -- tabs, form items, tags -- the example is a `vue_app()` with
  `el$` tags, as upstream's template.

* `tools/external-props.csv` lists Element's props that need something
  outside Element to work -- a router, a locale, Day.js's tokens, a Date or
  an element from text -- with how the package gives each and the test that
  shows it working in a browser; `tools/external-props.py` finds them in
  Element's docs and lists any it does not. `el_menu(router = TRUE)` had
  arrived and done nothing, unseen by API coverage and prop reach.

* A "Performance" article: where a page's starting time goes, what the
  package does about it, `persistent = FALSE` per component with its
  measured gain, the lazy and virtual options, and deploying an app's own
  theme with its `app_cache/sass`.

# shiny.element 0.3.1

A smaller package, ready for CRAN, and the fixes and additions since
0.3.0: each level of a cascader's path as an input, `on` on any event,
`el_form_field(options =)`.

## New features

* `el_cascader(level_inputs =)` and `el_cascader_panel(level_inputs =)`
  report each level of the path as an input of its own, under the ids
  given -- `level_inputs = c("compound", "study", "analysis")` gives
  `input$compound`, `input$study` and `input$analysis` beside the path in
  `input$<id>`; in a module, `ns(c(...))`. They follow the path on load,
  when the user picks and when `update_el_cascader()` sets it, and each
  notifies its observers only when its own level changes. `NULL`, the
  default, reports the path alone.

* The installed package is smaller, 4.3 MB where it was 5.4 MB, with
  nothing given up a page uses:
  * Element Plus's eleven locales used most (English, Chinese, Japanese,
    Korean, French, German, Spanish, Portuguese, Russian) stay files; the
    other 56 are packed in one archive and taken out into the session's
    temporary directory the first time one is used. `el_locales()` still
    lists all 67.
  * Vue's development build (`el_page(dev = TRUE)`) is in the package's
    sources but not in the package built for CRAN, which loads it from the
    unpkg CDN.
  * The Forms, Dashboards, Putting Components Together and "What works"
    articles are on the website only, no longer vignettes.

## Bug fixes

* `el_form_field()` takes `options`, Element's name for the choices, as
  `el_select()` does. Given before, it went through `...` to the select
  as its own `options` prop -- records with no value or label -- and the
  dropdown opened onto blank entries; the Forms article's examples wrote
  it so. `tools/article-shots.R` now opens every dropdown of every example
  and reports blank options.
* `el_cascader(value =)` and `update_el_cascader(value =)` given a path of
  one level -- `"c1"`, with `checkStrictly` -- sent it as a string rather
  than an array, which `level_inputs` read as no path.
* `on` given an event the component handles itself -- `change` on
  `el_cascader()`, `el_select()`, `el_input()`, `el_date_picker()`,
  `el_slider()` and the other value components, `select` on `el_menu()`,
  `node-click` and `check` on `el_tree()`, `selection-change` on
  `el_table()`, 24 in all -- wrote both handlers into one attribute Vue
  could not compile, and the component did not mount. Both now run, the
  component's own first.

## Documentation

* `use_element()`'s example runs as it stands, and `el_calendar_events()`
  has one. Like `el_table_data()`, it reads the data the server keeps for
  a data component; both now read it alike, rather than the calendar's
  through the table's.
* An "Architecture" article draws the two layers: the Vue layer, from
  `vue_app()` to the browser and back, and the Element layer on top of it --
  its kinds of component, the events registry, updates and containers.
* Examples put back what they change: the sales dashboard restores `par()`
  after its plot, and `el_locale_dependency()`'s example the `options()` it
  sets. The title and description write 'shiny' as the package is named.

# shiny.element 0.3.0

The Vue layer, reviewed against vueR, vuer, reactR, shiny.react and
shinyreact for three things: all of Vue, all of Shiny and shinyjs, and
libraries other than Element built on it.

## Breaking changes

* Updates and method calls are sent with the flush, as Shiny's own
  `update*Input()` are -- after the outputs the same observers
  recalculated -- where they were sent at once: every `update_el_*()`,
  `call_el()`, `update_vue()`, `call_vue()`, `el_load_children()` and
  `vue_answer()`. A component an observer re-renders and updates now gets
  the update once drawn; before, the update reached the component being
  replaced and was lost. An update made before a long computation in the
  same observer shows after it, as Shiny's do: `flush_vue()` sends it at
  once. `update_el_progress()` is still sent at once, as `withProgress()`
  is.
* The methods the package generates to forward events are `svEmit*` and
  `svOn*` (were `elEmit*`, `elOn*`), as they now belong to the Vue layer.

## New features

* `flush_vue({ ... })` sends the updates made in it, and those queued
  before, at once; `flush_vue()` alone sends what is queued.
* `el_button(task = TRUE)`: a task button, as bslib's
  `input_task_button()` -- Element's loading state from the click, set in
  the browser, until the server has handled the click, or, bound with
  `bslib::bind_task_button()`, until an `ExtendedTask` is done. It speaks
  bslib's protocol, so bslib's own server code drives it; folded into a
  tooltip it works too.
* Shiny UI inside a Vue template -- an input, an output, an htmlwidget, a
  `conditionalPanel()`, a component of this package -- is kept out of
  Vue's compiling and moved into place, so `v-if` and `v-for` can show and
  hide it: it keeps its binding and the user's input, and an output hidden
  this way waits, as one in a hidden tab does. Before, it lost its binding
  once Vue drew it again, an htmlwidget lost its data, and a component
  function in a `vue_app()` template broke the template.
* `update_vue(insert =, replace =, delete =, at =, key =)` changes a list
  field in place, by position or by a key field, and `update_vue(set =)`
  sets values by path (`"items[3].done"`): a long list or a deep object is
  not sent whole. The table's and the calendar's `insert`, `replace` and
  `delete` are built on it.
* `vue_app(type =, rate =)`: an input handler and a rate policy for the
  value, as Shiny's inputs and `el_widget()` have.
* `vue_app(events =, on =)`: events of the template's root forwarded as
  `input$<id>_<event>`, and handlers of one's own -- the machinery Element's
  components use, now in the Vue layer for any library.
* `vue_app(use = JS("{ install(app) { ... } }"))`: a plugin written in R,
  the way to reach `app.config`.
* Templates read `$inputs.<id>` (another input's value), `$errors.<id>` (a
  data output's error) and `$busy` (the server working), beside
  `$recalculating.<id>`.
* Composables for `setup()`, as shinyreact's hooks:
  `shinyVue.useInput(name, initial)`, `shinyVue.useInputValue(name)`,
  `shinyVue.useOutput(id)` (its `value`, `recalculating` and `error`) and
  `shinyVue.useBusy()`.
* Input messages to a component folded into another -- which has no
  binding of its own -- reach it.

## Documentation

* "Shiny integration": when an update arrives and `flush_vue()`, task
  buttons, changing data in place, what a template can read of Shiny, the
  composables, Shiny UI inside a template.

# shiny.element 0.2.0

## Breaking changes

Not yet on CRAN, so the API may still move without a deprecation; from the
first CRAN release on, a change like these goes through one first.

* Components report their value, the user's deliberate actions and the
  server's requests; Element's other events only when asked for. A typed
  character, a hover, a focus or a dropdown opening each sent a message to
  the server, and most apps never read them: an input, a select, a slider,
  a date picker and a tooltip sent 66 messages for one ordinary use, 3 of
  them read; they now send 3. Ask for an event with the component's
  `events`, by Element's name in snake_case -- `el_tree(events =
  "node_drop")` reports `input$<id>_node_drop`. Code reading an event
  input that is no longer reported unasked -- `input$x_focus`,
  `input$x_visible_change`, a dialog's `input$x_open` -- needs it asked
  for.
* `el_on()` is gone: `el_table(events =)` does what it did, the input
  always `input$<id>_<event>` -- a name of one's own was reported outside
  a module's namespace.
* `el_tree()` takes Element Plus's names: its field map is `props =
  list(label =, children =, disabled =, isLeaf =, class =)`, as
  `el_tree_select()` and `el_tree_v2()` take it, where it was
  `label_field`, `children_field`, `disabled_field`, `is_leaf_field` and
  `class_field`; its keys are `default_expanded_keys` and
  `default_checked_keys`, as `el_tree_v2()`'s, where they were `expanded`
  and `checked` -- in `update_el_tree()` too, which can now change `props`.
  `input$<id>_checked` is unchanged.
* Element Plus's names where they differed for no reason:
  `el_menu(default_active =)`, as Element's `default-active`, was
  `active`; `el_upload(data =)`, Element's `data`, was `extra_data` -- the
  fields Element's own request sends with `action`, which Shiny's upload
  does not send; `input$<id>_close` of `el_tag()` and `el_alert()`,
  Element's `close` event, was `_closed` (a dialog's `_closed` is
  Element's `closed`, after the animation); `input$<id>_page_size` of
  `el_pagination()`, as its `page_size`, was `_size`; and `el_tour()`'s
  open state is `visible`, as the dialog's, drawer's, tooltip's and
  popover's, where it was `open`. The `update_el_*()` functions follow.

## New features

* `el_events()` lists every input a component reports -- its value, its
  requests, the events it reports unasked and those it can be asked for --
  from one registry, which also checks each component's `events` (a name
  it does not have is an error listing them) and writes each help page's
  "Shiny inputs" table.
* `on`, on every component: a handler of your own for any event --
  Element's, or a DOM event with Vue's modifiers -- as DT's `callback` and
  reactable's `onClick` let one. `on = list("keyup.enter" =
  JS("function(report, e) { report('enter', e.target.value); }"))` reports
  `input$<id>_enter`, namespaced in a module as the id is. An event the
  component reports too runs both.
* A keyboard event sends its key, `list(key, code, ctrl, shift, alt,
  meta)`, rather than `TRUE`.
* `el_tabs()` and `update_el_tabs()` take `value` as well as `selected`,
  as `el_select()` does.

## Bug fixes

* A config provider inside another takes what it leaves unset from the
  outer one -- a card's shadow, the size of a component drawn later.
* `insert_el_tab()` inserts the pane into tabs whose id has a dot or a
  colon, as Shiny's ids may: the selector was not escaped.
* A component folded into another keeps its id where Element puts it --
  a button's `<button>`, a select's or an input's `<input>`.

## Documentation

* Two more apps in `inst/examples/combinations/` and the "Putting
  Components Together" article: awkward ids and values (dots and hyphens,
  markup and non-ASCII labels, numeric and empty values, 3000 options) and
  a long-running app (180 components, `insertUI()`/`removeUI()` and
  redraws leaving no dropdown behind, a dropped connection). A select in a
  space needs a width, as in Element.
* The "Shiny integration" article explains which events reach the
  server, `events`, `el_events()` and `on`; updates to an output not yet
  drawn are dropped, as Shiny's are.
* Tests: every `update_*()` reaches the namespaced id in a module; a
  bookmark restores components folded into others and in modules.

# shiny.element 0.1.0

First release.

## Element Plus

Built on Element Plus 2.14.7 and Vue 3.5, bundled; the development versions
built on Element UI 2.15.14 and Vue 2.7 are tagged `v0.1.0-vue2`. The
"Migration from Element UI" article lists what changed for code written for
them. In short:

* Each component is its own Vue application, made with `Vue.createApp()`:
  one that fails to mount leaves the rest of the page working, and a
  component Shiny removes is unmounted.
* Every component Element Plus documents is wrapped -- 1435 of its
  attributes, 222 events, 151 methods and 233 slots, all of them, each
  attribute bound to Element Plus's own prop and each method run in a
  browser test -- with the
  components new in Element Plus: `el_input_otp()`, `el_input_tag()`,
  `el_segmented()`, `el_select_v2()`, `el_mention()`, `el_tree_select()`,
  `el_tree_v2()`, `el_table_v2()`, `el_color_picker_panel()`,
  `el_date_picker_panel()`, `el_check_tag()`, `el_anchor()`, `el_tour()`,
  `el_image_viewer()`, `el_countdown()`, `el_affix()`, `el_space()`,
  `el_scrollbar()`, `el_watermark()`, `el_text()`, `el_avatar_group()`,
  `el_splitter()`, `el_config_provider()`.
* Icons are Element Plus's SVG components, by name (`"Search"`); Element UI's
  class names (`"el-icon-search"`) are read as the same icon.
* Sizes are `"large"`, `"default"` and `"small"`; date formats are day.js's
  (`"YYYY-MM-DD"`), with Element UI's tokens converted.
* Themes are CSS variables set on the page: nothing compiled, no sass.
* The default language is English, with Element Plus's 67 locales bundled.
* The website follows element-plus.org: its overview, its component groups
  and pages, each demo in R, its API tables beside the R names, and its
  guides -- design, installation, i18n, theming, dark mode, custom defaults,
  transitions -- from R.

## What Element Plus writes in JavaScript, from R

* `JS()` code is evaluated in the browser wherever Element Plus takes a
  value: a VNode built with `Vue.h()` as a message box's or notification's
  message, a space's spacer, a table-v2 column's `cellRenderer`.
* `el_table_v2(methods =)` gives its slot templates functions of your own,
  so upstream's row and header renderers port across; `auto_resize = TRUE`
  is Element Plus's `el-auto-resizer`; `update_el_table_v2()` replaces its
  rows and columns from the server.
* `$setInput(name, value)` in any template is Shiny's `setInputValue()`.
* `virtual_ref` (tooltip, popover, dropdown) is a CSS selector, looked up in
  the browser, including for a target the server draws later; one matching
  several elements gives them a single popup that follows the pointer.
* `el_tooltip()`'s `trigger` is Element Plus's own -- how it opens -- and
  the element it describes is `reference`, as for `el_popover()`.
  `el_popconfirm(popconfirm_width =)` sizes the prompt. Popover and
  popconfirm take the tooltip's other attributes through `...`.
* `el_load_children(reject = TRUE)` fails a lazy load, so the node can be
  loaded again; `el_tree_select()` loads lazily from the server as
  `el_tree()` does. `el_tree(class_field =)`, `el_tree_v2(props =)`,
  `el_select(props =)`, `el_select_v2(props =)`, `el_segmented(props =)` and
  `tag_tooltip` are new. `el_tree_node()` names a tree's node for
  `call_el()`.
* `el_page(dev = TRUE)` loads Vue's development build, which is bundled:
  until now it loaded the production build either way, so Vue's warnings
  never reached the console the tests read.

## A Vue layer, usable on its own

The bridge every component is built on is exported, and knows nothing of
Element: write a Vue 3 component in R with Vue's own options and use it as a
Shiny input.

* `vue_app()` -- a component: `template`, `data`, `methods`, `computed`,
  `watch`, `emits`, `setup`, `components` and the lifecycle hooks under
  Vue's names (multi-word ones also in snake_case), plus `id`, `input` (the
  field that is `input$<id>`; several for one value) and `use` (Vue's
  `app.use()`, any plugin with its options). `$emit()` of an event in
  `emits` arrives as `input$<id>_<event>`, several arguments as a list.
* `render_vue_data()` -- an output that sends a component's data, not
  markup, after shinyreact's `reactive_output()`: the server renders fields
  by name, `list(mean = 1, sd = 2)`, and the components following the
  output (`vue_app(outputs = "stats")`, `vue_store(outputs =)`) set them,
  as `update_vue()` would -- fields declared in `data`, as Vue tracks no
  others. It waits while its component is hidden, as outputs do, and
  `$recalculating.<id>` tells the template while it runs. One output can
  feed several components, or a `vue_store()` they share. It,
  `render_vue()` and `render_el_table()` can be cached with `bindCache()`
  and wait for a promise (an `ExtendedTask`'s result); a cached table
  output still sends each page only what changed for it.
* `vue_component()` -- a child component for `components =`, under its name
  as written or in kebab-case (`todo_item` is `<todo-item>`); the
  dependencies its template carries come with it.
* `vue_store()` -- state shared by components, `$store.<id>` in every
  template, reported to and set from the server on request.
* `vue_output()` / `render_vue()` -- like `uiOutput()` / `renderUI()`, but a
  render that changes only a component's data updates it in place, keeping
  the user's sort, ticks and open tabs. A component given another id is
  another component, and renders afresh.
* `update_vue()`, `call_vue()`, `vue_answer()` -- set fields (`value` for
  the input), run methods, answer a component that asked the server; they
  reach `setup()` state too, and bookmarks restore it.
* Element is now one plugin among others: a component gets Element Plus
  through `use`, so a Vue component of your own on the same page does not.
  `el_widget()`'s `report` is now `input` (with `emits` for the rest);
  `el_call()` is `call_el()`; `update_vue_data()` is `update_vue()`.
  `options(shiny.vue.dev = TRUE)` loads Vue's development build, as
  `shiny.element.dev` does.

## Breaking changes

Before this first release the API is still allowed to move; from the first
CRAN release on, a change like these goes through a deprecation first.

* `el_call()` is `call_el()`, `update_vue_data()` is `update_vue()`, and
  `el_widget(report =)` is `input =`.
* `insert_el_tab()`'s `name` is `tab`, which also takes an `el_tab_pane()`.
* `el_table_config()` is gone: `el_table()` takes a data.frame as it is, and
  `el_table_column()` writes the columns.
* Update functions take `NULL` as "leave it", as Shiny's do; `NA` returns a
  prop to Element's default.
* A table in an app is an output: `el_table_output()` and
  `render_el_table()`. `input$<id>_selection_rows` is the selected row
  numbers, and `input$<id>_selection_change` the selected rows, `data[rows,
  , drop = FALSE]` of the data shown; `input$<id>_selected` and
  `input$<id>_selected_rows` are gone. A table reports five of Element's
  events unasked -- `selection-change`, `current-change`, `sort-change`,
  `filter-change`, `expand-change` -- and the others when asked, with
  `el_table(events =)` or `el_on()`.

## Items as functions

The parts Element Plus writes as child tags have constructors, as bslib has
`nav_panel()` and `accordion_panel()`: `el_tab_pane()`, `el_collapse_item()`,
`el_timeline_item()`, `el_descriptions_item()`, `el_carousel_item()`,
`el_step()`, `el_breadcrumb_item()`, `el_dropdown_item()`, `el_tour_step()`,
`el_anchor_link()`, `el_menu_item()`, `el_sub_menu()`, `el_menu_item_group()`,
`el_option()`, `el_option_group()`, `el_table_column()`,
`el_table_v2_column()` and `el_skeleton_item()`. Each takes the child's own
attributes as arguments -- documented, completed by the editor, checked --
and returns the item its parent's argument takes, so
`el_tabs(tabs = list(el_tab_pane("One", ...)))` and the plain list it
replaces draw the same, and update functions take items too. A timeline
entry's `hide_timestamp` is new. `insert_el_tab()` takes an
`el_tab_pane()`, as bslib's `nav_insert()` takes a `nav_panel()`; its
`name` argument is now `tab`.

## Behaviour closer to Element Plus

* A dialog or drawer keeps focus inside while open, as Element Plus's focus
  trap does -- the topmost one, when one is opened over another -- and one closed straight after opening no longer reports
  `opened`.
* Tabs pass over disabled tabs with the arrow keys, a disabled tab cannot
  be closed, and Enter on the "+" adds one.
* An upload's file field no longer appears as an extra `input$<id>_elfile`.
* An update giving one value for a field that holds several -- a multiple
  select's selection, a checkbox group's, a table-v2's expanded rows --
  sends it as a list of one, not a bare value.
* Releasing an interrupted upload warns, once, if Shiny's internals it
  relies on have moved.
* `el_calendar()` draws Element Plus's own day cell; it used to fill it with
  a template of its own and colour every `.is-selected` on the page.
* `el_row(justify =, align =)` apply without `type = "flex"`, Element UI's
  switch, as Element Plus's row is always flex; a guttered row's columns
  are marked `is-guttered`.
* A fullscreen dialog fills the screen: its width and top are left to
  `is-fullscreen`, as Element does, where they made it half the width. A
  header with a close button is padded clear of it (`show-close`).
* `el_switch(active_color =, inactive_color =, border_color =)` work again,
  as Element Plus's CSS variables: it dropped the props.
* Two components in one popover (or any wrapper) no longer show the second
  one's label on both: renaming their fields apart renamed some twice.
* A timeline entry whose content is tags -- `el_card()` -- is drawn as
  markup, where it showed its HTML source.
* `el_carousel_item(style =, class =)`: a slide's own height, which a
  carousel of `height = "auto"` takes, as upstream's example sets it.
* Containers are Element's own elements -- `<section>`, `<header>`, `<main>`,
  `<aside>`, `<footer>` -- with their sizes as its CSS variables; a side
  tab header is laid out in a column, the "+" is Element's, and the active
  tab's bar spans its label alone.
* A component folded into another -- a button in a group or a space, a
  select in an input's slot, a panel in a splitter -- answers to its own id
  again: its `update_el_*()` and `call_el()` reach it through the
  instance that took it in, where they were dropped with a warning.
* Element's own inner inputs are no longer bound by Shiny: it gives them
  ids for their labels, and each input, select and picker on a page
  reported a stray `input$`el-id-...``.
* A multiple select's one choice -- `el_select(multiple = TRUE, selected =
  "a")`, `el_select_v2()`, an update -- is a selection of one; it showed
  nothing selected.
* A datetime picker keeps its time: `value_format` defaults to
  `"YYYY-MM-DD HH:mm:ss"` for `"datetime"` and `"datetimerange"`, and the
  box shows Element's format for the type (`format = NULL`), where both
  were `"YYYY-MM-DD"`. `update_el_date_picker(format =)` is new.
* A form inside a container keeps working: renaming its fields apart turned
  `v-model` into a directive Vue could not resolve.
* `el_form_item()` puts several fields under one label, in columns, each
  with its own rules, as Element's examples nest them. Form fields can be
  `"select-v2"`, `"segmented"`, `"input-tag"`, `"mention"` and
  `"mention-textarea"`; radio and checkbox groups take `button = TRUE` and
  `border = TRUE`; `report = TRUE` reports a field as it changes, as
  `input$<form>_<prop>`. `update_el_form(label_position =)` is new. Radios
  and checkboxes take their value as Element Plus's `value`, not `label`.
* A config provider's settings reach what is inside: `button` (`type`,
  `plain`, `round` left `NULL` now), `link`, `card` (its shadow), `dialog`
  (`align_center`, `draggable`, `overflow`), `locale` (by code, updatable);
  a destroy-on-close dialog inside one keeps its content.
* Updates for every setting that can change: `update_el_space()`,
  `update_el_splitter()`, `update_el_splitter_panel()`, `update_el_text()`,
  `update_el_watermark()`, `update_el_scrollbar()`, `update_el_anchor()`,
  `update_el_affix()`, `update_el_tree_v2()`, `update_el_avatar_group()`,
  `update_el_button_group()`, `update_el_config_provider()`; and more of
  them in `update_el_tabs()` (position, type, closable, addable, stretch),
  `update_el_collapse()`, `update_el_dialog()`, `update_el_drawer()`,
  `update_el_descriptions()` (size, label width), `update_el_mention()`
  (options, so a search can be answered), `update_el_skeleton()`
  (animated, count) and `update_el_table()` (`loading_options`).
* `el_table(loading_options =)` sets the mask's text, spinner, svg and
  background, Element's `element-loading-*`.
* `class` and `style` on the component itself, as Element passes them to
  its root: `el_button()`, `el_card()`, `el_avatar()`, `el_image()` (whose
  `fit` needs a box), `el_menu()`, `el_skeleton()`, `el_divider()`.
  `el_card(body_style =)` takes Element's camelCase names.
* A dropdown's trigger given as a tag is the trigger itself, where it was
  wrapped in a span that took its focus and aria attributes.
* `input$<id>_search` of a mention is `list(pattern, prefix)`.
* An `id` that is not a string is refused with an error: a component given
  first to `el_result()`, `el_empty()` or `el_skeleton()` -- whose first
  argument is the id -- vanished without one.
* `el_link(type =, underline =)` left `NULL` follow a config provider.
* Components put together, as an app does, work as they do alone:
  - folded in at different depths -- a tooltip's button beside a select in
    a space -- they no longer fail to build with "Two components inside the
    same wrapper both declare ...";
  - folded in, a component keeps its id in the page, on the component
    itself, for CSS and `shinyjs`;
  - a component drawn later inside a config provider -- by `renderUI()` --
    takes its settings and follows their updates; the provider's own
    settings no longer read a child's fields of the same name;
  - a component in a slot of a folded component -- a select in an input's
    prefix, inside a provider -- keeps its methods and reports on load;
  - two trees, forms, uploads, carousels or calendars in one wrapper each
    keep their own methods: `call_el()` on one reached the other;
  - tabs drawn hidden -- in a closed dialog, drawer or panel -- measure
    their active bar once shown;
  - a tree's checked keys are reported after `call_el(..., "setChecked")`
    as after a click.

## Documentation, after Element's own

The website follows Element's documentation: a page per component, in
Element Plus's groups and order (Basic, Configuration, Form, Data,
Navigation, Feedback, Others),
each with Element's demos written in R -- live where they need no server,
a screenshot of the running app where they do -- and Element's API tables
with where each attribute, event, method and slot is in R. The guides cover
what Element's documentation does not: forms and validation, Shiny
integration (events, methods, modules, bookmarking, data from the server,
components of your own), theming and languages, and what differs from
Element in a browser.

Each demo is upstream's whole: its controls too -- the radio buttons that
resize, the switches that toggle, the buttons that open a preview -- as a
Shiny app whose server does what upstream's script does, each checked in a
browser (`shot_expect` in `tools/article-shots.R`) for doing it.

## Components

Every component Element Plus 2.14.7 documents is wrapped, services included,
with every documented attribute, event and slot reachable from R and every
method callable by name -- measured by `tools/api-coverage`, not counted by
hand. Tabs, collapse, dialog and drawer are reimplemented as markup so the
components inside them stay connected; the "What works" article lists where
they differ from Element's own.

* **Input** — `el_input()`, `el_input_number()`, `el_select()`,
  `el_radio_group()`, `el_checkbox_group()`, `el_switch()`, `el_slider()`,
  `el_rate()`, `el_date_picker()`, `el_time_picker()`, `el_time_select()`,
  `el_color_picker()`, `el_cascader()`, `el_cascader_panel()`, `el_upload()`,
  `el_autocomplete()`, `el_transfer()`.
* **Display** — `el_table()`, `el_tag()`, `el_progress()`, `el_alert()`,
  `el_badge()`, `el_card()`, `el_calendar()`, `el_tree()`, `el_timeline()`,
  `el_carousel()`, `el_icon()`, `el_link()`, `el_divider()`, `el_avatar()`,
  `el_image()`, `el_tooltip()`, `el_popover()`, `el_popconfirm()`.
* **Navigation** — `el_menu()`, `el_tabs()`, `el_steps()`, `el_pagination()`,
  `el_dropdown()`, `el_breadcrumb()`, `el_page_header()`, `el_backtop()`,
  `el_infinite_scroll()`.
* **Containers** — `el_collapse()`, `el_dialog()`, `el_drawer()`, `el_form()`,
  `el_row()`, `el_col()`, `el_container()`, `el_header()`, `el_aside()`,
  `el_main()`, `el_footer()`.
* **Feedback** — `el_message()`, `el_notification()`, `el_message_box()`,
  `el_loading()`, `el_loading_close()`.
* **Helpers** — `el_page()`, `el_theme()`, `use_element()`,
  `df_to_tree_data()`, `df_to_cascader_options()`, `el_form_validate()`.

Most components have a matching `update_el_*()` for server-side updates, and
report their value through `input$<id>` like any other Shiny input.
As with Shiny's own `update*Input()`, a value set from the server is reported
back through `input$<id>` too.

`el_page()` themes the page around the components with `el_theme()`, a bslib
theme carrying Element's colours, font and control sizes, so Shiny's own
inputs and outputs match the Element ones beside them. `theme = NULL` leaves
Shiny's plain Bootstrap. Bootstrap's dark mode -- bslib's
`input_dark_mode()` -- turns Element Plus's with it, and bslib's `tooltip()`
and `popover()` take a component as their trigger.

Events that fire on every frame -- a scroll, a slider or splitter drag, a
tree node dragged over, a colour picked in the panel -- reach the server at
most every 200 ms, the last one always, so it hears where the scroll or the
drag ended.

Tabs can be added and removed from the server (`insert_el_tab()`,
`remove_el_tab()`) or by the user (`editable = TRUE`), and a lazy pane binds
its content when first shown. Messages and notifications given an `id` can be
closed by it (`el_message_close()`, `el_notification_close()`).

## Tables

A table is an output in an app, as DT's and reactable's are:
`el_table_output("tbl")` in the UI, `output$tbl <- render_el_table(el_table(data
= ...))` in the server. Rendered again, it is patched in place: the same
rows keep the user's ticks, sort and open rows. Its inputs are named after
the output:

* `input$tbl_selection_rows`, the selected row numbers, integers -- after
  Element's `getSelectionRows()`. It goes into bookmarks, and a bookmarked
  selection is ticked again. `input$tbl` itself is left free: Element's
  table has no value of its own.
* `input$tbl_selection_change`, the selected rows as R subsets them,
  `data[rows, , drop = FALSE]`: factors, Dates and row names kept, the
  input handler subsetting the data the server keeps.
* `input$tbl_current_change`, `_sort_change`, `_filter_change` and
  `_expand_change`, always; Element's other events -- `row-dblclick`,
  `cell-click` and the rest -- when asked, with `el_table(events =)` or
  piped, `el_table(...) |> el_on("row-dblclick")`, under Element's name in
  snake_case or an input of one's own (`el_on("cell-click", input =
  "picked")`).

`el_table_column(editable =)` edits a column's cells in place, in
Element's input, input-number, select or date picker: a double click opens
the editor, Enter or leaving it commits, Escape abandons, Tab moves to the
next editable cell. The edit is shown at once, applied to the server's copy
of the data, and reported as `input$<id>_cell_edit`, `list(row, column,
value, old)` with the column's type. Nothing Excel does beyond that --
ranges, copy and paste, fill, undo -- is attempted.

A table output sends its markup once: rendered again with the same columns
and options, it sends only the data that changed, as JSON. While Shiny
recalculates it, Element's loading mask covers it in place of Shiny's
fading (`el_table_output(loading = FALSE)` for the fading).

`update_el_table(insert =, replace =, delete =)` changes a few rows and
sends only those; the server's copy of the data changes as R would change
it, and `el_table_data()` reads it, reactively. Rows not touched keep their
ticks and open state.

`el_table()` returns the table's specification, drawn when placed, as an
htmlwidget is; without Shiny -- R Markdown, Quarto, the site -- it is
placed as it is, with no id.

`el_table()` columns may carry a `cell` template, drawn once per row with
`scope.row` in reach -- a status tag, a progress bar, a column of buttons --
and a `type` of `"index"` or `"expand"`. A button in a cell reports with
`rowAction('edit', scope)`, setting `input$<id>_edit` to the row's number
and the row. `loading` shows Element's loading mask, from the server too.

`el_table()` draws no column borders by default, as Element does; pass
`border = TRUE` for them.

`update_el_table(data =)` keeps the columns the table was created with.
It used to re-infer them from the new data, discarding every label,
formatter and template.

A column's `header` is a template, as its `cell` is: a search box, a
button, any component in the header cell. Group headers nest as deep as the
columns given (they stopped at two levels below the top).

Every `update_el_*()` takes each argument of its component that can change
once it is drawn, under the same name -- `update_el_table(stripe =,
table_layout =)`, `update_el_select(multiple =, filterable =)`,
`update_el_input(maxlength =)`, about 900 in all -- each documented on its
help page, inherited from the component's. `NULL` leaves one as it is, as
in Shiny's updaters; `NA` returns it to Element's default. A test keeps
every argument held in a component's data reachable this way. The
containers drawn as markup (tabs, collapse, dialog, drawer) and the
wrappers (tooltip, popover) keep their own updaters. Each update function is documented on its component's page, as bslib
documents `update_switch()` with `input_switch()`: one argument, one
description.
`call_el()` reaches a table-v2 with `auto_resize = TRUE`; it used to reach
the resizer around it.

A data.frame inside the data -- a row's own rows, a cell of a list column
-- is rows too, and a list column's cell is its value rather than a list of
one.

The table, table-v2 and calendar pages show Element Plus's demos with
Element Plus's data; where a demo changes the component as it runs, the R
version is an app whose server does it.

## Dashboards

A new article builds whole apps: Element's own admin-layout example rebuilt
in R, a sales overview, and an orders admin page with search, row actions,
server-side sorting and paging, an editing dialog and confirmed deletes.
Each is also in the installed package, under `examples/dashboards/`.

## Shiny modules

UI functions no longer namespace their `id` from the reactive domain they
are built in; inside a module, wrap the id in `ns()` as for any Shiny
input. Built by `renderUI()` in a module's server, a component used to be
namespaced twice -- `ns("x")` became `"mod-mod-x"` -- and never reported.
Their `session` argument is deprecated; a session passed to it still
namespaces the id, with a warning. `update_el_*()` and the other server
functions are unchanged: they namespace the bare id, as `update*Input()`
does.

## Without Shiny

Components work on a page with no Shiny behind it -- R Markdown, Quarto, a
saved HTML file: they render and respond to the user, with nowhere to
report to. Every call into Shiny is guarded, the tabs, collapse, dialog and
drawer bind themselves when Shiny is absent, and the scripts bring their own
jQuery. The website's examples are live components built this way, with a
screenshot only where an example needs a server.

## On any page

Every component carries Vue and Element Plus, as Shiny's inputs carry
selectize: on `fluidPage()`, `navbarPage()` or a bslib page with no
`use_element()` they used to stay bare `<el-*>` tags. `use_element()` and
`el_page()` now give what belongs to the page -- the theme Element follows,
its locale and global config, the feedback handlers, Element from the CDN.
Should Element still be missing -- a CDN that cannot be reached -- the
console says so rather than blaming the tags' place.

## Components rendered by `renderUI()`

A component whose type first appears through `renderUI()` or `insertUI()`
now hears `update_el_*()` and `call_el()`. Their handlers registered only on
`shiny:connected`, which had already fired by the time such a component's
script arrived, so every update to it went nowhere without a word.

## Raw Element tags

`el$` tags are documented for what they are: markup for inside a component
-- `el_widget()`, `template()`, slots, table cells, a wrapper's trigger. At
the top level of a page nothing compiles them; the browser console now says
so instead of leaving bare text.

## A calendar of events

`el_calendar(events =)` draws each day's events as Element's tags: a
`date`, as Element names a cell's day, optionally an `end` for a span, a
`title`, a `body` shown on hover, an `id` -- toastui's names -- and
Element's tag `type` or a `color` of its own; a title left empty draws a
block of colour. In an app whose events the server reads, the calendar is
an output, as toastui's is:
`el_calendar_output()` and `render_el_calendar()`, rendered again by
patching -- only the events sent, the month the user went to kept --
cacheable with `bindCache()`, a promise waited for. `el_calendar_events()`
reads the events it shows.

With `editable = TRUE` the user double-clicks a day to add an event,
clicks one to edit or delete it in Element's dialog, and drags it to
another day. As toastui's calendar, the server owns the events: each
action arrives as a request -- `input$<id>_add`, `_update` (`list(event,
changes)`, toastui's shape), `_delete` -- with its days as Dates, and the
server answers by changing its data or with `update_el_calendar(insert =,
replace =, delete =)`, by id. `_click` reports a click on an event and
`_dates` the days drawn. Without Shiny the calendar applies changes
itself. The dialog's words come from `event_labels`; a day cell of one's
own can call `eventsOn(data.day)`.

What toastui's month view has, Element's pieces draw: a `date` or `end`
with a time (`"YYYY-MM-DD HH:MM"`, a date-time) shows it before the title,
all-day events first -- toastui's `category = "allday"` keeps a day --
and comes back as a date-time; the dialog has an all-day switch and the
`body`. `calendars` groups events by `calendarId`, colours them and hides
a group with `isVisible = FALSE`; `visible_event_count` puts a day's other
events behind "+N more"; `use_detail_popup` shows an event the user
cannot edit in a popover; dragging across days adds an event over them;
`isReadOnly` keeps one event as it is; `first_day_of_week` (1 to 7, as
Element UI's `firstDayOfWeek`) and `workweek` change the week. Where
toastui's popups are fixed, slots take Element's components: `event` for
the tag, `eventForm` for the dialog's fields (a `form.<field>` travels
with the event), `eventDetail` for the popover.

## Every component is a Shiny input

Each component is a host element carrying its id, with Element's markup
inside and a Shiny input binding on it -- the way reactR binds React
components -- so the rest of Shiny reaches it as it reaches `textInput()`:
`shinyjs::hide()`, `show()`, `toggle()`, `disable()`, `enable()` and
`reset()`,
`removeUI()` (which destroys its Vue instance too), bookmarking,
shinyvalidate, a test driver's `set_inputs()`, and bslib's containers --
a sidebar, a card, a closed accordion, a nav panel not yet shown.
Vue 3, the version Element Plus runs on, is bundled beside Element Plus, and
`JS()` marks JavaScript the way `htmlwidgets::JS()` does, without depending
on htmlwidgets. (Development versions built on vueR's htmlwidgets, where the
id sat on a hidden element beside the component and Shiny did not know it
was an input.)

`el_widget()` builds the same shape for components of your own, and its new
`report` argument names the value -- an input made of `el$` tags, as the
Shiny integration article shows, needs no JavaScript.

## Shiny conventions

* **shinyjs.** `hidden()` and `disabled()` wrap a component in the UI,
  and `click()` clicks the button or link inside it, besides `hide()`,
  `show()`, `toggle()`, `enable()`, `disable()`, `reset()`, `onclick()`.
* **Themes while the app runs.** Element's brand colours follow
  Bootstrap's CSS variables, so `session$setCurrentTheme()` and
  `bs_themer()` recolour Element's components; the tints are mixed in the
  browser, as Sass's `mix()`.
* **Busy indicators.** Under `useBusyIndicators()` a table output keeps
  Element's loading mask in place of Shiny's spinner.
* **Screen readers.** A component an update changes is marked
  `aria-live`, as Shiny marks an input `update*Input()` changes.

* **Bookmarking.** Every component's value goes through
  `shiny::restoreInput()`, so a bookmarked page reopens as it was left --
  inputs, the selected tab, open panels, an open dialog, the pager's page.
* **Dates.** `el_date_picker()` reports `Date` for `"date"`, `"dates"` and
  `"daterange"` with the default `value_format`, as `dateInput()` does. A
  `value_format` of your own still reports text in that format.
* **The session argument.** Every server function -- `update_el_*()`,
  `el_message()`, `call_el()` and the rest -- takes the current session by
  default, as `updateTextInput()` does. Given an id in the session's place,
  `update_el_input("name", ...)`, it says so and names the call to write
  instead, as Shiny's own do.
* **Action buttons.** `el_button()` and `el_tag()` report their clicks as
  `actionButton()` does: 0 on load, classed so that `observeEvent()` and
  `req()` treat 0 as not yet clicked. `el_dropdown()` reports each command
  as an event, so choosing the same item twice runs an observer twice.
* **One input per id.** `el_cascader()` reports to `input$<id>`, as every
  other input does, rather than `input$<id>_value`, and `el_pagination()`
  reports its page as `input$<id>` rather than `input$<id>_page`.
* **The server loads.** Where Element takes a JavaScript function to fetch
  data, the server can answer instead: a lazy `el_tree()`, `el_cascader()`,
  `el_cascader_panel()` or tree `el_table()` asks through `input$<id>_load`
  (`_lazy_load` for a cascader) and `el_load_children()` replies; a
  `remote` `el_select()` sends what is typed as `input$<id>_query`, and
  `update_el_select()` with the matches answers it.
* **Labels and errors from the server.** The `update_el_*()` of every input
  takes `label`, as `updateTextInput()` does, and `error`, Element's
  message for a check only the server can make; `""` clears it.
* **Validation.** shinyvalidate's messages show on a component as Element
  shows a failed form rule: framed in red, the message underneath -- for a
  labelled component, under the control, replacing any `error` it opened
  with.
* **Labels.** Every input takes `label`, shown above it or, with
  `label_position = "left"` or `"right"`, beside it -- also its accessible
  name. The props of Element's `el-form-item` that suit a single input come
  with it: `label_width`, `label_suffix`, `required` (the red asterisk),
  `error`, `show_message` and `inline_message`; the component's own `size`
  sizes the label. `el_upload()`'s trigger text is now `button_label`, as
  `fileInput()`'s `buttonLabel`.
* **Element themed from the page's theme.** The `primary`, `success`,
  `warning`, `danger` and `info` of `el_page()`'s theme reach Element's
  components too, with the tints and shades Element derives from each, and
  `el_theme(element =)` sets any of Element's own theme variables --
  `list("border-radius-base" = "8px")`. They are set as Element Plus's CSS
  variables, as its theming guide sets them. `use_element(theme =)` does the same elsewhere; its layout CSS
  argument is now `layout_css`.
* **A tree filters as it stands.** `el_tree()` has a default
  `filter_node_method` -- the label contains the text, ignoring case -- so
  `call_el(session, "tree", "filter", list(text))` needs no JavaScript;
  Element itself throws without one.
* **More of upstream.** `el_checkbox()`, one box as `checkboxInput()` is,
  with `indeterminate` for a "check all" box; `el_button_group()`, buttons
  joined into one bar, each still reporting; an `id` on `el_badge()` or
  `el_link()` makes it something the server changes (`update_el_badge()`,
  `update_el_link()`), the link an action link; `el_select(option_template
  =)`, Element's custom option template; `el_autocomplete(remote = TRUE)`,
  suggestions from the server through `input$<id>_query`. In forms,
  `el_rule()` takes Element's custom `validator` and the rest of
  async-validator (`enum`, `whitespace`, `transform`), `el_form_field()`
  every control Element's form holds -- `"checkbox"`, `"time-select"`,
  `"autocomplete"`, `"transfer"`, `"cascader-panel"` added -- and
  `update_el_form()` replaces the field list (`fields =`) or shows the
  server's own errors (`errors =`). An update can carry `JS()` functions.
* **Closer to Element's own behaviour.** Dialogs and drawers stack, lock
  scroll and close on Escape through Element's popup manager, so they share
  one z-index counter with every Element popup and honour
  `el_page(z_index =)`; `opened` and `closed` follow the transitions, and a
  drawer gives focus back. Tabs take the arrow keys and Delete and scroll
  when they overflow; collapse headers take Enter and Space and animate;
  both carry Element's ARIA.
* **Uploads that fail or are aborted.** Files go up one at a time, as
  `fileInput()` sends them; a file that fails, or is stopped with `abort()`,
  is left out and the rest of its batch still arrives. The upload job it
  interrupted is let go of at once, with its temporary directory, rather
  than kept until the session ends. `el_upload_file()`
  and `el_table_row()` name a file or a row for a method that needs it.
* **Server questions are cleaned up.** A lazy load the server never
  answers settles after 30 seconds, and at once when its component is
  removed or the session ends. A remote select or autocomplete search with
  no answer stops loading after the same 30 seconds; an autocomplete typed
  into faster than the server answers shows the answer to the last query,
  not an earlier one.
* **Tags where a string was expected.** Tags in a component's data --
  a timeline entry's `content`, a column's `header_html`, a form item's
  `label_html` -- are sent as the HTML they stand for, not as a serialised
  object; `update_el_*(label =)` takes tags or `HTML()` and draws them as
  markup, as `update*Input()` does. Items, steps and tabs that are not a
  list of lists, a `gutter` that is not a number, and a `theme_css` that is
  not a dependency are refused with a message saying what was expected.
  `el_cascader()` loses its `icon` argument, which did nothing: Element's
  cascader has no icon.
* **Found while writing the component pages.** `el_table()` columns nest
  under group headers (`children`); `el_form_field()` has `"textarea"` and
  `"password"`, and its form-item props (`required`, `error`, `label_width`,
  ...) now reach the form item rather than the control; a wrapper -- a
  popover's `body`, a badge -- takes several components and text side by
  side; `update_el_tooltip()`, `update_el_popover()`, `update_el_popconfirm()`
  and `update_el_infinite_scroll()` sent field names the component did not
  have and changed nothing -- every updater is now checked against its
  component.
* **Element's global config.** `el_page()` and `use_element()` take `size`
  and `z_index`, as `Vue.use(Element, {size, zIndex})` does; a labelled
  input's label follows the size too. Element's `display.css` -- the
  `hidden-xs-only` family -- is loaded with the rest, and `el` gains the
  registered components it lacked (`button_group`, `checkbox_button`,
  `scrollbar`, `spinner`, `collapse_transition`) and loses `anchor`,
  `anchor_link` and `loading`, which Element 2 does not have as tags.
* **Checked arguments.** An enumerated argument Element does not accept --
  `type = "primry"` -- is an error listing the values it does, rather than
  a component drawn in its default style.
* **Templates.** Each component's template travels as a script the browser
  does not parse: nothing flashes before Vue runs, and camelCase attribute
  names reach Vue unchanged.

## Note for users of the development version

`el_table()` now takes `id` first, like every other component:

```r
el_table("my_table", data = df)     # new
el_table(data = df, id = "my_table")  # also fine, and always was
```

Positional calls written against the old `el_table(data, columns, id)` order
still work -- the arguments are shifted back with a warning -- but naming them
is the way to keep it quiet.

`input$<cascader id>_value` is now `input$<cascader id>`, and
`input$<pager id>_page` is `input$<pager id>`. `update_vue_component()` and
`vue_handler_dependency()` are gone: `update_vue_data()` does the first's
job, and the bridge loads with every component. `use_element()`'s first
argument is now the page's theme; its layout CSS is `layout_css`.

## Filling a slot

Every component takes `slots`, a named list, one entry per Element slot:

```r
el_alert("a", slots = list(title = tags$b("Something went wrong")))

# A component works as slot content too, and keeps reporting its inputs
el_alert("a", slots = list(title = el_tag("sev", "critical", type = "danger")))
```

A scoped slot, where Element hands the template its own data, is written with
`template()`:

```r
el_calendar("cal", slots = list(
  dateCell = template(
    htmltools::HTML("<p>{{ data.day.slice(8) }}</p>"),
    slot = "dateCell", scope = "{date, data}"
  )
))
```

## Reaching a component's methods

Element documents methods as well as props. `call_el()` invokes one:

```r
observeEvent(input$clear, {
  call_el(session, "tbl", "clearSelection")
})

# A method with a return value answers asynchronously
observeEvent(input$ask, {
  call_el(session, "tree", "getCheckedKeys")
})
observeEvent(input$tree_get_checked_keys, {
  message("checked: ", paste(input$tree_get_checked_keys, collapse = ", "))
})
```

The answer arrives as `input$<id>_<method>` with the method name in
snake_case. Each component's help page lists what it accepts under
"Element methods".

## English by default

`el_page()` and `use_element()` load English for Element Plus's built-in
text -- placeholders, empty-table messages, date-picker buttons. All 67 of
its locales are bundled (`el_locales()`), and
`options(shiny.element.locale = "zh-cn")` sets one for a whole session.

## Design notes

* Controls are Vue applications on a host carrying a Shiny input binding;
  containers render as plain markup driven by bindings of their own, so they
  can nest freely.
* Element Plus is bundled in `inst/element-plus/` and Vue in `inst/vue3/`
  rather than loaded from a CDN, so apps work offline.
* `el_page(dev = TRUE)` loads Vue's development build, which surfaces template
  warnings in the browser console.
