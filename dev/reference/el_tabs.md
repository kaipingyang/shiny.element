# Element Plus Tabs

A tabbed panel.

## Usage

``` r
el_tabs(
  id = NULL,
  ...,
  tabs = lifecycle::deprecated(),
  selected = NULL,
  type = NULL,
  tab_position = "top",
  closable = FALSE,
  addable = FALSE,
  editable = FALSE,
  stretch = FALSE,
  before_leave = NULL,
  add_icon = NULL,
  value = NULL,
  events = NULL,
  session = NULL
)

update_el_tabs(
  session = shiny::getDefaultReactiveDomain(),
  id,
  selected = NULL,
  type = NULL,
  tab_position = NULL,
  closable = NULL,
  addable = NULL,
  editable = NULL,
  stretch = NULL,
  before_leave = NULL,
  add_icon = NULL,
  value = NULL
)
```

## Arguments

- id:

  Tabs ID. Auto-generated UUID if `NULL`.

- ...:

  The children, as Element nests them, unnamed after the id – the tabs,
  each an
  [`el_tab_pane()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tab_pane.md)
  – or a named list with the same fields:

  name

  :   Unique tab identifier (string). Required.

  label

  :   Tab label. Required.

  content

  :   Tab body. Any tag or tagList, including this package's own
      components.

  disabled

  :   Whether the tab can be selected. Default `FALSE`.

  closable

  :   Whether this one tab can be closed, when `closable` is off for the
      rest.

  lazy

  :   Render the content only when the tab is first selected. Its
      components do not exist, and report nothing, until then.

  One unnamed list of them works too, as a list built in code.

- tabs:

  Deprecated in 0.4.0: the children as one list; give them in `...`.

- selected, value:

  Name of the initially selected tab; the first by default. `selected`
  is Shiny's name, as in
  [`shiny::tabsetPanel()`](https://rdrr.io/pkg/shiny/man/tabsetPanel.html),
  `value` Element's (its `v-model`); give either.

- type:

  `NULL` for plain tabs, `"card"` or `"border-card"`.

- tab_position:

  `"top"` (default), `"right"`, `"bottom"` or `"left"`.

- closable:

  Show a close button on each tab. Closing removes the tab from the
  page; the server is told through `input$<id>_tab_remove`.

- addable:

  Show a "+" button; clicking it reports `input$<id>_tab_add`, and the
  server adds a tab with
  [`insert_el_tab()`](https://kaipingyang.github.io/shiny.element/dev/reference/insert_el_tab.md).

- editable:

  `closable` and `addable` together.

- stretch:

  Stretch the tabs to fill the available width.

- before_leave:

  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md)
  function `function(activeName, oldActiveName)` run before switching
  tabs; return `false`, or a promise that rejects, to stay put.

- add_icon:

  The add button's icon, by name. Default `"Plus"`.

- events:

  Element's events to report besides those reported unasked, by name:
  `events = "node_drop"` reports `input$<id>_node_drop`. The component's
  are listed under "Shiny inputs", and by
  [`el_events()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_events.md);
  a name it does not have is an error.

- session:

  In `el_tabs()`, deprecated: inside a module, wrap `id` in `ns()`, as
  for any Shiny input; a session given here namespaces `id` once more,
  with a warning. In `update_el_tabs()`, the Shiny session, the current
  one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Details

Element Plus's own `el-tabs`. A tab may hold any Shiny UI and this
package's components; a tab not shown keeps what it holds on the page,
hidden, and a closed tab takes it off the page.

## Shiny inputs

|  |  |  |
|----|----|----|
| Input | Reported | Value |
| `input$<id>` | unasked | the name of the selected tab |
| `input$<id>_tab_click` | `events = "tab_click"` | the name of the tab clicked |
| `input$<id>_tab_change` | `events = "tab_change"` | the name of the tab selected |
| `input$<id>_tab_remove` | unasked | the name of the tab closed |
| `input$<id>_tab_add` | unasked | triggers when tab-add button is clicked |
| `input$<id>_edit` | `events = "edit"` | `list(target, action)`: the tab's name (`NULL` for an add) and `"add"` or `"remove"` |

The same list as `el_events("el_tabs")`, which says how an event's
arguments travel.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `tabs` (the panes, drawn by R; panes following state are
upstream's v-for in a template, vue_app() with el\$tabs and v_for()).

## Updating from the server

Server-side update for `el_tabs()`: the tab selected, and the tabs' look
– `type` (`NA` for plain), `tab_position`, `closable`, `addable`,
`editable`, `stretch`, `before_leave` and `add_icon` (`NA` for Element's
defaults) – as Element's props, all reactive there.

`update_el_tabs()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
el_tabs(
  "t1",
  selected = "a",
  list(name = "a", label = "First", content = shiny::tags$p("One")),
  list(name = "b", label = "Second", content = shiny::tags$p("Two"))
)
#> <div id="t1" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="t1_container" style="display: contents">
#>   <el-tabs v-bind="$optional(&#39;tabs&#39;)" v-model="selected" :type="type" :tab-position="tabPosition" :closable="closable" :addable="addable" :stretch="stretch" @tab-remove="(...a) =&gt; { elRemoveTab(...a); svEmitTabRemove(...a); }" @tab-add="svEmitTabAdd">
#>     <el-tab-pane v-for="p in panes" :key="p.name" :name="p.name" :label="p.label || &#39;&#39;" :disabled="!!p.disabled" :closable="p.closable || undefined" :lazy="!!p.lazy">
#>       <template v-if="p.labelHtml" v-slot:label>
#>         <span v-html="p.labelHtml"></span>
#>       </template>
#>       <shiny-island :name="&#39;tab:&#39; + p.name"></shiny-island>
#>     </el-tab-pane>
#>   </el-tabs>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"selected":"a","type":"","tabPosition":"top","closable":false,"addable":false,"stretch":false,"panes":[{"name":"a","label":"First","labelHtml":null,"closable":false,"disabled":false,"lazy":false},{"name":"b","label":"Second","labelHtml":null,"closable":false,"disabled":false,"lazy":false}],"beforeLeave":null,"addIcon":null},"methods":{"svEmitTabRemove":"function() { window.shinyVue.emit('t1', 'tab_remove', arguments); }","svEmitTabAdd":"function() { window.shinyVue.emit('t1', 'tab_add', arguments); }","elRemoveTab":"function(name) { this.elDropPanes([name]); }","elDropPanes":"function(names) { var self = this, host = this._shinyVueHost; this.panes = this.panes.filter(function(p) { return names.indexOf(p.name) < 0; }); if (names.indexOf(this.selected) >= 0) this.selected = this.panes.length ? this.panes[0].name : ''; this.$nextTick(function() { names.forEach(function(n) { var node = host && window.shinyVue.islandOf(host, 'tab:' + n); if (!node) return; if (window.Shiny && Shiny.unbindAll) Shiny.unbindAll(node); node.parentNode.removeChild(node); }); }); }","shinyVueEdited":"function(e) { if (e.op === 'delete' && e.field === 'panes' && e.key === 'name') this.elDropPanes([].concat(e.at)); }"},"watch":{"selected":"function() { var el = this.$el; this.$nextTick(function() { if (window.jQuery && el) jQuery(el).trigger('shown'); }); }"}},"input":"selected","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"tabs":{"before-leave":"beforeLeave","add-icon":"addIcon"}},"evals":["options.methods.svEmitTabRemove","options.methods.svEmitTabAdd","options.methods.elRemoveTab","options.methods.elDropPanes","options.methods.shinyVueEdited","options.watch.selected"]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div data-shiny-island-of="tab:a" style="display: contents">
#>       <p>One</p>
#>     </div>
#>     <div data-shiny-island-of="tab:b" style="display: contents">
#>       <p>Two</p>
#>     </div>
#>   </div>
#> </div>

# A tab can hold other components
el_tabs(
  "t2",
  list(
    name = "data",
    label = "Data",
    content = el_table(data = head(iris, 3))
  ),
  list(name = "opts", label = "Options", content = el_switch("live"))
)
#> <div id="t2" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="t2_container" style="display: contents">
#>   <el-tabs v-bind="$optional(&#39;tabs&#39;)" v-model="selected" :type="type" :tab-position="tabPosition" :closable="closable" :addable="addable" :stretch="stretch" @tab-remove="(...a) =&gt; { elRemoveTab(...a); svEmitTabRemove(...a); }" @tab-add="svEmitTabAdd">
#>     <el-tab-pane v-for="p in panes" :key="p.name" :name="p.name" :label="p.label || &#39;&#39;" :disabled="!!p.disabled" :closable="p.closable || undefined" :lazy="!!p.lazy">
#>       <template v-if="p.labelHtml" v-slot:label>
#>         <span v-html="p.labelHtml"></span>
#>       </template>
#>       <shiny-island :name="&#39;tab:&#39; + p.name"></shiny-island>
#>     </el-tab-pane>
#>   </el-tabs>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"selected":"data","type":"","tabPosition":"top","closable":false,"addable":false,"stretch":false,"panes":[{"name":"data","label":"Data","labelHtml":null,"closable":false,"disabled":false,"lazy":false},{"name":"opts","label":"Options","labelHtml":null,"closable":false,"disabled":false,"lazy":false}],"beforeLeave":null,"addIcon":null},"methods":{"svEmitTabRemove":"function() { window.shinyVue.emit('t2', 'tab_remove', arguments); }","svEmitTabAdd":"function() { window.shinyVue.emit('t2', 'tab_add', arguments); }","elRemoveTab":"function(name) { this.elDropPanes([name]); }","elDropPanes":"function(names) { var self = this, host = this._shinyVueHost; this.panes = this.panes.filter(function(p) { return names.indexOf(p.name) < 0; }); if (names.indexOf(this.selected) >= 0) this.selected = this.panes.length ? this.panes[0].name : ''; this.$nextTick(function() { names.forEach(function(n) { var node = host && window.shinyVue.islandOf(host, 'tab:' + n); if (!node) return; if (window.Shiny && Shiny.unbindAll) Shiny.unbindAll(node); node.parentNode.removeChild(node); }); }); }","shinyVueEdited":"function(e) { if (e.op === 'delete' && e.field === 'panes' && e.key === 'name') this.elDropPanes([].concat(e.at)); }"},"watch":{"selected":"function() { var el = this.$el; this.$nextTick(function() { if (window.jQuery && el) jQuery(el).trigger('shown'); }); }"}},"input":"selected","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"tabs":{"before-leave":"beforeLeave","add-icon":"addIcon"}},"evals":["options.methods.svEmitTabRemove","options.methods.svEmitTabAdd","options.methods.elRemoveTab","options.methods.elDropPanes","options.methods.shinyVueEdited","options.watch.selected"]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div data-shiny-island-of="tab:data" style="display: contents">
#>       <div id="el_table_db482913-ca2c-4656-aab0-548b11b996fb" data-shiny-vue style="display: contents">
#>         <script type="text/x-template" data-shiny-vue-template><div id="el_table_db482913-ca2c-4656-aab0-548b11b996fb_container" style="display: contents">
#>   <el-table v-bind="{...$optional(&#39;table&#39;), ...(loadingAttrs)}" :data="tableData" :border="border" style="width: 100%" v-loading="loading" @selection-change="handleSelectionChange" @sort-change="svEmitSortChange" @filter-change="svEmitFilterChange" @current-change="svEmitCurrentChange" @expand-change="svEmitExpandChange" :load="load === null ? elLoad : load">
#>     <el-table-column v-if="selection" type="selection" width="55"></el-table-column>
#>     <el-table-column v-for="col in (columns.length ? columns : autoColumns)" :key="col.prop || col.label" :prop="col.prop" :label="col.label" :width="col.width" :align="col.align" :header-align="col.headerAlign" :class-name="col.className" :label-class-name="col.labelClassName" :column-key="col.columnKey" :min-width="col.minWidth" :fixed="col.fixed" :resizable="col.resizable" :sortable="col.sortable" :sort-by="col.sortBy" :sort-orders="col.sortOrders" :show-overflow-tooltip="col.showOverflowTooltip" :filters="col.filters" :filtered-value="col.filteredValue" :filter-multiple="col.filterMultiple" :filter-placement="col.filterPlacement" :reserve-selection="col.reserveSelection" :index="col.index" :formatter="col.formatter" :filter-method="col.filterMethod" :filter-class-name="col.filterClassName" :tooltip-formatter="col.tooltipFormatter" :sort-method="col.sortMethod" :render-header="col.renderHeader" :selectable="col.selectable" :type="col.type">
#>       <template v-slot:header="scope">
#>         <span v-if="col.headerHtml" v-html="col.headerHtml"></span>
#>         <span v-else>{{col.label}}</span>
#>       </template>
#>       <template v-slot:[col.filterIcon?'filter-icon':'no-filter-icon']><el-icon><component :is="col.filterIcon" /></el-icon></template>
#>       <template v-slot:default="scope">
#>         <template v-if="col.children &amp;&amp; col.children.length">
#>           <el-table-column v-for="colx in col.children" :key="colx.prop || colx.label" :prop="colx.prop" :label="colx.label" :width="colx.width" :align="colx.align" :header-align="colx.headerAlign" :class-name="colx.className" :label-class-name="colx.labelClassName" :column-key="colx.columnKey" :min-width="colx.minWidth" :fixed="colx.fixed" :resizable="colx.resizable" :sortable="colx.sortable" :sort-by="colx.sortBy" :sort-orders="colx.sortOrders" :show-overflow-tooltip="colx.showOverflowTooltip" :filters="colx.filters" :filtered-value="colx.filteredValue" :filter-multiple="colx.filterMultiple" :filter-placement="colx.filterPlacement" :reserve-selection="colx.reserveSelection" :index="colx.index" :formatter="colx.formatter" :filter-method="colx.filterMethod" :filter-class-name="colx.filterClassName" :tooltip-formatter="colx.tooltipFormatter" :sort-method="colx.sortMethod" :render-header="colx.renderHeader" :selectable="colx.selectable" :type="colx.type">
#>             <template v-slot:header="scope">
#>               <span v-if="colx.headerHtml" v-html="colx.headerHtml"></span>
#>               <span v-else>{{colx.label}}</span>
#>             </template>
#>             <template v-slot:[colx.filterIcon?'filter-icon':'no-filter-icon']><el-icon><component :is="colx.filterIcon" /></el-icon></template>
#>             <template v-slot:default="scope">
#>               <template v-if="colx.children &amp;&amp; colx.children.length">
#>                 <el-table-column v-for="colxx in colx.children" :key="colxx.prop || colxx.label" :prop="colxx.prop" :label="colxx.label" :width="colxx.width" :align="colxx.align" :header-align="colxx.headerAlign" :class-name="colxx.className" :label-class-name="colxx.labelClassName" :column-key="colxx.columnKey" :min-width="colxx.minWidth" :fixed="colxx.fixed" :resizable="colxx.resizable" :sortable="colxx.sortable" :sort-by="colxx.sortBy" :sort-orders="colxx.sortOrders" :show-overflow-tooltip="colxx.showOverflowTooltip" :filters="colxx.filters" :filtered-value="colxx.filteredValue" :filter-multiple="colxx.filterMultiple" :filter-placement="colxx.filterPlacement" :reserve-selection="colxx.reserveSelection" :index="colxx.index" :formatter="colxx.formatter" :filter-method="colxx.filterMethod" :filter-class-name="colxx.filterClassName" :tooltip-formatter="colxx.tooltipFormatter" :sort-method="colxx.sortMethod" :render-header="colxx.renderHeader" :selectable="colxx.selectable" :type="colxx.type">
#>                   <template v-slot:header="scope">
#>                     <span v-if="colxx.headerHtml" v-html="colxx.headerHtml"></span>
#>                     <span v-else>{{colxx.label}}</span>
#>                   </template>
#>                   <template v-slot:[colxx.filterIcon?'filter-icon':'no-filter-icon']><el-icon><component :is="colxx.filterIcon" /></el-icon></template>
#>                   <template v-slot:default="scope"></template>
#>                 </el-table-column>
#>               </template>
#>             </template>
#>           </el-table-column>
#>         </template>
#>       </template>
#>     </el-table-column>
#>   </el-table>
#> </div></script>
#>         <script type="application/json" data-shiny-vue-options>{"options":{"data":{"tableData":[{"Sepal_Length":5.1,"Sepal_Width":3.5,"Petal_Length":1.4,"Petal_Width":0.2,"Species":"setosa"},{"Sepal_Length":4.9,"Sepal_Width":3,"Petal_Length":1.4,"Petal_Width":0.2,"Species":"setosa"},{"Sepal_Length":4.7,"Sepal_Width":3.2,"Petal_Length":1.3,"Petal_Width":0.2,"Species":"setosa"}],"columns":[],"autoColumns":[{"prop":"Sepal_Length","label":"Sepal.Length","slot":"none"},{"prop":"Sepal_Width","label":"Sepal.Width","slot":"none"},{"prop":"Petal_Length","label":"Petal.Length","slot":"none"},{"prop":"Petal_Width","label":"Petal.Width","slot":"none"},{"prop":"Species","label":"Species","slot":"none"}],"border":false,"selection":false,"selected":[],"selectedRows":[],"editing":null,"restoredRows":[],"loading":false,"loadingAttrs":{},"load":null,"stripe":null,"size":null,"height":null,"maxHeight":null,"fit":null,"showHeader":null,"highlightCurrentRow":null,"currentRowKey":null,"rowKey":null,"emptyText":null,"defaultExpandAll":null,"expandRowKeys":null,"defaultSort":null,"tooltipEffect":null,"showSummary":null,"sumText":null,"selectOnIndeterminate":null,"indent":null,"lazy":null,"treeProps":null,"rowClassName":null,"rowStyle":null,"cellClassName":null,"cellStyle":null,"headerRowClassName":null,"headerRowStyle":null,"headerCellClassName":null,"headerCellStyle":null,"spanMethod":null,"summaryMethod":null,"allowDragLastColumn":null,"appendFilterPanelTo":null,"flexible":null,"nativeScrollbar":null,"preserveExpandedContent":null,"rowExpandable":null,"scrollbarAlwaysOn":null,"scrollbarTabindex":null,"showOverflowTooltip":null,"tableLayout":null,"tooltipFormatter":null,"tooltipOptions":null},"methods":{"svEmitSortChange":"function() { var shape = function(s) { return {column: s.prop, order: s.order}; }; var v = shape.apply(this, arguments); if (v === undefined) return; window.shinyVue.emit('el_table_db482913-ca2c-4656-aab0-548b11b996fb', 'sort_change', [v]); }","svEmitFilterChange":"function() { window.shinyVue.emit('el_table_db482913-ca2c-4656-aab0-548b11b996fb', 'filter_change', arguments); }","svEmitCurrentChange":"function() { var shape = function(row, old) { return {row_index: window.shinyElement.rowIndex(this, row), row: row, previous_index: window.shinyElement.rowIndex(this, old)}; }; var v = shape.apply(this, arguments); if (v === undefined) return; window.shinyVue.emit('el_table_db482913-ca2c-4656-aab0-548b11b996fb', 'current_change', [v]); }","svEmitExpandChange":"function() { var shape = function(row, expanded) { var vm = this; return {row_index: window.shinyElement.rowIndex(this, row), expanded: Array.isArray(expanded) ? expanded.map(function(r) { return window.shinyElement.rowIndex(vm, r); }) : expanded}; }; var v = shape.apply(this, arguments); if (v === undefined) return; window.shinyVue.emit('el_table_db482913-ca2c-4656-aab0-548b11b996fb', 'expand_change', [v]); }","elLoad":"function(row, treeNode, resolve) {\n  var key = this.rowKey && typeof this.rowKey === 'string' ? row[this.rowKey] : null;\n  window.shinyVue.ask('el_table_db482913-ca2c-4656-aab0-548b11b996fb_load', {key: key, row: row, level: treeNode ? treeNode.level : null}, this)\n    .then(function(children) { resolve(children || []); },\n          function() { resolve([]); });\n}","rowAction":"function(name, scope) { var se = window.shinyElement; window.Shiny && Shiny.setInputValue && Shiny.setInputValue('el_table_db482913-ca2c-4656-aab0-548b11b996fb_' + name, {row_index: se.rowIndex(this, scope.row), row: window.shinyVue.plain(scope.row)}, {priority: 'event'}); }","isEditing":"function(scope, prop) { var e = this.editing; return !!e && e.row === scope.row && e.prop === prop; }","startEdit":"function(scope, prop) { var self = this; self.editing = {row: scope.row, prop: prop, value: scope.row[prop], old: scope.row[prop]}; self.$nextTick(function() { var root = self.$el && self.$el.querySelector ? self.$el : document; var f = root.querySelector('.el-table-edit-cell__editor input, .el-table-edit-cell__editor textarea'); if (f) f.focus(); }); }","cancelEdit":"function() { this.editing = null; }","commitEdit":"function(move, scope, prop) { var e = this.editing; if (!e || (scope && (e.row !== scope.row || e.prop !== prop))) return; this.editing = null; if (e.value !== e.old) { e.row[e.prop] = e.value; window.Shiny && Shiny.setInputValue && Shiny.setInputValue('el_table_db482913-ca2c-4656-aab0-548b11b996fb_cell_edit:shiny.element.cell_edit', {table: 'el_table_db482913-ca2c-4656-aab0-548b11b996fb', row: window.shinyElement.rowIndex(this, e.row), column: e.prop, value: e.value, old: e.old}, {priority: 'event'}); } if (!move) return; var props = []; (function walk(cols) { (cols || []).forEach(function(c) { if (c.editableProp) props.push(c.editableProp); walk(c.children); }); })(this.columns && this.columns.length ? this.columns : this.autoColumns); var i = props.indexOf(e.prop), r = this.tableData.indexOf(e.row); if (i < 0 || r < 0) return; if (i + 1 < props.length) i++; else { i = 0; r++; } if (r < this.tableData.length) this.startEdit({row: this.tableData[r]}, props[i]); }","reportSelection":"function() { var self = this; self.selectedRows = (self.selected || []).map(function(r) { return window.shinyElement.rowIndex(self, r); }); window.Shiny && Shiny.setInputValue && Shiny.setInputValue('el_table_db482913-ca2c-4656-aab0-548b11b996fb_selection_rows:shiny.element.rows', self.selectedRows); }","handleSelectionChange":"function(selection) { var self = this; self.selected = selection; self.reportSelection(); window.Shiny && Shiny.setInputValue && Shiny.setInputValue('el_table_db482913-ca2c-4656-aab0-548b11b996fb_selection_change:shiny.element.selection', {table: 'el_table_db482913-ca2c-4656-aab0-548b11b996fb', rows: self.selectedRows, data: window.shinyVue.plain(selection)}, {priority: 'event'}); }","shinyVueEdited":"function() { var self = this; this.$nextTick(function() { self.reportSelection(); }); }"},"watch":{"restoredRows":{"immediate":true,"handler":"function(rows) { var self = this; if (!rows || !rows.length) return; self.$nextTick(function() { var t = window.shinyVue.componentOf(self, 'ElTable'); if (!t) return; rows.forEach(function(i) { var r = self.tableData[i - 1]; if (r) t.toggleRowSelection(r, true); }); self.restoredRows = []; }); }"}},"mounted":"function() { var self = this; var send = function() { window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"el_table_db482913-ca2c-4656-aab0-548b11b996fb_selection_rows:shiny.element.rows\", self.selectedRows); }; if (window.Shiny && Shiny.shinyapp && typeof Shiny.shinyapp.isConnected === 'function' && Shiny.shinyapp.isConnected()) { send(); } else if (window.jQuery) { jQuery(document).one('shiny:connected', send); } var prev = self._svReport; self._svReport = function() { if (prev) prev(); self.$nextTick(send); }; }"},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"table":{"stripe":"stripe","size":"size","height":"height","max-height":"maxHeight","fit":"fit","show-header":"showHeader","highlight-current-row":"highlightCurrentRow","current-row-key":"currentRowKey","row-key":"rowKey","empty-text":"emptyText","default-expand-all":"defaultExpandAll","expand-row-keys":"expandRowKeys","default-sort":"defaultSort","tooltip-effect":"tooltipEffect","show-summary":"showSummary","sum-text":"sumText","select-on-indeterminate":"selectOnIndeterminate","indent":"indent","lazy":"lazy","tree-props":"treeProps","row-class-name":"rowClassName","row-style":"rowStyle","cell-class-name":"cellClassName","cell-style":"cellStyle","header-row-class-name":"headerRowClassName","header-row-style":"headerRowStyle","header-cell-class-name":"headerCellClassName","header-cell-style":"headerCellStyle","span-method":"spanMethod","summary-method":"summaryMethod","allow-drag-last-column":"allowDragLastColumn","append-filter-panel-to":"appendFilterPanelTo","flexible":"flexible","native-scrollbar":"nativeScrollbar","preserve-expanded-content":"preserveExpandedContent","row-expandable":"rowExpandable","scrollbar-always-on":"scrollbarAlwaysOn","scrollbar-tabindex":"scrollbarTabindex","show-overflow-tooltip":"showOverflowTooltip","table-layout":"tableLayout","tooltip-formatter":"tooltipFormatter","tooltip-options":"tooltipOptions"}},"generated":true,"evals":["options.methods.svEmitSortChange","options.methods.svEmitFilterChange","options.methods.svEmitCurrentChange","options.methods.svEmitExpandChange","options.methods.elLoad","options.methods.rowAction","options.methods.isEditing","options.methods.startEdit","options.methods.cancelEdit","options.methods.commitEdit","options.methods.reportSelection","options.methods.handleSelectionChange","options.methods.shinyVueEdited","options.watch.restoredRows.handler","options.mounted"]}</script>
#>       </div>
#>     </div>
#>     <div data-shiny-island-of="tab:opts" style="display: contents">
#>       <div id="live" data-shiny-vue style="display: contents">
#>         <script type="text/x-template" data-shiny-vue-template><div id="live_container" style="display: contents">
#>   <el-switch v-bind="$optional(&#39;switch&#39;)" v-model="value" :active-text="activeText" :inactive-text="inactiveText" :style="{ &#39;--el-switch-on-color&#39;: activeColor || undefined, &#39;--el-switch-off-color&#39;: inactiveColor || undefined, &#39;--el-switch-border-color&#39;: borderColor || undefined }" :active-value="activeValue" :inactive-value="inactiveValue" @change="handleChange"></el-switch>
#> </div></script>
#>         <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":false,"activeText":"","inactiveText":"","activeColor":"","inactiveColor":"","activeValue":true,"inactiveValue":false,"disabled":null,"width":null,"name":null,"validateEvent":null,"activeActionIcon":null,"activeIcon":null,"ariaLabel":null,"beforeChange":null,"borderColor":null,"inactiveActionIcon":null,"inactiveIcon":null,"inlinePrompt":null,"loading":null,"size":null,"tabindex":null},"methods":{"handleChange":"function(value) { }"}},"input":"value","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"switch":{"disabled":"disabled","width":"width","name":"name","validate-event":"validateEvent","active-action-icon":"activeActionIcon","active-icon":"activeIcon","aria-label":"ariaLabel","before-change":"beforeChange","border-color":"borderColor","inactive-action-icon":"inactiveActionIcon","inactive-icon":"inactiveIcon","inline-prompt":"inlinePrompt","loading":"loading","size":"size","tabindex":"tabindex"}},"evals":["options.methods.handleChange"]}</script>
#>       </div>
#>     </div>
#>   </div>
#> </div>
if (interactive()) {
  # inside a server function
  observeEvent(input$go, {
    update_el_tabs(session, "section", selected = "data")
  })
}
```
