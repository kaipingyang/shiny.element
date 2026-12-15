# A panel of [`el_collapse()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_collapse.md)

Element Plus's `el-collapse-item`, for
[`el_collapse()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_collapse.md).

## Usage

``` r
el_collapse_item(title, ..., name = title, icon = NULL, disabled = NULL)
```

## Arguments

- title:

  Title of the panel.

- ...:

  The panel's content.

- name:

  The panel's value, reported in `input$<id>` while it is open. Defaults
  to `title`.

- icon:

  The expand icon, by name (Element's default `"ArrowRight"`), or a tag.

- disabled:

  Whether the panel is disabled.

## Value

A panel, for
[`el_collapse()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_collapse.md).

## Binding

No argument follows
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md):
a panel is drawn by el_collapse() from R.

## See also

Other items:
[`el_anchor_link()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_anchor_link.md),
[`el_breadcrumb_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_breadcrumb_item.md),
[`el_carousel_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_carousel_item.md),
[`el_descriptions_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_descriptions_item.md),
[`el_dropdown_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_dropdown_item.md),
[`el_menu_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_menu_item.md),
[`el_option()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_option.md),
[`el_skeleton_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_skeleton_item.md),
[`el_step()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_step.md),
[`el_tab_pane()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tab_pane.md),
[`el_table_column()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_table_column.md),
[`el_table_v2_column()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_table_v2_column.md),
[`el_timeline_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_timeline_item.md),
[`el_tour_step()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_tour_step.md)

## Examples

``` r
el_collapse(
  "c",
  el_collapse_item("Consistency", "Consistent with real life."),
  el_collapse_item("Feedback", "Operation feedback.", disabled = TRUE)
)
#> <div id="c" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="c_container" style="display: contents">
#>   <el-collapse v-bind="$optional(&#39;collapse&#39;)" v-model="value" :accordion="accordion" :expand-icon-position="expandIconPosition" @change="handleChange">
#>     <el-collapse-item name="Consistency" title="Consistency">
#>       <span v-pre>Consistent with real life.</span>
#>     </el-collapse-item>
#>     <el-collapse-item name="Feedback" :disabled="true" title="Feedback">
#>       <span v-pre>Operation feedback.</span>
#>     </el-collapse-item>
#>   </el-collapse>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":[],"accordion":false,"expandIconPosition":"right","beforeCollapse":null},"methods":{"handleChange":"function() { var el = this.$el; this.$nextTick(function() { if (window.jQuery && el) jQuery(el).trigger('shown'); }); }"}},"input":"value","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"collapse":{"before-collapse":"beforeCollapse"}},"evals":["options.methods.handleChange"]}</script>
#> </div>
```
