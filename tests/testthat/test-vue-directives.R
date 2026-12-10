# v_bind(), v_model(), v_on(): Vue's directives for a component's arguments,
# following the page's state in the browser with no round trip.

spec_of <- function(tag) {
  html <- paste(
    as.character(htmltools::renderTags(htmltools::as.tags(tag))$html),
    collapse = ""
  )
  m <- regmatches(
    html,
    gregexpr('application/json"[^>]*>.*?</script>', html, perl = TRUE)
  )[[1]]
  lapply(m, function(x) {
    jsonlite::fromJSON(
      sub("</script>$", "", sub('^application/json"[^>]*>', "", x)),
      simplifyVector = FALSE
    )
  })
}

render_vue_html <- function(tag) {
  paste(as.character(htmltools::renderTags(tag)$html), collapse = "")
}

test_that("v_bind() takes an expression, v_model() a path", {
  expect_s3_class(v_bind("$inputs.fold === 'collapse'"), "v_bind")
  expect_s3_class(v_bind("$route.params.id"), "vue_binding")
  # R's data is a string too once jsonlite has written it
  expect_equal(
    unclass(v_bind(jsonlite::toJSON(data.frame(a = 1:2))))[1],
    '[{"a":1},{"a":2}]'
  )
  for (p in c(
    "$vueStore.ui.open",
    "$vueStore.ui.items[0].done",
    "$vueStore['mod-ui'].open",
    "text"
  )) {
    expect_s3_class(v_model(p), "v_model")
  }
  # v_model() assigns: a path, nothing else
  for (p in list(
    "$vueStore.ui.open; alert(1)",
    "$vueStore.ui[open]",
    "a + b",
    c("$vueStore.a.b", "$vueStore.c.d"),
    NA_character_,
    1
  )) {
    expect_error(v_model(p), "something a value can be assigned to")
  }
  # on a component's argument, a store's field
  for (p in c("$vueStore.ui", "$inputs.size", "text")) {
    expect_error(
      el_switch("sw", value = v_model(p)),
      "writes back to a store's field"
    )
  }
  expect_error(v_bind(""), "one Vue expression")
  for (e in list("", NA_character_, 1)) {
    expect_error(v_on(e), "handlers by event")
  }
  expect_output(
    print(v_model("$vueStore.ui.open")),
    "<v_model> \\$vueStore.ui.open"
  )
})

test_that("a bound field travels as `bound`, its data a placeholder", {
  s <- spec_of(vue_app(
    "a",
    htmltools::tags$span("{{ size }} {{ open }}"),
    data = list(
      size = v_bind("$inputs.size"),
      open = v_model("$vueStore.ui.open"),
      n = 1
    )
  ))[[1]]
  expect_equal(s$bound$size, list(expr = "$inputs.size"))
  expect_equal(s$bound$open, list(expr = "$vueStore.ui.open", model = TRUE))
  expect_null(s$options$data$size)
  expect_equal(s$options$data$n, 1)
  # no binding, no `bound`
  s <- spec_of(vue_app("b", htmltools::tags$span(), data = list(n = 1)))[[1]]
  expect_null(s$bound)
})

test_that("a module's bindings carry its namespace, the expression untouched", {
  ns <- shiny::NS("m1")
  b <- v_bind("$inputs.size === 'large'", ns = ns)
  expect_equal(unclass(b)[1], "$inputs.size === 'large'")
  expect_equal(attr(b, "scope"), list(inputs = "m1-", store = "m1-"))
  # its id works as well as its NS()
  expect_equal(
    attr(v_model("$vueStore.ui.open", ns = "m1"), "scope"),
    attr(b, "scope")
  )
  expect_error(v_bind("x", ns = 1), "NS\\(\\) function or its id")
  # the articles' prefix: components' ids, so $inputs alone
  withr::local_options(shiny.vue.id_prefix = "ex-")
  expect_equal(attr(v_bind("$inputs.size"), "scope"), list(inputs = "ex-"))
  expect_equal(
    attr(v_bind("$inputs.size", ns = ns), "scope"),
    list(inputs = "ex-m1-", store = "m1-")
  )
  s <- spec_of(vue_app(
    "c",
    htmltools::tags$span(),
    data = list(x = v_bind("$inputs.size", ns = ns))
  ))[[1]]
  expect_equal(s$bound$x$scope, list(inputs = "ex-m1-", store = "m1-"))
})

test_that("v_on() in a module is run by the bridge; elsewhere it is inline", {
  html <- render_vue_html(el_button(
    "b",
    "Add",
    on = list(click = v_on("$vueStore.ui.n++", ns = shiny::NS("m1")))
  ))
  expect_match(html, "shinyVue.run(this", fixed = TRUE)
  expect_match(html, "$vueStore.ui.n++", fixed = TRUE)
  expect_match(html, "m1-", fixed = TRUE)
  html <- render_vue_html(el_button("b", "Add", on = list(click = v_on("n++"))))
  expect_match(html, "const $event = a[0]; n++;", fixed = TRUE)
})

test_that("a component's value may be bound either way", {
  # v_bind(): controlled; v_model(): shared
  s <- spec_of(el_switch("sw", value = v_bind("$inputs.other")))[[1]]
  expect_equal(s$bound$value, list(expr = "$inputs.other"))
  s <- spec_of(el_switch("sw", value = v_model("$vueStore.ui.on")))[[1]]
  expect_equal(s$bound$value$model, TRUE)
  # an optional prop
  s <- spec_of(el_space(
    id = "sp",
    size = v_bind("$inputs.size"),
    el_card("A")
  ))[[1]]
  expect_true("$inputs.size" %in% unlist(s$bound))
})

test_that("a whole field is bound, not a part of one", {
  expect_error(
    vue_app(
      "d",
      htmltools::tags$span(),
      data = list(x = list(a = v_bind("$vueStore.ui.a")))
    ),
    "bind a whole field"
  )
})

test_that("arguments R draws with say so rather than drop the binding", {
  expect_error(
    el_switch("sw", label = v_bind("$vueStore.ui.label")),
    "'label' of el_switch\\(\\) cannot follow v_bind\\(\\) or v_model"
  )
  expect_error(
    el_card("x", class = v_bind("$vueStore.ui.cls")),
    "'class' of el_card\\(\\) cannot follow"
  )
  expect_error(
    el_select("s", choices = "a", multiple = v_bind("$vueStore.ui.m")),
    "'multiple' of el_select\\(\\) cannot follow"
  )
})

test_that("a list or a flag argument keeps its binding", {
  s <- spec_of(el_checkbox_group(
    "cg",
    choices = c("a", "b"),
    selected = v_model("$vueStore.ui.picked")
  ))[[1]]
  expect_equal(s$bound$value$expr, "$vueStore.ui.picked")
  s <- spec_of(el_slider("sl", value = v_model("$vueStore.ui.n")))[[1]]
  expect_equal(s$bound$value$expr, "$vueStore.ui.n")
  s <- spec_of(el_slider(
    "sl",
    value = v_model("$vueStore.ui.r"),
    range = TRUE
  ))[[1]]
  expect_equal(s$bound$value$expr, "$vueStore.ui.r")
  s <- spec_of(el_color_picker(
    "cp",
    predefine = v_bind("$vueStore.ui.colors")
  ))[[1]]
  expect_true("$vueStore.ui.colors" %in% unlist(s$bound))
})

test_that("a badge or a link given a binding gets an instance of its own", {
  s <- spec_of(el_badge(
    el_button("b", "Mail"),
    value = v_bind("$vueStore.ui.n")
  ))
  expect_true("$vueStore.ui.n" %in% unlist(lapply(s, `[[`, "bound")))
  s <- spec_of(el_link("Go", href = v_bind("$vueStore.ui.href")))
  expect_true("$vueStore.ui.href" %in% unlist(lapply(s, `[[`, "bound")))
})

test_that("containers follow state, as any component does", {
  bound <- function(x) {
    html <- paste(as.character(x), collapse = "")
    m <- regmatches(html, regexpr('data-shiny-vue-bind="[^"]*"', html))
    if (!length(m)) {
      return(NULL)
    }
    json <- gsub("&quot;", '"', sub('^data-shiny-vue-bind="(.*)"$', "\\1", m))
    jsonlite::fromJSON(json, simplifyVector = FALSE)
  }
  # dialogs and drawers are Vue components: their bindings are their spec's
  d <- el_dialog("dlg", visible = v_model("$vueStore.ui.open"))
  expect_equal(
    vue_spec_of(d)$bound,
    list(visible = list(expr = "$vueStore.ui.open", model = TRUE))
  )
  expect_equal(
    vue_spec_of(el_drawer(
      "dr",
      visible = v_model("$vueStore.ui.drawer"),
      direction = v_bind("$inputs.edge")
    ))$bound,
    list(
      visible = list(expr = "$vueStore.ui.drawer", model = TRUE),
      direction = list(expr = "$inputs.edge")
    )
  )
  # the tabs are a Vue component: their bindings are their spec's
  tabs <- list(list(name = "a", label = "A"), list(name = "b", label = "B"))
  expect_equal(
    names(
      vue_spec_of(el_tabs(
        "t",
        tabs = tabs,
        value = v_model("$vueStore.ui.tab"),
        tab_position = v_bind("$inputs.pos")
      ))$bound
    ),
    c("selected", "tabPosition")
  )
  # the collapse is a Vue component: its bindings are its spec's
  expect_equal(
    names(
      vue_spec_of(el_collapse(
        "c",
        items = list(list(name = "p", title = "P", content = "x")),
        value = v_model("$vueStore.ui.open_panels"),
        expand_icon_position = v_bind("$inputs.side")
      ))$bound
    ),
    c("value", "expandIconPosition")
  )
  # what no update can set is drawn in R
  expect_error(
    el_dialog("dlg", footer = v_bind("$vueStore.ui.f")),
    "'footer' of el_dialog\\(\\) cannot follow"
  )
  expect_null(bound(el_dialog("dlg")))
})

# Every argument of every component, given v_bind() or v_model(): bound (a field the
# bridge follows, or a container's attribute), or an error -- never dropped,
# which would draw the path as text or ignore it with nothing said. The
# components' minimal calls are tools/api-coverage.R's fixtures.
test_that("no argument of any component drops a binding", {
  src <- testthat::test_path("..", "..", "tools", "api-coverage.R")
  skip_if_not(file.exists(src), "tools/ is not in the built package")
  fixtures <- NULL
  for (e in parse(src)) {
    if (
      is.call(e) &&
        identical(e[[1]], as.name("<-")) &&
        identical(e[[2]], as.name("fixtures"))
    ) {
      fixtures <- eval(e[[3]])
    }
  }
  expect_true(is.list(fixtures))
  ns <- asNamespace("shiny.element")
  fns <- sort(grep("^el_", getNamespaceExports("shiny.element"), value = TRUE))
  not_components <- c(
    "el_widget",
    "el_page",
    "el_theme",
    "el_events",
    "el_locales",
    "el_locale_dependency",
    "el_layout_css_dependency",
    "el_feedback_dependency",
    "el_table_output",
    "el_calendar_output",
    "el_table_data",
    "el_calendar_events",
    "el_table_row",
    "el_upload_file",
    "el_load_children",
    "el_upload_clear"
  )
  fns <- setdiff(
    fns,
    c(
      not_components,
      grep(
        "^el_(message|notification|loading|form_(validate|reset|clear_validate))",
        fns,
        value = TRUE
      )
    )
  )
  skip_args <- c("id", "...", "session", "events", "on", "slots")
  dropped <- character()
  for (fn in fns) {
    f <- get(fn, envir = ns)
    base <- fixtures[[fn]] %||% list()
    if (length(base) && (is.null(names(base)) || !nzchar(names(base)[1]))) {
      names(base)[1] <- names(formals(f))[1]
    }
    # with an id and without: some draw plain markup without one
    for (with_id in c(TRUE, FALSE)) {
      b <- base
      if (with_id && "id" %in% names(formals(f)) && is.null(b$id)) {
        b$id <- "x"
      }
      if (inherits(try(do.call(f, b), silent = TRUE), "try-error")) {
        next
      }
      for (a in setdiff(names(formals(f)), c(skip_args, names(b)))) {
        args <- b
        args[[a]] <- v_model("$vueStore.s.f")
        out <- tryCatch(
          {
            x <- do.call(f, args)
            html <- paste(
              as.character(htmltools::renderTags(htmltools::as.tags(x))$html),
              collapse = ""
            )
            grepl('"bound"', html, fixed = TRUE) ||
              grepl("data-shiny-vue-bind", html, fixed = TRUE)
          },
          error = function(e) TRUE
        )
        if (!out) dropped <- c(dropped, paste0(fn, "(", a, ")"))
      }
    }
  }
  expect_equal(unique(dropped), character())
})

test_that("directives in a template are the attributes they stand for", {
  html <- render_vue_html(.vue_directives(htmltools::tags$div(
    htmltools::tags$li(
      v_for("item in items", key = "item.id"),
      "{{ item.name }}"
    ),
    htmltools::tags$p(v_if("ok"), "yes"),
    htmltools::tags$p(v_else_if("maybe"), "perhaps"),
    htmltools::tags$p(v_else(), "no"),
    htmltools::tags$p(v_show("seen"), v_once(), v_html("raw")),
    htmltools::tags$span(v_text("msg"), v_pre(), v_memo("[a]")),
    htmltools::tags$template(v_slot("footer", scope = "{ row }")),
    htmltools::tags$input(v_directive(
      "focus",
      arg = "x",
      modifiers = "lazy",
      value = "on"
    )),
    el$space(size = v_bind("size")),
    el$input(v_model("text", modifiers = "trim")),
    el$dialog(title = v_model("t")),
    htmltools::tags$button(v_on(click = "n++", "keyup.enter" = "go()"), "+"),
    htmltools::tags$div(v_bind("attrs"))
  )))
  for (bit in c(
    '<li v-for="item in items" :key="item.id">',
    '<p v-if="ok">yes</p>',
    '<p v-else-if="maybe">',
    '<p v-else>no</p>',
    'v-show="seen" v-once v-html="raw"',
    'v-text="msg" v-pre v-memo="[a]"',
    '<template v-slot:footer="{ row }">',
    'v-focus:x.lazy="on"',
    '<el-space :size="size">',
    '<el-input v-model.trim="text">',
    '<el-dialog v-model:title="t">',
    '@click="n++" @keyup.enter="go()"',
    '<div v-bind="attrs">'
  )) {
    expect_match(html, bit, fixed = TRUE)
  }
  # what is not a directive is left as it is
  html <- render_vue_html(.vue_directives(htmltools::tags$p(
    `v-if` = "ok",
    class = "c",
    "x"
  )))
  expect_equal(html, '<p v-if="ok" class="c">x</p>')
})

test_that("a template's directives reach vue_app(), vue_component() and slots", {
  html <- render_vue_html(vue_app(
    "d1",
    htmltools::tags$p(v_if("ok"), "{{ n }}"),
    data = list(ok = TRUE, n = 1)
  ))
  expect_match(html, 'v-if="ok"', fixed = TRUE)
  comp <- vue_component(htmltools::tags$li(
    v_for("x in xs", key = "x"),
    "{{ x }}"
  ))
  expect_match(comp$template, 'v-for="x in xs" :key="x"', fixed = TRUE)
  html <- render_vue_html(el_tooltip(
    "tip",
    el$button(v_on(click = "n++"), "Hover"),
    content = "Help"
  ))
  expect_match(html, "@click", fixed = TRUE)
})

test_that("a directive outside a template, or a module's names inside one, says so", {
  expect_error(
    render_vue_html(htmltools::tags$div(v_if("ok"))),
    "belongs in a Vue template"
  )
  expect_error(
    vue_app(
      "d2",
      htmltools::tags$p(title = v_bind("$vueStore.ui.t", ns = shiny::NS("m"))),
      data = list()
    ),
    "`ns` is for a component's argument"
  )
  expect_error(
    vue_app("d3", htmltools::tags$p(v_on("n++")), data = list()),
    "give v_on\\(\\) its event"
  )
  expect_error(
    v_on(click = "x", ns = shiny::NS("m")),
    "`ns` is for a statement"
  )
  expect_error(v_directive("bad name"), "names, as Vue writes them")
  expect_output(print(v_for("x in xs", key = "x")), 'v-for="x in xs" :key="x"')
})

test_that("vtags are Vue's built-in components", {
  expect_setequal(
    names(vtags),
    c(
      "transition",
      "transition_group",
      "keep_alive",
      "teleport",
      "suspense",
      "component",
      "slot",
      "router_view",
      "router_link"
    )
  )
  expect_equal(
    render_vue_html(.vue_directives(vtags$keep_alive(vtags$component(
      is = v_bind("view")
    )))),
    '<keep-alive>\n  <component :is="view"></component>\n</keep-alive>'
  )
})

test_that("a slot's template() takes directives", {
  html <- as.character(template(
    scope = "{ data }",
    htmltools::tags$button(v_on(click = "go(data.id)"), "Go")
  ))
  expect_match(html, '<button @click="go(data.id)">Go</button>', fixed = TRUE)
})

test_that("a host's template is scoped as its module's and the articles' ids", {
  s <- function(...) spec_of(vue_app("c", htmltools::tags$span(), ...))[[1]]
  expect_null(s()$scope)
  expect_equal(s(ns = shiny::NS("m"))$scope, list(inputs = "m-", store = "m-"))
  expect_equal(s(ns = "m")$scope, list(inputs = "m-", store = "m-"))
  expect_error(s(ns = 1), "NS\\(\\) function or its id")
  withr::local_options(shiny.vue.id_prefix = "ex-")
  expect_equal(s()$scope, list(inputs = "ex-"))
  expect_equal(s(ns = "m")$scope, list(inputs = "ex-m-", store = "m-"))
})

test_that("a handler is told from a statement as Vue's compiler does", {
  handler <- c(
    "save",
    "$vueStore.cart.add",
    "a . b",
    "$find('x').open",
    "obj['k'].m",
    "(a, b) => a + b",
    "async (a) => 1",
    "x => x",
    "function (a) { }"
  )
  statement <- c("foo()", "n++", "a = 1", "save; other", "a b")
  for (x in handler) {
    expect_true(.vue_is_handler(x), info = x)
  }
  for (x in statement) {
    expect_false(.vue_is_handler(x), info = x)
  }
  on <- .vue_on_bindings(
    "t",
    list(node_click = "(data, node) => last = node.level", click = "n++")
  )
  expect_equal(
    on$attrs[["@node-click"]],
    "(...a) => ((data, node) => last = node.level)(...a)"
  )
  expect_equal(on$attrs[["@click"]], "(...a) => { const $event = a[0]; n++; }")
})

test_that("a data argument takes an R value converted, or a v_bind() as it is", {
  spec <- function(x) spec_of(x)[[1]]
  b <- v_bind("$vueStore.s.opts")
  # R's terms, converted
  expect_equal(
    spec(el_mention("m", options = c("a", "b")))$options$data$options,
    list(list(value = "a", label = "a"), list(value = "b", label = "b"))
  )
  # Element's, followed in the browser, marked as records for the check
  for (x in list(
    el_mention("m", options = b),
    el_select_v2("s2", options = b),
    el_autocomplete("ac", suggestions = b)
  )) {
    s <- spec(x)
    f <- names(s$bound)
    expect_length(f, 1)
    expect_equal(s$bound[[f]]$expr, "$vueStore.s.opts")
    expect_equal(s$bound[[f]]$shape, "records")
  }
  for (x in list(
    el_select("s", choices = b),
    el_radio_group("r", choices = b),
    el_checkbox_group("c", choices = b)
  )) {
    expect_equal(spec(x)$bound$options$expr, "$vueStore.s.opts")
  }
  expect_null(spec(el_select("s", choices = b))$options$data$groups)
  expect_equal(
    spec(el_segmented("sg", options = b))$bound$options$expr,
    "$vueStore.s.opts"
  )
  expect_null(spec(el_segmented("sg", options = b))$bound$options$shape)
  expect_equal(
    spec(el_pagination(
      "p",
      total = 100,
      page_sizes = v_bind("[10, 50]")
    ))$bound$pageSizes$expr,
    "[10, 50]"
  )
  expect_equal(
    spec(el_timeline("t", items = v_bind("$vueStore.s.log")))$bound$items$expr,
    "$vueStore.s.log"
  )
  # read, never set
  expect_error(
    el_mention("m", options = v_model("$vueStore.s.opts")),
    "'options' is read by the component"
  )
})

test_that("a config provider's locale follows a v_bind() of a locale object", {
  p <- el_config_provider(
    id = "cp",
    locale = v_bind(
      "$vueStore.s.zh ? ElementPlusLocaleZhCn : ElementPlusLocaleEn"
    ),
    el_button("b", "x")
  )
  # the files of the locales it names, as a bundler follows imports
  deps <- vapply(htmltools::findDependencies(p), function(d) d$name, "")
  expect_true(all(
    c("element-plus-locale-zh-cn", "element-plus-locale-en") %in% deps
  ))
  expect_match(
    paste(as.character(p), collapse = ""),
    "ElementPlusLocaleZhCn",
    fixed = TRUE
  )
  expect_error(
    el_config_provider(id = "cp", locale = v_model("$vueStore.s.l")),
    "never set by it"
  )
})

test_that("v_bind() takes one Vue expression, a string, and says what else to write", {
  expr <- function(x) unclass(v_bind(x))[1]
  # as written between :prop="..."'s quotes
  expect_equal(expr("large"), "large")
  expect_equal(expr("'large'"), "'large'")
  expect_equal(expr("1"), "1")
  expect_equal(expr(JS("() => 1")), "() => 1")
  expect_equal(expr(jsonlite::toJSON("a", auto_unbox = TRUE)), "\"a\"")
  # anything else: an error naming the way
  expect_error(v_bind(), "needs an expression")
  for (x in list(
    1,
    TRUE,
    c(1, 2),
    list("a", "b"),
    data.frame(x = 1),
    factor("a")
  )) {
    expect_error(v_bind(x), "A constant needs no binding")
  }
  expect_error(v_bind(c("a", "b")), "A constant needs no binding")
  expect_error(v_bind(NULL), "do not give it")
  expect_error(v_bind(NA), "do not give it")
  expect_error(v_bind(NA_character_), "do not give it")
  expect_error(v_bind(I("large")), "`I\\(\\)` has no meaning")
  expect_error(v_bind(""), "An empty one is none")
})

test_that("what a container's update_*() can set, its argument can bind", {
  # the containers: every argument their update sets follows a v_bind()
  # too, as ?v_bind says -- one list, checked here
  make <- list(
    dialog = function(...) el_dialog("x", ...),
    drawer = function(...) el_drawer("x", ...),
    tabs = function(...) el_tabs("x", tabs = list(el_tab_pane("A", "a")), ...)
  )
  # Element's editable is closable and addable together; value is
  # selected's other name
  stands_for <- list(editable = c("closable", "addable"), value = "selected")
  for (comp in names(make)) {
    args <- setdiff(
      names(formals(get(paste0("update_el_", comp)))),
      c("session", "id")
    )
    for (a in args) {
      given <- stats::setNames(list(v_bind("$vueStore.s.f")), a)
      html <- paste(as.character(do.call(make[[comp]], given)), collapse = "")
      fields <- if (comp == "tabs" && a %in% names(stands_for)) {
        stands_for[[a]]
      } else {
        a
      }
      for (field in vapply(fields, .vue_camel, "")) {
        # in the markup's bindings, or -- a Vue component's -- its spec's
        expect_true(
          grepl(
            sprintf("&quot;%s&quot;:{&quot;expr&quot;", field),
            html,
            fixed = TRUE
          ) ||
            grepl(sprintf('"%s":{"expr"', field), html, fixed = TRUE),
          info = sprintf("el_%s(%s = v_bind())", comp, a)
        )
      }
    }
  }
})
