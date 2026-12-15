# The shiny-vue protocol, version 1

How R and the browser bridge (`inst/js/shiny-vue.js`) talk: the markup a
component is drawn as, the messages the server sends, the inputs the
browser reports. It is the Vue layer’s and names no component library; a
library (shiny.element’s Element layer) builds on it with the functions
the Vue layer gives it (`.vue_host()`, `.vue_send_update()`, …). This is
the contract the future shinyvue package exports.

Written from the sources on 2026-12-14 (branch `qian/shinyvue`). Where a
detail below and the code disagree, the code is right and this file is
to be fixed.

## 1. A host

A component is a **host**: an element with `data-shiny-vue`, holding its
template and its spec, written by `.vue_host()` (`R/vue_app.R`).

``` html
<div id="ID" data-shiny-vue style="display: contents">
  <script type="text/x-template" data-shiny-vue-template>TEMPLATE</script>
  <script type="application/json" data-shiny-vue-options>SPEC</script>
  <!-- optional -->
  <script type="text/x-template" data-shiny-vue-bare>TEMPLATE WITHOUT ITS ROOT</script>
  <div data-shiny-vue-islands style="display: none">...Shiny UI and nested hosts...</div>
</div>
```

The template travels in a script, so the browser never parses it as
HTML: no flash of raw tags, and camelCase attribute names survive.
`</script` inside it is written `<\/script`.

### Attributes

| Attribute | On | Meaning |
|----|----|----|
| `data-shiny-vue` | host | a component; the bridge renders it into a box inside the host |
| `data-shiny-vue-template` | script | the component’s template |
| `data-shiny-vue-options` | script | the spec, JSON (§2) |
| `data-shiny-vue-bare` | script | the template without its box-less root, used when the host is nested |
| `data-shiny-vue-islands` | div | the holder: Shiny UI taken out of the template, and nested hosts |
| `data-shiny-vue-nested` | host | a host in another’s holder, rendered as the outer one’s Vue child |
| `data-shiny-vue-of="ID"` | element | the element a nested component is drawn as, in its parent |
| `data-shiny-island-of="K"` | div | one island’s content, in the holder |
| `data-shiny-vue-island="NAME"` | tag | in R: an island the component places itself (`<shiny-island :name>`) |
| `data-shiny-vue-lazy` | `<template>` | an island’s content, woken the first time it is shown |
| `data-shiny-vue-id="ID"` | host | a host an output drew; the bridge finds it by either id |
| `data-shiny-vue-loading` | output | the output shows its component’s `loading` mask while recalculating |

### Template elements the bridge registers

| Element | Meaning |
|----|----|
| `<shiny-island name="K">` | moves island K’s Shiny UI in while shown, back to the holder when removed |
| `<shiny-vue-host of="ID">` | renders nested host ID here as a child; `v-model` follows its value |

## 2. The spec

The JSON in `data-shiny-vue-options`. Functions inside it travel as
source, their paths listed in `evals` and revived in the browser.

| Key | Type | Meaning |
|----|----|----|
| `options` | object | the component’s options as Vue takes them: `data`, `methods`, `computed`, `watch`, `setup`, hooks, … – the user’s, untouched |
| `input` | string or null | the field (or an expression over the fields) reported as `input$<id>`; null for no value |
| `type` | string or null | Shiny input handler for the value (`"shiny.action"`, a library’s) |
| `rate` | object or null | `{policy, delay}`: `"debounce"` or `"throttle"` of the value, `delay` in ms |
| `use` | array | plugins installed on the host’s app context, by global name (`"shinyElement.plugin"`) |
| `optional` | object | groups of optional props, `{group: {prop-kebab: field}}`, bound by `v-bind="$optional('group')"`; an entry may be `{field, wrap}` |
| `renamed` | object | old field name -\> field: an update by the old name reaches the field, with a console warning once |
| `bound` | object | fields given [`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)/[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md): `{field: {expr, model?, scope?, shape?}}` |
| `scope` | object | `{inputs, store}`: the prefixes `$inputs` and `$vueStore` read under (a module’s) |
| `outputs` | array | [`render_vue_data()`](https://kaipingyang.github.io/shiny.element/dev/reference/render_vue_data.md) outputs whose fields set this component’s |
| `state` | object | for [`vue_ref()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_reactivity.md)/[`vue_reactive()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_reactivity.md)/… hosts: the state made in `setup()` |
| `store` | true | a [`vue_store()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_store.md) host; `storeDef` its `getters`/`actions`/`setup` |
| `restored` | any | a bookmarked value for an input field `setup()` defines |
| `generated` | true | the id was drawn at random |
| `evals` | array | paths of the values that are functions’ source |

`NA` and `NULL` in R are `null` in JSON and `undefined` in the browser
for an optional prop (the component’s default). A deliberate `null` is
`JS("null")`.

## 3. Rendering

- One root app (`theRoot()`), never mounted: the page’s plugins (Pinia,
  the router, a component library’s components) are installed on it
  once.
- Each top-level host is rendered **synchronously** with
  `Vue.render(vnode, box)`, `vnode.appContext` a context derived from
  the root’s (`hostApp()`): registries read through, `config`,
  `globalProperties`, mixins and provides the host’s own; the spec’s
  `use` plugins installed on that context. Synchronous because Shiny
  reads a binding’s value right after
  [`find()`](https://rdrr.io/r/utils/apropos.html).
- A nested host is rendered by its parent’s `<shiny-vue-host>`, as its
  own element, with its parent’s context.
- Global properties every template can read: `$setInput(name, value)`,
  `$inputs`, `$vueStore`, `$route`, `$recalculating`, `$errors`,
  `$busy`, `$optional(group)`, `$find(id)`. A library adds its own under
  `$`.

## 4. Server to browser

Every message is queued per session and sent with the flush, after the
outputs (`.vue_send()`);
[`flush_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/flush_vue.md)
sends at once. A session that cannot be asked for a flush is sent to at
once.

### `shinyVueUpdate`

`{id, <field>: value, ..., .<hook>: value, .evals?}` – written by
`.vue_send_update()`. In order, the bridge:

1.  renames old field names by the spec’s `renamed`;
2.  holds the update for a nested host not shown yet (it starts from
    it);
3.  applies `.edit` and `.set`;
4.  runs `sv.hooks['.<name>'](host, value, vm)` for each dot-key a
    library registered (shiny.element: `.label`, `.error`, `.resolve`);
5.  passes the rest to the component’s `shinyVueReceive(data)`, if it
    has one, which returns what is left;
6.  sets `.value` on the field `input` names;
7.  assigns declared fields of `data` or `setup()`’s state; an unknown
    field is refused with
    `[shiny-vue] update: "<k>" is not a field of "<id>"`;
8.  reports the value again.

| Key | Value |
|----|----|
| `.value` | the component’s value |
| `.edit` | `{op: "insert"\|"replace"\|"delete", field, rows, at?, key?}` – one list field changed in place |
| `.set` | `[{path, value}]` – values at paths, `path` an array of names and positions counting from 0 (R’s `"items[3].done"` is `["items", 2, "done"]`) |
| `.resolve` | `{request, value}` – the answer to a question (§5) |
| `.evals` | paths of values that are functions’ source |

### `shinyVueCall`

`{id, method, args, component?, input?}`, from
[`call_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_vue.md).
`method` must be a plain name. An argument `{".ref": kind, value}` is
found by the resolver a library registered in `sv.refs[kind]` (a table’s
row). The result, or a promise’s value (`false` when it rejects), is
reported as `input$<input>` (`<id>_<method>` by default).

### `shinyVueRouter`

`{id, path, replace}`, from
[`update_vue_router()`](https://kaipingyang.github.io/shiny.element/dev/reference/update_vue_router.md).

### Outputs

[`render_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/vue_output.md)
and the render functions built on it send, as the output’s value, either
the markup (`{html, deps}`) or, when template and options are unchanged,
a patch: `{patch: {host, fields: {field: json}}}`. A page that cannot
apply a patch asks for the markup with `input$<output>__vue_redraw`.

## 5. Browser to server

| Input | When |
|----|----|
| `input$<id>` | the value (`input`), through the `shiny.vue` binding, or `Shiny.setInputValue()` from an output |
| `input$<id>_<event>` | an event forwarded by `events =`, or `report(name, value)` in an `on =` handler |
| `input$<id>_<method>` | a method’s result ([`call_vue()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_vue.md)) |
| `input$<output>__vue_redraw` | a patch could not be applied |
| `input$<input>` from `shinyVue.ask(input, question)` | `{request, question}`; the server answers with `.resolve` |

## 6. Versioning

This is version 1. A change that breaks a page written against it – a
renamed key, attribute or message – needs a new version of this file
and, on the R side, lifecycle’s deprecation of the old form for at least
one release, as `renamed` does for fields.
