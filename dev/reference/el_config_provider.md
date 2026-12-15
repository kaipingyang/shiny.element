# Element Plus Config Provider

Settings for the components inside it: their size, the button and link
defaults, the card's, the dialog's and message's, the empty values, and
their language. The page's own – its locale, size, z-index – are
el_page()'s.

## Usage

``` r
el_config_provider(
  ...,
  id = NULL,
  locale = NULL,
  size = NULL,
  button = NULL,
  link = NULL,
  dialog = NULL,
  message = NULL,
  experimental_features = NULL,
  empty_values = NULL,
  value_on_clear = NULL,
  table = NULL,
  card = NULL,
  width = NULL,
  slots = NULL
)

update_el_config_provider(
  session = shiny::getDefaultReactiveDomain(),
  id,
  locale = NULL,
  card = NULL,
  size = NULL,
  button = NULL,
  link = NULL,
  dialog = NULL,
  message = NULL,
  experimental_features = NULL,
  empty_values = NULL,
  value_on_clear = NULL,
  table = NULL
)
```

## Arguments

- ...:

  Its content: any Shiny UI. Components of this package are rendered
  there as its children, each keeping its own id and `update_el_*()`.

- id:

  Component ID. Auto-generated if `NULL`.

- locale:

  The language of the components inside it, as
  [`el_locale_dependency()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_locale_dependency.md)
  names one (`"zh-cn"`), where `el_page(locale =)` sets the page's.
  Element Plus's `locale`. Or
  [`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
  of a locale object, as upstream's `:locale`:
  `"$vueStore.ui.zh ? ElementPlusLocaleZhCn : ElementPlusLocaleEn"`; the
  files of the locales it names come with it.

- size:

  Global component size. Element Plus's `size` ('large' \| 'default' \|
  'small').

- button:

  Button related configuration, see the following table. Element Plus's
  `button` (object).

- link:

  Link related configuration, see the following table. Element Plus's
  `link` (`{type?: string, underline?: boolean | string}`).

- dialog:

  Dialog related configuration, see the following table. Element Plus's
  `dialog` (object).

- message:

  Message related configuration, see the following table. Element Plus's
  `message` (`{max?: number}`).

- experimental_features:

  Features at experimental stage to be added, all features are default
  to be set to false. Element Plus's `experimental-features` (object).

- empty_values:

  Global empty values of components. Element Plus's `empty-values`
  (array).

- value_on_clear:

  Global clear return value. Element Plus's `value-on-clear` (string /
  number / boolean / Function, or `null`): a value as it is, a function
  as
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md),
  `null` as `JS("null")`. `NULL` leaves Element's default.

- table:

  Table related configuration, see the following table. Element Plus's
  `table` (object). Give it as
  [`JS()`](https://kaipingyang.github.io/shiny.element/dev/reference/JS.md).

- card:

  Card related configuration: `list(shadow = "hover")`, for the cards
  inside it that set no shadow of their own. Element Plus's `card`.

- width:

  Component width, as a CSS unit.

- slots:

  Named list of Element slot contents. A scoped slot is written with
  [`template()`](https://kaipingyang.github.io/shiny.element/dev/reference/template.md).

- session:

  Shiny session; the current one by default, as for
  [`shiny::updateTextInput()`](https://rdrr.io/pkg/shiny/man/updateTextInput.html).

## Value

A Shiny UI element.

## Shiny inputs

None: it reports nothing.

## Binding

Every argument can follow
[`v_bind()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
or
[`v_model()`](https://kaipingyang.github.io/shiny.element/dev/reference/v_bind.md)
except `width` (the mount point's style). Given a binding, `locale`
takes Element's own form, as it is; an R value is converted.

## Updating from the server

`update_el_config_provider()` changes the component from the server:
every argument of `el_config_provider()` that can change once it is
drawn, under the same name. One left `NULL` stays as it is; `NA` returns
it to Element's default.

`update_el_config_provider()` is called for its side effect and returns
`NULL` invisibly.

## Examples

``` r
el_config_provider(
  size = "small",
  button = list(autoInsertSpace = TRUE),
  el_button("a", "OK"),
  el_input("b")
)
#> <div id="el_config_provider_bcd41085-3c2e-40f4-95f8-54a6d328e60e" data-shiny-vue style="display: contents">
#>   <script type="text/x-template" data-shiny-vue-template><div id="el_config_provider_bcd41085-3c2e-40f4-95f8-54a6d328e60e_container" style="display: contents">
#>   <el-config-provider v-bind="$optional(&#39;config-provider&#39;)" :locale="$elLocale(locale)">
#>     <div class="el-provider-scope" style="display: contents" :data-card-shadow="card &amp;&amp; card.shadow ? card.shadow : &#39;&#39;" :data-dialog="dialog ? JSON.stringify(dialog) : &#39;&#39;" :data-config="JSON.stringify({&#39;locale&#39;: locale, &#39;size&#39;: size, &#39;button&#39;: button, &#39;link&#39;: link, &#39;card&#39;: card, &#39;dialog&#39;: dialog, &#39;message&#39;: message, &#39;table&#39;: table, &#39;emptyValues&#39;: emptyValues, &#39;valueOnClear&#39;: valueOnClear, &#39;experimentalFeatures&#39;: experimentalFeatures})">
#>       <shiny-vue-host of="a"></shiny-vue-host>
#>       <shiny-vue-host of="b"></shiny-vue-host>
#>     </div>
#>   </el-config-provider>
#> </div></script>
#>   <script type="application/json" data-shiny-vue-options>{"options":{"data":{"locale":null,"card":null,"size":"small","button":{"autoInsertSpace":true},"link":null,"dialog":null,"message":null,"experimentalFeatures":null,"emptyValues":null,"valueOnClear":null,"table":null},"methods":[]},"input":null,"rate":null,"type":null,"use":["shinyElement.plugin"],"optional":{"config-provider":{"card":"card","size":"size","button":"button","link":"link","dialog":"dialog","message":"message","experimental-features":"experimentalFeatures","empty-values":"emptyValues","value-on-clear":"valueOnClear","table":"table"}},"generated":true,"evals":[]}</script>
#>   <div data-shiny-vue-islands style="display: none">
#>     <div id="a" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="a_container" style="display: contents">
#>   <el-button v-bind="$optional(&#39;button&#39;)" :circle="circle" :loading="loading" :native-type="native_type" @click="handleClick">{{label}}</el-button>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"label":"OK","circle":false,"loading":false,"native_type":"button","count":0,"state":"ready","disabled":null,"size":null,"icon":null,"autofocus":false,"type":null,"plain":null,"round":null,"autoInsertSpace":null,"bg":null,"color":null,"dark":null,"dashed":null,"link":null,"loadingIcon":null,"tag":null,"text":null},"methods":{"handleClick":"function() { if (this.disabled || this.loading || this.state === 'busy') return; this.count++; }"}},"input":"count","rate":null,"type":"shiny.action","use":["shinyElement.plugin"],"optional":{"button":{"disabled":"disabled","size":"size","icon":"icon","autofocus":"autofocus","type":"type","plain":"plain","round":"round","auto-insert-space":"autoInsertSpace","bg":"bg","color":"color","dark":"dark","dashed":"dashed","link":"link","loading-icon":"loadingIcon","tag":"tag","text":"text"}},"evals":["options.methods.handleClick"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-button v-bind="$optional(&#39;button&#39;)" :circle="circle" :loading="loading" :native-type="native_type" @click="handleClick">{{label}}</el-button></script>
#>     </div>
#>     <div id="b" data-shiny-vue style="display: contents" data-shiny-vue-nested>
#>       <script type="text/x-template" data-shiny-vue-template><div id="b_container" style="display: contents">
#>   <el-input v-bind="$optional(&#39;input&#39;)" v-model="value" :type="type" :readonly="readonly" :clearable="clearable" :show-password="showPassword" :show-word-limit="showWordLimit" :autosize="autosize" :prefix-icon="prefixIcon" :suffix-icon="suffixIcon" @change="handleChange"></el-input>
#> </div></script>
#>       <script type="application/json" data-shiny-vue-options>{"options":{"data":{"value":"","type":"text","readonly":false,"clearable":false,"showPassword":false,"showWordLimit":false,"autosize":false,"prefixIcon":null,"suffixIcon":null,"disabled":null,"size":null,"placeholder":null,"maxlength":null,"rows":null,"label":null,"autocomplete":null,"autofocus":null,"name":null,"form":null,"minlength":null,"max":null,"min":null,"step":null,"resize":null,"tabindex":null,"validateEvent":null,"ariaLabel":null,"clearIcon":null,"countGraphemes":null,"formatter":null,"inputStyle":null,"inputmode":null,"parser":null,"wordLimitPosition":null},"methods":{"handleChange":"function(value) { }"}},"input":"value","rate":{"policy":"debounce","delay":250},"type":null,"use":["shinyElement.plugin"],"optional":{"input":{"disabled":"disabled","size":"size","placeholder":"placeholder","maxlength":"maxlength","rows":"rows","label":"label","autocomplete":"autocomplete","autofocus":"autofocus","name":"name","form":"form","minlength":"minlength","max":"max","min":"min","step":"step","resize":"resize","tabindex":"tabindex","validate-event":"validateEvent","aria-label":"ariaLabel","clear-icon":"clearIcon","count-graphemes":"countGraphemes","formatter":"formatter","input-style":"inputStyle","inputmode":"inputmode","parser":"parser","word-limit-position":"wordLimitPosition"}},"evals":["options.methods.handleChange"]}</script>
#>       <script type="text/x-template" data-shiny-vue-bare><el-input v-bind="$optional(&#39;input&#39;)" v-model="value" :type="type" :readonly="readonly" :clearable="clearable" :show-password="showPassword" :show-word-limit="showWordLimit" :autosize="autosize" :prefix-icon="prefixIcon" :suffix-icon="suffixIcon" @change="handleChange"></el-input></script>
#>     </div>
#>   </div>
#> </div>
```
