# A form item: components, or several fields, under one label

Element's form item, holding either

## Usage

``` r
el_form_item(
  label = NULL,
  ...,
  spans = NULL,
  required = NULL,
  gutter = NULL,
  prop = NULL,
  rules = NULL
)
```

## Arguments

- label:

  Label text.

- ...:

  Components and other tags, or fields from
  [`el_form_field()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_field.md)
  (whose `label` is not shown) and strings drawn between them, such as
  `"-"`. One item holds one kind or the other.

- spans:

  Column spans out of 24, one per entry in `...`. By default a string
  takes 2 and the fields share the rest.

- required:

  Whether to mark the label as required. The fields' own
  [`el_rule()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_rule.md)s
  do the checking.

- gutter:

  Space between the columns, in pixels, as
  [`el_row()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_row.md)'s.

- prop:

  For an item holding components: the name of the first component's
  value in the form's model, as Element's form-item `prop`. By default
  the component's id – in a module, its namespaced id, so give `prop`
  there for the name `input$<form id>` should carry.

- rules:

  For an item holding components: a single
  [`el_rule()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_rule.md)
  or a list of them, checking `model[prop]`. Fields from
  [`el_form_field()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_field.md)
  carry their own.

## Value

A field declaration, for
[`el_form()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form.md).

## Details

- the package's own components, as upstream's
  `<el-form-item prop="name"><el-input v-model="form.name">`:
  `el_form_item("Name", el_input("name"), prop = "name")`. The first
  component's value is the form's `model[prop]`, kept in step both ways,
  which the item's `rules` check and the form reports on submit; the
  form's `size` and `disabled` reach it, and it keeps its own
  `input$<id>`, `update_el_*()` and
  [`call_el()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_el.md).
  An item with no component holds markup, such as text beside the
  fields.

- several
  [`el_form_field()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_field.md)s,
  each with a form item of its own for its value and rules, laid out in
  columns – a date beside a time, as Element's own examples write it.

## Binding

No argument follows
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md):
the form item's label, drawn by R.

## Examples

``` r
el_form(
  el_form_item(
    "Name",
    el_input("name"),
    rules = el_rule(required = TRUE, message = "Name is required")
  ),
  el_form_item("City", el_select("city", choices = c("Beijing", "Shanghai")))
)
#> <div id="el_form_11836cf7-48b6-4212-a508-7cbba693b066" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="el_form_11836cf7-48b6-4212-a508-7cbba693b066_container" style="display: contents">
#>   <el-form v-bind="$optional(&#39;form&#39;)" :model="model" :rules="rules" ref="form" :label-width="labelWidth" :label-position="labelPosition" :inline="inline">
#>     <el-form-item v-for="f in fields" :key="f.key || f.prop" :prop="f.prop" :label="f.label" :required="f.required" :rules="f.rules" :error="f.error" :label-width="f.labelWidth" :size="f.size" :inline-message="f.inlineMessage" :show-message="f.showMessage" :label-position="f.labelPosition" :validate-status="f.validateStatus" :for="f.for"><template v-slot:label><span v-if="f.labelHtml" v-html="f.labelHtml"></span><span v-else>{{f.label}}</span></template><template v-slot:error="scope"><div class="el-form-item__error"><span v-if="f.errorHtml" v-html="f.errorHtml"></span><span v-else>{{scope.error}}</span></div></template><el-row v-if="f.parts" :gutter="f.gutter" style="width: 100%"><el-col v-for="p in f.parts" :key="p.key || p.prop" :span="p.span" :style="p.separator ? 'text-align: center' : undefined"><span v-if="p.separator" style="color: var(--el-text-color-secondary)">{{ p.separator }}</span><el-form-item v-else :prop="p.prop" :required="p.required" :error="p.error" :size="p.size" :show-message="p.showMessage"><component :is="p.tag" v-model="model[p.prop]" v-bind="p.props"><template v-if="p.text">{{ p.text }}</template><component v-for="o in (p.options || [])" :is="p.optionTag" :key="o.value" v-bind="p.optionProps" :label="o.label" :value="o.value"><template v-if="o.text">{{ o.text }}</template></component></component></el-form-item></el-col></el-row>
#>     <template v-else-if="f.markup === 'item1'">
#>     <shiny-vue-host of="name" v-model="model[&quot;name&quot;]"></shiny-vue-host>
#>     </template>
#>     <template v-else-if="f.markup === 'item2'">
#>     <shiny-vue-host of="city" v-model="model[&quot;city&quot;]"></shiny-vue-host>
#>     </template>
#>     <template v-else><component :is="f.tag" v-model="model[f.prop]" v-bind="f.props"><template v-if="f.text">{{ f.text }}</template><component v-for="o in (f.options || [])" :is="f.optionTag" :key="o.value" v-bind="f.optionProps" :label="o.label" :value="o.value"><template v-if="o.text">{{ o.text }}</template></component></component></template></el-form-item>
#>     <el-form-item><el-button type="primary" @click="handleSubmit">{{ submitLabel }}</el-button></el-form-item>
#>   </el-form>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"model":{"name":null,"city":null},"rules":{"name":[{"required":true,"message":"Name is required","trigger":"blur"}]},"fields":[{"prop":"name","label":"Name","markup":"item1","key":"item:name"},{"prop":"city","label":"City","markup":"item2","key":"item:city"}],"labelWidth":"100px","labelPosition":"right","inline":false,"submitLabel":"Submit","resetLabel":"","submitCount":0,"valid":false,"size":null,"disabled":null,"showMessage":null,"inlineMessage":null,"statusIcon":null,"hideRequiredAsterisk":null,"labelSuffix":null,"validateOnRuleChange":null,"requireAsteriskPosition":null,"scrollIntoViewOptions":null,"scrollToError":null},"methods":{"handleSubmit":"function() { var self = this; this.$refs.form.validate(function(ok) { self.submitCount++; self.valid = ok; window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"el_form_11836cf7-48b6-4212-a508-7cbba693b066\" + '_valid', ok); window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"el_form_11836cf7-48b6-4212-a508-7cbba693b066\" + '_submit', self.submitCount); }); }","shinyVueReceive":"function(d) { var self = this, action = d['.action']; delete d['.action']; if (d.model) { Object.keys(d.model).forEach(function(k) { self.model[k] = d.model[k]; }); delete d.model; } function each(fs, cb) { fs.forEach(function(f) { (f.parts || [f]).forEach(function(p) { if (p.prop) cb(p); }); }); } if (d['.fields']) { var model = {}, rules = {}; self.fields.forEach(function(f, i) { if (f.markup && !d['.fields'].some(function(n) { return n.key === f.key; })) d['.fields'].splice(Math.min(i, d['.fields'].length), 0, f); }); d['.fields'].forEach(function(f) { if (f.markup && f.prop) { model[f.prop] = self.model[f.prop]; if (self.rules[f.prop]) rules[f.prop] = self.rules[f.prop]; } }); each(d['.fields'], function(f) { model[f.prop] = Object.prototype.hasOwnProperty.call(self.model, f.prop) ? self.model[f.prop] : f.value; if (f.rules) rules[f.prop] = f.rules; delete f.value; delete f.rules; }); self.model = model; self.rules = rules; self.fields = d['.fields']; delete d['.fields']; } if (d['.errors']) { Object.keys(d['.errors']).forEach(function(k) { each(self.fields, function(f) { if (f.prop === k) f.error = d['.errors'][k] || ''; }); }); delete d['.errors']; } if (action === 'validate') self.handleSubmit(); else if (action === 'reset') self.handleReset(); else if (action === 'clearValidate') { if (self.$refs.form) self.$refs.form.clearValidate(d.props || undefined); delete d.props; } return d; }","handleReset":"function() { this.$refs.form.resetFields(); }"}},"input":"model","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"form":{"size":"size","disabled":"disabled","show-message":"showMessage","inline-message":"inlineMessage","status-icon":"statusIcon","hide-required-asterisk":"hideRequiredAsterisk","label-suffix":"labelSuffix","validate-on-rule-change":"validateOnRuleChange","require-asterisk-position":"requireAsteriskPosition","scroll-into-view-options":"scrollIntoViewOptions","scroll-to-error":"scrollToError"}},"generated":true,"evals":["options.methods.handleSubmit","options.methods.shinyVueReceive","options.methods.handleReset"]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div id="name" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="name_container" style="display: contents">
#>   <el-input v-bind="$optional(&#39;input&#39;)" v-model="value" :type="type" :readonly="readonly" :clearable="clearable" :show-password="showPassword" :show-word-limit="showWordLimit" :autosize="autosize" :prefix-icon="prefixIcon" :suffix-icon="suffixIcon" @change="handleChange"></el-input>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":"","type":"text","readonly":false,"clearable":false,"showPassword":false,"showWordLimit":false,"autosize":false,"prefixIcon":null,"suffixIcon":null,"disabled":null,"size":null,"placeholder":null,"maxlength":null,"rows":null,"label":null,"autocomplete":null,"autofocus":null,"name":null,"form":null,"minlength":null,"max":null,"min":null,"step":null,"resize":null,"tabindex":null,"validateEvent":null,"ariaLabel":null,"clearIcon":null,"countGraphemes":null,"formatter":null,"inputStyle":null,"inputmode":null,"parser":null,"wordLimitPosition":null},"methods":{"handleChange":"function(value) { }"}},"input":"value","rate":{"policy":"debounce","delay":250},"type":null,"use":["shinyElement.plugin"],"optional":{"input":{"disabled":"disabled","size":"size","placeholder":"placeholder","maxlength":"maxlength","rows":"rows","label":"label","autocomplete":"autocomplete","autofocus":"autofocus","name":"name","form":"form","minlength":"minlength","max":"max","min":"min","step":"step","resize":"resize","tabindex":"tabindex","validate-event":"validateEvent","aria-label":"ariaLabel","clear-icon":"clearIcon","count-graphemes":"countGraphemes","formatter":"formatter","input-style":"inputStyle","inputmode":"inputmode","parser":"parser","word-limit-position":"wordLimitPosition"}},"evals":["options.methods.handleChange"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-input v-bind="$optional(&#39;input&#39;)" v-model="value" :type="type" :readonly="readonly" :clearable="clearable" :show-password="showPassword" :show-word-limit="showWordLimit" :autosize="autosize" :prefix-icon="prefixIcon" :suffix-icon="suffixIcon" @change="handleChange"></el-input></script>
#>     </div>
#>     <div id="city" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="city_container" style="display: contents">
#>   <el-select v-bind="$optional(&#39;select&#39;)" v-model="value" :multiple="multiple" :clearable="clearable" :filterable="filterable" :multiple-limit="multipleLimit" :collapse-tags="collapseTags" @change="handleChange" :remote-method="remoteMethod === null ? elRemoteQuery : remoteMethod" @end-reached="svEmitEndReached">
#>     <template v-for="o in options" :key="o.options ? &#39;group:&#39; + o.label : o.value">
#>       <el-option-group v-if="o.options" :label="o.label" :disabled="o.disabled">
#>         <el-option v-for="opt in o.options" :key="opt.value" :value="opt.value" :label="opt.label" :disabled="opt.disabled"></el-option>
#>       </el-option-group>
#>       <template v-else>
#>         <el-option v-for="opt in [o]" :key="opt.value" :value="opt.value" :label="opt.label" :disabled="opt.disabled"></el-option>
#>       </template>
#>     </template>
#>   </el-select>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":"","options":[{"value":"Beijing","label":"Beijing"},{"value":"Shanghai","label":"Shanghai"}],"multiple":false,"clearable":false,"filterable":false,"multipleLimit":0,"collapseTags":false,"remoteMethod":null,"disabled":null,"placeholder":null,"size":null,"valueKey":null,"name":null,"autocomplete":null,"automaticDropdown":null,"allowCreate":null,"loading":null,"loadingText":null,"noMatchText":null,"noDataText":null,"popperClass":null,"reserveKeyword":null,"defaultFirstOption":null,"remote":null,"filterMethod":null,"appendTo":null,"ariaLabel":null,"clearIcon":null,"collapseTagsTooltip":null,"debounce":null,"effect":null,"emptyValues":null,"fallbackPlacements":null,"fitInputWidth":null,"maxCollapseTags":null,"offset":null,"persistent":null,"placement":null,"popperOptions":null,"popperStyle":null,"remoteShowSuffix":null,"showArrow":null,"suffixIcon":null,"suffixTransition":null,"tabindex":null,"tagEffect":null,"tagType":null,"tagTooltip":null,"teleported":null,"validateEvent":null,"valueOnClear":null},"methods":{"svEmitEndReached":"function() { window.shinyVue.emit('city', 'end_reached', arguments); }","elRemoteQuery":"function(query) {\n  if (!(window.Shiny && Shiny.setInputValue)) return;\n  var self = this, n = this._elQueryN = (this._elQueryN || 0) + 1;\n  this.loading = true;\n  clearTimeout(this._elQueryTimer);\n  this._elQueryTimer = setTimeout(function() {\n    if (self._elQueryN !== n || !self.loading) return;\n    self.loading = false;\n    console.warn('[shiny.element] no answer to input$city_query within ' + window.shinyVue.askTimeout / 1000 + ' s');\n  }, window.shinyVue.askTimeout);\n  window.Shiny && Shiny.setInputValue && Shiny.setInputValue('city_query', query, {priority: 'event'});\n}","handleChange":"function(value) { }","shinyVueReceive":"function(d) { var multiple = 'multiple' in d ? d.multiple : this.multiple; if ('value' in d && multiple && d.value !== null && !Array.isArray(d.value)) d.value = [d.value]; return d; }"}},"input":"value","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"select":{"disabled":"disabled","placeholder":"placeholder","size":"size","value-key":"valueKey","name":"name","autocomplete":"autocomplete","automatic-dropdown":"automaticDropdown","allow-create":"allowCreate","loading":"loading","loading-text":"loadingText","no-match-text":"noMatchText","no-data-text":"noDataText","popper-class":"popperClass","reserve-keyword":"reserveKeyword","default-first-option":"defaultFirstOption","remote":"remote","filter-method":"filterMethod","append-to":"appendTo","aria-label":"ariaLabel","clear-icon":"clearIcon","collapse-tags-tooltip":"collapseTagsTooltip","debounce":"debounce","effect":"effect","empty-values":"emptyValues","fallback-placements":"fallbackPlacements","fit-input-width":"fitInputWidth","max-collapse-tags":"maxCollapseTags","offset":"offset","persistent":"persistent","placement":"placement","popper-options":"popperOptions","popper-style":"popperStyle","remote-show-suffix":"remoteShowSuffix","show-arrow":"showArrow","suffix-icon":"suffixIcon","suffix-transition":"suffixTransition","tabindex":"tabindex","tag-effect":"tagEffect","tag-type":"tagType","tag-tooltip":"tagTooltip","teleported":"teleported","validate-event":"validateEvent","value-on-clear":"valueOnClear"}},"evals":["options.methods.svEmitEndReached","options.methods.elRemoteQuery","options.methods.handleChange","options.methods.shinyVueReceive"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-select v-bind="$optional(&#39;select&#39;)" v-model="value" :multiple="multiple" :clearable="clearable" :filterable="filterable" :multiple-limit="multipleLimit" :collapse-tags="collapseTags" @change="handleChange" :remote-method="remoteMethod === null ? elRemoteQuery : remoteMethod" @end-reached="svEmitEndReached">
#>   <template v-for="o in options" :key="o.options ? &#39;group:&#39; + o.label : o.value">
#>     <el-option-group v-if="o.options" :label="o.label" :disabled="o.disabled">
#>       <el-option v-for="opt in o.options" :key="opt.value" :value="opt.value" :label="opt.label" :disabled="opt.disabled"></el-option>
#>     </el-option-group>
#>     <template v-else>
#>       <el-option v-for="opt in [o]" :key="opt.value" :value="opt.value" :label="opt.label" :disabled="opt.disabled"></el-option>
#>     </template>
#>   </template>
#> </el-select></script>
#>     </div>
#>   </div>
#> </div>

el_form(
  el_form_item(
    "Activity time",
    el_form_field("date1", "date-picker", style = "width: 100%"),
    "-",
    el_form_field("date2", "time-picker", style = "width: 100%")
  )
)
#> <div id="el_form_eb30dc7d-d4c7-4b57-8eb4-173efe33e069" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="el_form_eb30dc7d-d4c7-4b57-8eb4-173efe33e069_container" style="display: contents">
#>   <el-form v-bind="$optional(&#39;form&#39;)" :model="model" :rules="rules" ref="form" :label-width="labelWidth" :label-position="labelPosition" :inline="inline">
#>     <el-form-item v-for="f in fields" :key="f.key || f.prop" :prop="f.prop" :label="f.label" :required="f.required" :rules="f.rules" :error="f.error" :label-width="f.labelWidth" :size="f.size" :inline-message="f.inlineMessage" :show-message="f.showMessage" :label-position="f.labelPosition" :validate-status="f.validateStatus" :for="f.for"><template v-slot:label><span v-if="f.labelHtml" v-html="f.labelHtml"></span><span v-else>{{f.label}}</span></template><template v-slot:error="scope"><div class="el-form-item__error"><span v-if="f.errorHtml" v-html="f.errorHtml"></span><span v-else>{{scope.error}}</span></div></template><el-row v-if="f.parts" :gutter="f.gutter" style="width: 100%"><el-col v-for="p in f.parts" :key="p.key || p.prop" :span="p.span" :style="p.separator ? 'text-align: center' : undefined"><span v-if="p.separator" style="color: var(--el-text-color-secondary)">{{ p.separator }}</span><el-form-item v-else :prop="p.prop" :required="p.required" :error="p.error" :size="p.size" :show-message="p.showMessage"><component :is="p.tag" v-model="model[p.prop]" v-bind="p.props"><template v-if="p.text">{{ p.text }}</template><component v-for="o in (p.options || [])" :is="p.optionTag" :key="o.value" v-bind="p.optionProps" :label="o.label" :value="o.value"><template v-if="o.text">{{ o.text }}</template></component></component></el-form-item></el-col></el-row>
#>     <template v-else><component :is="f.tag" v-model="model[f.prop]" v-bind="f.props"><template v-if="f.text">{{ f.text }}</template><component v-for="o in (f.options || [])" :is="f.optionTag" :key="o.value" v-bind="f.optionProps" :label="o.label" :value="o.value"><template v-if="o.text">{{ o.text }}</template></component></component></template></el-form-item>
#>     <el-form-item><el-button type="primary" @click="handleSubmit">{{ submitLabel }}</el-button></el-form-item>
#>   </el-form>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"model":{"date1":"","date2":""},"rules":{},"fields":[{"key":"date1+date2","label":"Activity time","parts":[{"prop":"date1","tag":"el-date-picker","props":{"style":"width: 100%"},"span":11},{"separator":"-","span":2,"key":"sep2"},{"prop":"date2","tag":"el-time-picker","props":{"style":"width: 100%"},"span":11}]}],"labelWidth":"100px","labelPosition":"right","inline":false,"submitLabel":"Submit","resetLabel":"","submitCount":0,"valid":false,"size":null,"disabled":null,"showMessage":null,"inlineMessage":null,"statusIcon":null,"hideRequiredAsterisk":null,"labelSuffix":null,"validateOnRuleChange":null,"requireAsteriskPosition":null,"scrollIntoViewOptions":null,"scrollToError":null},"methods":{"handleSubmit":"function() { var self = this; this.$refs.form.validate(function(ok) { self.submitCount++; self.valid = ok; window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"el_form_eb30dc7d-d4c7-4b57-8eb4-173efe33e069\" + '_valid', ok); window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"el_form_eb30dc7d-d4c7-4b57-8eb4-173efe33e069\" + '_submit', self.submitCount); }); }","shinyVueReceive":"function(d) { var self = this, action = d['.action']; delete d['.action']; if (d.model) { Object.keys(d.model).forEach(function(k) { self.model[k] = d.model[k]; }); delete d.model; } function each(fs, cb) { fs.forEach(function(f) { (f.parts || [f]).forEach(function(p) { if (p.prop) cb(p); }); }); } if (d['.fields']) { var model = {}, rules = {}; self.fields.forEach(function(f, i) { if (f.markup && !d['.fields'].some(function(n) { return n.key === f.key; })) d['.fields'].splice(Math.min(i, d['.fields'].length), 0, f); }); d['.fields'].forEach(function(f) { if (f.markup && f.prop) { model[f.prop] = self.model[f.prop]; if (self.rules[f.prop]) rules[f.prop] = self.rules[f.prop]; } }); each(d['.fields'], function(f) { model[f.prop] = Object.prototype.hasOwnProperty.call(self.model, f.prop) ? self.model[f.prop] : f.value; if (f.rules) rules[f.prop] = f.rules; delete f.value; delete f.rules; }); self.model = model; self.rules = rules; self.fields = d['.fields']; delete d['.fields']; } if (d['.errors']) { Object.keys(d['.errors']).forEach(function(k) { each(self.fields, function(f) { if (f.prop === k) f.error = d['.errors'][k] || ''; }); }); delete d['.errors']; } if (action === 'validate') self.handleSubmit(); else if (action === 'reset') self.handleReset(); else if (action === 'clearValidate') { if (self.$refs.form) self.$refs.form.clearValidate(d.props || undefined); delete d.props; } return d; }","handleReset":"function() { this.$refs.form.resetFields(); }"}},"input":"model","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"form":{"size":"size","disabled":"disabled","show-message":"showMessage","inline-message":"inlineMessage","status-icon":"statusIcon","hide-required-asterisk":"hideRequiredAsterisk","label-suffix":"labelSuffix","validate-on-rule-change":"validateOnRuleChange","require-asterisk-position":"requireAsteriskPosition","scroll-into-view-options":"scrollIntoViewOptions","scroll-to-error":"scrollToError"}},"generated":true,"evals":["options.methods.handleSubmit","options.methods.shinyVueReceive","options.methods.handleReset"]}</script>
#> </div>
```
