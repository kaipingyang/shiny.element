# Element Plus Form

A form that owns its state, the way Element Plus intends: one Vue
instance holding a `model` of all field values plus the validation
rules, with async-validator running them on blur or change.

## Usage

``` r
el_form(
  ...,
  id = NULL,
  label_width = "100px",
  label_position = "right",
  inline = FALSE,
  size = NULL,
  submit_label = "Submit",
  reset_label = NULL,
  disabled = NULL,
  show_message = NULL,
  inline_message = NULL,
  status_icon = NULL,
  hide_required_asterisk = NULL,
  label_suffix = NULL,
  validate_on_rule_change = NULL,
  require_asterisk_position = NULL,
  scroll_into_view_options = NULL,
  scroll_to_error = NULL,
  width = NULL,
  slots = NULL,
  events = NULL,
  on = NULL,
  session = NULL
)

update_el_form(
  session = shiny::getDefaultReactiveDomain(),
  id,
  model = NULL,
  rules = NULL,
  label_width = NULL,
  label_position = NULL,
  fields = NULL,
  errors = NULL,
  inline = NULL,
  size = NULL,
  submit_label = NULL,
  reset_label = NULL,
  disabled = NULL,
  status_icon = NULL,
  hide_required_asterisk = NULL,
  validate_on_rule_change = NULL,
  require_asterisk_position = NULL,
  scroll_into_view_options = NULL,
  scroll_to_error = NULL
)
```

## Arguments

- ...:

  Fields, from
  [`el_form_field()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_field.md)
  and
  [`el_form_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_item.md).

- id:

  Form ID (auto-generated if NULL).

- label_width:

  Label column width, e.g. `"100px"`.

- label_position:

  `"right"` (default), `"left"` or `"top"`.

- inline:

  Lay the fields out in a row.

- size:

  Size: `"large"`, `"default"` or `"small"`; `NULL` follows the form or
  the page.

- submit_label:

  Submit button text. `NULL` renders no button, in which case drive the
  form with
  [`el_form_validate()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_validate.md).

- reset_label:

  Reset button text. `NULL` renders no button.

- disabled:

  Whether every control in the form is disabled.

- show_message:

  Whether to show validation messages. Default `TRUE`.

- inline_message:

  Whether to show validation messages inline.

- status_icon:

  Whether to show a validation status icon in each field.

- hide_required_asterisk:

  Whether to hide the asterisk next to required fields' labels.

- label_suffix:

  Suffix appended to every label.

- validate_on_rule_change:

  Whether changing the rules triggers validation immediately.

- require_asterisk_position:

  Position of asterisk. Element Plus's `require-asterisk-position`
  ('left' \| 'right').

- scroll_into_view_options:

  When validation fails, it scrolls to the first error item based on the
  scrollIntoView option. scrollIntoView. Element Plus's
  `scroll-into-view-options` (ScrollIntoViewOptions / boolean).

- scroll_to_error:

  When validation fails, scroll to the first error form entry. Element
  Plus's `scroll-to-error` (boolean).

- width:

  Component width, as a CSS unit – `"200px"`, `"50%"`, or a number taken
  as pixels. Element's own markup carries it, so it behaves like the
  `width` argument of a Shiny input.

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

  In `el_form()`, deprecated: inside a module, wrap `id` in `ns()`, as
  for any Shiny input; a session given here namespaces `id` once more,
  with a warning. In `update_el_form()`, the Shiny session, the current
  one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

- model:

  New field values. Merged into the existing model, so a partial list
  only changes the fields it names.

- rules:

  New validation rules, as a named list of
  [`el_rule()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_rule.md)
  lists keyed by `prop`. Replaces the rule set.

- fields:

  The form's fields, as
  [`el_form_field()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_field.md)s
  – the whole list, in order, so a field can be added, removed or moved:
  Element's "add or delete form items dynamically". A field already in
  the form keeps what was entered; a new one starts from its `value`; a
  removed one leaves the model. Each field's rules come with it. An
  [`el_form_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_item.md)
  holding components keeps its place, its value and its rules.

- errors:

  Error messages from the server, as a named list keyed by `prop` –
  `list(email = "That address is taken")` – shown on the field as
  Element's `error` shows them. `""` clears one.

## Value

A Shiny UI element.

## Details

Fields are declared with
[`el_form_field()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_field.md),
or written as the package's own components inside
[`el_form_item()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_form_item.md)
– `el_form_item("Name", el_input("name"))` – as upstream writes
`<el-input>` inside `<el-form-item>`. Either way the form holds every
value in its `model`, checks them with its rules and reports them on
submit. A component in an item also reports its own `input$<id>` as it
changes, and keeps its `update_el_*()`; `update_el_form(fields =)`
changes the declared fields only, the items holding components keeping
their place.

## Shiny inputs

|  |  |  |
|----|----|----|
| Input | Reported | Value |
| `input$<id>` | unasked | the whole model, on load and on every submit |
| `input$<id>_valid` | unasked | `TRUE` when the last submit passed validation |
| `input$<id>_submit` | unasked | a submit counter |
| `input$<id>_validate` | `events = "validate"` | triggers after a form item is validated |

The same list as `el_events("el_form")`, which says how an event's
arguments travel.

The model is deliberately *not* sent on every keystroke: that is the
point of the form owning its state rather than each field reporting
separately.

## Element methods

Callable with
[`call_el()`](https://kaipingyang.github.io/shiny.element/dev/reference/call_el.md):

- `clearValidate()` – Clear validation message for certain fields. The
  parameter is prop name or an array of prop names of the...

- `clearValidate()` – Remove validation status of the field

- `resetField()` – Reset current field and remove validation result

- `resetFields()` – Reset all the fields and remove validation result

- [`validate()`](https://rdrr.io/pkg/shiny/man/validate.html) – Validate
  the whole form. Takes a callback as a param. After validation, the
  callback will be executed with...

- `validateField()` – Validate one or several form items

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `width` (the mount point's style).

## Updating from the server

`update_el_form()` changes the component from the server.

Every other argument of `el_form()` that can change once it is drawn is
an argument here too, under the same name. One left `NULL` stays as it
is; `NA` returns it to Element's default.

`update_el_form()` is called for its side effect and returns `NULL`
invisibly.

## Examples

``` r
el_form(
  id = "signup",
  label_width = "100px",
  el_form_field(
    "name",
    "input",
    label = "Name",
    rules = el_rule(required = TRUE, message = "Name is required")
  ),
  el_form_field(
    "age",
    "input-number",
    label = "Age",
    value = 18,
    min = 0,
    max = 150
  ),
  el_form_field(
    "city",
    "select",
    label = "City",
    choices = c(Beijing = "bj", Shanghai = "sh"),
    rules = el_rule(
      required = TRUE,
      message = "Pick a city",
      trigger = "change"
    )
  )
)
#> <div id="signup" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="signup_container" style="display: contents">
#>   <el-form v-bind="$optional(&#39;form&#39;)" :model="model" :rules="rules" ref="form" :label-width="labelWidth" :label-position="labelPosition" :inline="inline">
#>     <el-form-item v-for="f in fields" :key="f.key || f.prop" :prop="f.prop" :label="f.label" :required="f.required" :rules="f.rules" :error="f.error" :label-width="f.labelWidth" :size="f.size" :inline-message="f.inlineMessage" :show-message="f.showMessage" :label-position="f.labelPosition" :validate-status="f.validateStatus" :for="f.for"><template v-slot:label><span v-if="f.labelHtml" v-html="f.labelHtml"></span><span v-else>{{f.label}}</span></template><template v-slot:error="scope"><div class="el-form-item__error"><span v-if="f.errorHtml" v-html="f.errorHtml"></span><span v-else>{{scope.error}}</span></div></template><el-row v-if="f.parts" :gutter="f.gutter" style="width: 100%"><el-col v-for="p in f.parts" :key="p.key || p.prop" :span="p.span" :style="p.separator ? 'text-align: center' : undefined"><span v-if="p.separator" style="color: var(--el-text-color-secondary)">{{ p.separator }}</span><el-form-item v-else :prop="p.prop" :required="p.required" :error="p.error" :size="p.size" :show-message="p.showMessage"><component :is="p.tag" v-model="model[p.prop]" v-bind="p.props"><template v-if="p.text">{{ p.text }}</template><component v-for="o in (p.options || [])" :is="p.optionTag" :key="o.value" v-bind="p.optionProps" :label="o.label" :value="o.value"><template v-if="o.text">{{ o.text }}</template></component></component></el-form-item></el-col></el-row>
#>     <template v-else><component :is="f.tag" v-model="model[f.prop]" v-bind="f.props"><template v-if="f.text">{{ f.text }}</template><component v-for="o in (f.options || [])" :is="f.optionTag" :key="o.value" v-bind="f.optionProps" :label="o.label" :value="o.value"><template v-if="o.text">{{ o.text }}</template></component></component></template></el-form-item>
#>     <el-form-item><el-button type="primary" @click="handleSubmit">{{ submitLabel }}</el-button></el-form-item>
#>   </el-form>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"model":{"name":"","age":18,"city":""},"rules":{"name":[{"required":true,"message":"Name is required","trigger":"blur"}],"city":[{"required":true,"message":"Pick a city","trigger":"change"}]},"fields":[{"prop":"name","label":"Name","tag":"el-input","props":[]},{"prop":"age","label":"Age","tag":"el-input-number","props":{"min":0,"max":150}},{"prop":"city","label":"City","tag":"el-select","props":[],"optionTag":"el-option","options":[{"label":"Beijing","value":"bj","text":""},{"label":"Shanghai","value":"sh","text":""}]}],"labelWidth":"100px","labelPosition":"right","inline":false,"submitLabel":"Submit","resetLabel":"","submitCount":0,"valid":false,"size":null,"disabled":null,"showMessage":null,"inlineMessage":null,"statusIcon":null,"hideRequiredAsterisk":null,"labelSuffix":null,"validateOnRuleChange":null,"requireAsteriskPosition":null,"scrollIntoViewOptions":null,"scrollToError":null},"methods":{"handleSubmit":"function() { var self = this; this.$refs.form.validate(function(ok) { self.submitCount++; self.valid = ok; window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"signup\" + '_valid', ok); window.Shiny && Shiny.setInputValue && Shiny.setInputValue(\"signup\" + '_submit', self.submitCount); }); }","shinyVueReceive":"function(d) { var self = this, action = d['.action']; delete d['.action']; if (d.model) { Object.keys(d.model).forEach(function(k) { self.model[k] = d.model[k]; }); delete d.model; } function each(fs, cb) { fs.forEach(function(f) { (f.parts || [f]).forEach(function(p) { if (p.prop) cb(p); }); }); } if (d['.fields']) { var model = {}, rules = {}; self.fields.forEach(function(f, i) { if (f.markup && !d['.fields'].some(function(n) { return n.key === f.key; })) d['.fields'].splice(Math.min(i, d['.fields'].length), 0, f); }); d['.fields'].forEach(function(f) { if (f.markup && f.prop) { model[f.prop] = self.model[f.prop]; if (self.rules[f.prop]) rules[f.prop] = self.rules[f.prop]; } }); each(d['.fields'], function(f) { model[f.prop] = Object.prototype.hasOwnProperty.call(self.model, f.prop) ? self.model[f.prop] : f.value; if (f.rules) rules[f.prop] = f.rules; delete f.value; delete f.rules; }); self.model = model; self.rules = rules; self.fields = d['.fields']; delete d['.fields']; } if (d['.errors']) { Object.keys(d['.errors']).forEach(function(k) { each(self.fields, function(f) { if (f.prop === k) f.error = d['.errors'][k] || ''; }); }); delete d['.errors']; } if (action === 'validate') self.handleSubmit(); else if (action === 'reset') self.handleReset(); else if (action === 'clearValidate') { if (self.$refs.form) self.$refs.form.clearValidate(d.props || undefined); delete d.props; } return d; }","handleReset":"function() { this.$refs.form.resetFields(); }"}},"input":"model","rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"form":{"size":"size","disabled":"disabled","show-message":"showMessage","inline-message":"inlineMessage","status-icon":"statusIcon","hide-required-asterisk":"hideRequiredAsterisk","label-suffix":"labelSuffix","validate-on-rule-change":"validateOnRuleChange","require-asterisk-position":"requireAsteriskPosition","scroll-into-view-options":"scrollIntoViewOptions","scroll-to-error":"scrollToError"}},"evals":["options.methods.handleSubmit","options.methods.shinyVueReceive","options.methods.handleReset"]}</script>
#> </div>

if (interactive()) {
  library(shiny)
  library(shiny.element)
  ui <- el_page(
    el_form(
      id = "signup",
      label_width = "100px",
      reset_label = "Reset",
      el_form_field(
        "name",
        "input",
        label = "Name",
        rules = el_rule(required = TRUE, message = "Required")
      ),
      el_form_field(
        "email",
        "input",
        label = "Email",
        rules = el_rule(type = "email", message = "Invalid email")
      )
    ),
    verbatimTextOutput("out")
  )
  server <- function(input, output, session) {
    output$out <- renderPrint({
      req(input$signup_submit)
      if (!isTRUE(input$signup_valid)) {
        return("Please fix the errors above")
      }
      input$signup
    })
  }
  shinyApp(ui, server)
}
if (interactive()) {
  # Prefill the form from the server
  update_el_form(session, "signup", model = list(name = "Ada", age = 36))

  # A check only the server can make
  update_el_form(
    session,
    "signup",
    errors = list(email = "That address is taken")
  )
}
```
