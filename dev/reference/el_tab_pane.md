# A tab of [`el_tabs()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tabs.md)

Element Plus's `el-tab-pane`, for
[`el_tabs()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tabs.md)
and
[`update_el_tabs()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tabs.md):
`el_tabs("t", tabs = list(el_tab_pane("One", ...), el_tab_pane("Two", ...)))`.

## Usage

``` r
el_tab_pane(
  label,
  ...,
  name = label,
  disabled = NULL,
  closable = NULL,
  lazy = NULL
)
```

## Arguments

- label:

  Title of the tab.

- ...:

  The tab's content: tags, text, this package's components.

- name:

  The tab's value, `input$<id>` while it is selected. Defaults to
  `label`.

- disabled:

  Whether the tab is disabled.

- closable:

  Whether this tab can be closed, when the tabs' own `closable` is off.

- lazy:

  Render the content only when the tab is first selected. Its components
  do not exist, and report nothing, until then.

## Value

A tab, for
[`el_tabs()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tabs.md).

## Binding

No argument follows
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md):
a pane is drawn by el_tabs() from R.

## See also

Other items:
[`el_anchor_link()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_anchor_link.md),
[`el_breadcrumb_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_breadcrumb_item.md),
[`el_carousel_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_carousel_item.md),
[`el_collapse_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_collapse_item.md),
[`el_descriptions_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_descriptions_item.md),
[`el_dropdown_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_dropdown_item.md),
[`el_menu_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_menu_item.md),
[`el_option()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_option.md),
[`el_skeleton_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_skeleton_item.md),
[`el_step()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_step.md),
[`el_table_column()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_table_column.md),
[`el_table_v2_column()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_table_v2_column.md),
[`el_timeline_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_timeline_item.md),
[`el_tour_step()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tour_step.md)

## Examples

``` r
el_tabs(
  "t",
  el_tab_pane("User", "User settings"),
  el_tab_pane("Config", el_switch("dark"), lazy = TRUE)
)
#> <div id="t" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="t_container" style="display: contents">
#>   <el-tabs v-bind="$optional(&#39;tabs&#39;)" v-model="selected" :type="type" :tab-position="tabPosition" :closable="closable" :addable="addable" :stretch="stretch" @tab-remove="(...a) =&gt; { elRemoveTab(...a); svEmitTabRemove(...a); }" @tab-add="svEmitTabAdd">
#>     <el-tab-pane v-for="p in panes" :key="p.name" :name="p.name" :label="p.label || &#39;&#39;" :disabled="!!p.disabled" :closable="p.closable || undefined" :lazy="!!p.lazy">
#>       <template v-if="p.labelHtml" v-slot:label>
#>         <span v-html="p.labelHtml"></span>
#>       </template>
#>       <shiny-island :name="&#39;tab:&#39; + p.name"></shiny-island>
#>     </el-tab-pane>
#>   </el-tabs>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"selected":"User","type":"","tabPosition":"top","closable":false,"addable":false,"stretch":false,"panes":[{"name":"User","label":"User","labelHtml":null,"closable":false,"disabled":false,"lazy":false},{"name":"Config","label":"Config","labelHtml":null,"closable":false,"disabled":false,"lazy":true}],"beforeLeave":null,"addIcon":null},"methods":{"svEmitTabRemove":"function() { window.shinyVue.emit('t', 'tab_remove', arguments); }","svEmitTabAdd":"function() { window.shinyVue.emit('t', 'tab_add', arguments); }","elRemoveTab":"function(name) { this.elDropPanes([name]); }","elDropPanes":"function(names) { var self = this, host = this._shinyVueHost; this.panes = this.panes.filter(function(p) { return names.indexOf(p.name) < 0; }); if (names.indexOf(this.selected) >= 0) this.selected = this.panes.length ? this.panes[0].name : ''; this.$nextTick(function() { names.forEach(function(n) { var node = host && window.shinyVue.islandOf(host, 'tab:' + n); if (!node) return; if (window.Shiny && Shiny.unbindAll) Shiny.unbindAll(node); node.parentNode.removeChild(node); }); }); }","shinyVueEdited":"function(e) { if (e.op === 'delete' && e.field === 'panes' && e.key === 'name') this.elDropPanes([].concat(e.at)); }"},"watch":{"selected":"function() { var el = this.$el; this.$nextTick(function() { if (window.jQuery && el) jQuery(el).trigger('shown'); }); }"}},"input":"selected","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"tabs":{"before-leave":"beforeLeave","add-icon":"addIcon"}},"evals":["options.methods.svEmitTabRemove","options.methods.svEmitTabAdd","options.methods.elRemoveTab","options.methods.elDropPanes","options.methods.shinyVueEdited","options.watch.selected"]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div data-shiny-island-of="tab:User" style="display: contents">User settings</div>
#>     <div data-shiny-island-of="tab:Config" style="display: contents">
#>       <template data-shiny-vue-lazy>
#>         <div id="dark" data-shiny-vue style="display: contents">
#>           <script type="text/x-template" data-shiny-vue-template><div id="dark_container" style="display: contents">
#>   <el-switch v-bind="$optional(&#39;switch&#39;)" v-model="value" :active-text="activeText" :inactive-text="inactiveText" :style="{ &#39;--el-switch-on-color&#39;: activeColor || undefined, &#39;--el-switch-off-color&#39;: inactiveColor || undefined, &#39;--el-switch-border-color&#39;: borderColor || undefined }" :active-value="activeValue" :inactive-value="inactiveValue" @change="handleChange"></el-switch>
#> </div></script>
#>           <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":false,"activeText":"","inactiveText":"","activeColor":"","inactiveColor":"","activeValue":true,"inactiveValue":false,"disabled":null,"width":null,"name":null,"validateEvent":null,"activeActionIcon":null,"activeIcon":null,"ariaLabel":null,"beforeChange":null,"borderColor":null,"inactiveActionIcon":null,"inactiveIcon":null,"inlinePrompt":null,"loading":null,"size":null,"tabindex":null},"methods":{"handleChange":"function(value) { }"}},"input":"value","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"switch":{"disabled":"disabled","width":"width","name":"name","validate-event":"validateEvent","active-action-icon":"activeActionIcon","active-icon":"activeIcon","aria-label":"ariaLabel","before-change":"beforeChange","border-color":"borderColor","inactive-action-icon":"inactiveActionIcon","inactive-icon":"inactiveIcon","inline-prompt":"inlinePrompt","loading":"loading","size":"size","tabindex":"tabindex"}},"evals":["options.methods.handleChange"]}</script>
#>         </div>
#>       </template>
#>     </div>
#>   </div>
#> </div>
```
