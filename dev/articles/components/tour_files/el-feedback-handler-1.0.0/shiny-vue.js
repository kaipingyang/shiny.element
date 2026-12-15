// Vue components as Shiny inputs. Nothing here knows any component library:
// this is the layer a component library builds on.
//
// A component is rendered as
//
//   <div id="<id>" data-shiny-vue style="display: contents">
//     <script type="text/x-template" data-shiny-vue-template> markup </script>
//     <script type="application/json" data-shiny-vue-options> options </script>
//   </div>
//
// The host carries the input id, so it *is* the component as far as the rest
// of Shiny is concerned: shinyjs::hide("id") hides it, removeUI("#id")
// removes it, a test driver finds it.
//
// The template is a script, so the browser never parses it as HTML: nothing
// shows before Vue compiles it, and camelCase attribute names
// (:pickerOptions) reach Vue as written -- an HTML parser lowercases them.
// Vue compiles it off the page and the result goes into the host, which is
// never itself replaced.
//
// The host is a Shiny input binding, as reactR binds React components: Shiny
// asks it for its value, subscribes to its changes, and unbinds it when it
// leaves the page.
(function() {
  'use strict';
  if (typeof Vue === 'undefined') return;

  var sv = window.shinyVue = window.shinyVue || {};
  var HOST = '[data-shiny-vue]';

  // ── values that can cross the wire ──────────────────────────────────────

  function serialisable(x) {
    if (x === undefined) return false;
    if (x === null) return true;
    if (typeof Node !== 'undefined' && x instanceof Node) return false;
    if (typeof Event !== 'undefined' && x instanceof Event) return false;
    if (typeof x === 'function') return false;
    if (x._isVue || x.$options || x.$ || x.__v_skip) return false;
    return true;
  }

  // Component libraries hand whole instances and tree nodes to their events;
  // a tree node points at its parent and children, so the walk is bounded.
  var MAX_DEPTH = 6;
  function plain(x, depth, seen) {
    depth = depth || 0;
    seen = seen || [];
    if (x === null || typeof x !== 'object') return x;
    if (depth >= MAX_DEPTH || seen.indexOf(x) !== -1) return undefined;
    if (x._isVue || x.$el || x.$options || x.$ || x.__v_skip) return undefined;
    seen = seen.concat([x]);
    if (Array.isArray(x)) return x.map(function(v) { return plain(v, depth + 1, seen); });
    var out = {};
    Object.keys(x).forEach(function(k) {
      if (k.charAt(0) === '$' || k.charAt(0) === '_') return;
      var v = x[k];
      if (typeof v === 'function') return;
      if (typeof Node !== 'undefined' && v instanceof Node) return;
      var p = (v !== null && typeof v === 'object') ? plain(v, depth + 1, seen) : v;
      if (p !== undefined) out[k] = p;
    });
    return out;
  }
  // A component's value as an input reports it. JSON has no undefined --
  // JSON.stringify leaves nothing for it -- so an input set to undefined
  // was never sent and kept its old value on the server -- a select that
  // the component library clears to undefined. It goes as null, NULL in R,
  // as an empty selection does.
  function reported(x) {
    var p = plain(x);
    return p === undefined ? null : p;
  }
  sv.plain = plain;
  sv.serialisable = serialisable;

  // A component event as input$<id>_<event>. Several arguments go as an
  // object, never an array: Shiny unlists an unnamed list into one flat
  // vector, types and all. What cannot travel -- undefined, an element, an
  // event, a function, a component -- is left out; null is a value and keeps
  // its place, but nulls at the end are dropped ($emit('pick', row, null) is
  // the row), unless null is all there is.
  //
  // `wait` (ms) is for an event that fires on every frame -- a scroll, a
  // drag: it goes at once, then at most once per `wait`, and the last one
  // always goes, so the server hears where the scroll or the drag ended.
  var throttled = {};
  // A key pressed is worth sending: which one, and the modifiers held. Other
  // DOM events carry nothing a server can use, and are dropped.
  function keyOf(x) {
    if (typeof KeyboardEvent === 'undefined' || !(x instanceof KeyboardEvent)) return x;
    return { key: x.key, code: x.code, ctrl: x.ctrlKey, shift: x.shiftKey, alt: x.altKey, meta: x.metaKey };
  }

  sv.emit = function(id, event, args, wait) {
    if (typeof Shiny === 'undefined' || !Shiny.setInputValue) return;
    var usable = Array.prototype.slice.call(args || []).map(keyOf).filter(serialisable)
      .map(function(a) { return a === null ? null : plain(a); })
      .filter(function(a) { return a !== undefined; });
    while (usable.length > 1 && usable[usable.length - 1] === null) usable.pop();
    var value;
    if (usable.length === 0) value = true;
    else if (usable.length === 1) value = usable[0];
    else {
      value = {};
      usable.forEach(function(u, i) { value['arg' + (i + 1)] = u; });
    }
    var input = event ? id + '_' + event : id;
    var send = function(v) { Shiny.setInputValue(input, v, { priority: 'event' }); };
    if (!wait) return send(value);
    var t = throttled[input] || (throttled[input] = { last: 0, timer: null, value: null });
    var now = Date.now();
    t.value = value;
    if (t.timer) return;
    if (now - t.last >= wait) { t.last = now; send(value); return; }
    t.timer = setTimeout(function() {
      t.timer = null;
      t.last = Date.now();
      send(t.value);
    }, wait - (now - t.last));
  };

  // ── mounting ────────────────────────────────────────────────────────────

  // A child registered as todo_item -- R's way of writing a name -- is
  // <todo_item> in a template as written, and <todo-item>, Vue's way, too.
  function aliasComponents(opts) {
    var comps = opts && opts.components;
    if (!comps || typeof comps !== 'object') return;
    Object.keys(comps).forEach(function(k) {
      aliasComponents(comps[k]);
      var kebab = k.replace(/_/g, '-');
      if (kebab !== k && !(kebab in comps)) comps[kebab] = comps[k];
    });
  }

  // Functions travel as source, listed by path in `evals`, as htmlwidgets
  // sends them: "options.methods.handleChange".
  function revive(obj, paths) {
    (paths || []).forEach(function(path) {
      // a dot inside a name arrives escaped, "a\\.b"
      var parts = path.split(/(?<!\\)\./).map(function(p) { return p.replace(/\\\./g, '.'); });
      var o = obj;
      for (var i = 0; i < parts.length - 1; i++) {
        if (o == null) return;
        o = o[parts[i]];
      }
      var key = parts[parts.length - 1];
      if (o && typeof o[key] === 'string') o[key] = eval('(' + o[key] + ')');
    });
  }
  // ── the page's router (vue_router()) ────────────────────────────────────
  //
  // One vue-router for the page, on the root app (rootUse()). Any
  // path is a route -- one catch-all record that renders nothing -- for
  // what the page shows is the server's, from input$<id>: the route's full
  // path, reported on load and after every navigation that succeeds. It is
  // started on the root, so it runs with no component on the page.
  sv.router = null;
  // the router as a binding reads it: reactive, so a v_bind() of $route
  // made before the router follows it once it comes
  var routerSeen = null;
  function routerRef() {
    if (!routerSeen) routerSeen = Vue.shallowRef(null);
    return routerSeen;
  }
  var USES_ROUTER = /\$route\b|\$router\b|router-link|router-view|RouterLink|RouterView/;
  // Whether a component -- or one it registers -- reads the router: the
  // template it compiles, the templates of its children.
  function usesRouter(options) {
    if (!options) return false;
    if (typeof options.template === 'string' && USES_ROUTER.test(options.template)) return true;
    var kids = options.components || {};
    for (var k in kids) if (usesRouter(kids[k])) return true;
    return false;
  }
  sv.routerId = null;
  sv.createRouter = function(config) {
    if (sv.router) {
      warn('vue_router("' + config.id + '"): the page has a router already, "' + sv.routerId + '"');
      return sv.router;
    }
    if (!window.VueRouter) { warn('vue_router(): VueRouter is not on the page'); return null; }
    revive(config, config.evals);
    var history = config.history === 'memory' ?
      VueRouter.createMemoryHistory() : VueRouter.createWebHashHistory();
    // the routes given, each a component a <router-view> renders; then any
    // other path, rendering nothing
    var nothing = { render: function() { return null; } };
    var routes = (config.routes || []).map(function(r) {
      aliasComponents(r.component);
      return { path: r.path, component: r.component };
    });
    routes.push({ path: '/:pathMatch(.*)*', component: nothing });
    var router = VueRouter.createRouter({ history: history, routes: routes });
    // before Shiny is connected -- the first navigation, as the page loads
    // -- the latest route waits for it
    var latest = null, waiting = false;
    var connected = function() {
      return window.Shiny && Shiny.setInputValue && Shiny.shinyapp &&
        Shiny.shinyapp.isConnected && Shiny.shinyapp.isConnected();
    };
    var params = function(route) {
      return Object.keys(route.params).length && !route.params.pathMatch ? plain(route.params) : null;
    };
    var send = function(route) {
      Shiny.setInputValue(config.id + '_params', params(route));
      Shiny.setInputValue(config.id, route.fullPath);
    };
    var report = function(route) {
      latest = route;
      if (connected()) { send(route); return; }
      if (waiting || !window.jQuery) return;
      waiting = true;
      jQuery(document).one('shiny:connected', function() {
        waiting = false;
        if (latest !== null) send(latest);
      });
    };
    // A guard: the browser's own (as vue-router's beforeEach), or the
    // server's -- each navigation asks input$<id>_guard and waits for
    // vue_answer(): true goes, false stays, a path goes there; no answer
    // in time goes
    if (typeof config.guard === 'function') {
      router.beforeEach(config.guard);
    } else if (config.guard === 'server') {
      router.beforeEach(function(to, from) {
        return sv.ask(config.id + '_guard', {
          to: to.fullPath,
          from: from.fullPath,
          params: params(to)
        }).then(function(answer) {
          if (answer === false) return false;
          if (typeof answer === 'string') return answer;
          return true;
        }, function() { return false; });
      });
    }
    // a refused navigation runs afterEach too, with its failure
    router.afterEach(function(to, from, failure) { if (!failure) report(to); });
    sv.router = router;
    sv.routerId = config.id;
    routerRef().value = router;
    // A component mounted before the router cannot be given it: Vue installs
    // a plugin at mount, not after. Said for the components that use the
    // router -- in their template, or in one of their children's -- and not
    // for the others, which lose nothing; a v_bind() reads $route through
    // the bridge, whenever it is there.
    var blind = [];
    Array.prototype.forEach.call(document.querySelectorAll('[data-shiny-vue]'), function(h) {
      if (h._shinyVue && h._shinyVueRoutes) {
        blind.push(h.getAttribute('data-shiny-vue-id') || h.id);
      }
    });
    if (blind.length) {
      warn('vue_router("' + config.id + '"): mounted before it, ' + blind.join(', ') +
        ' will not see $route: give the router to the page before ' +
        (blind.length === 1 ? 'that component' : 'those components') +
        ', and before any component library that uses the router');
    }
    var start = function() {
      rootUse(router);
      // a bookmark's route, when the URL brings none of its own
      var hash = window.location.hash;
      if (config.initial && (config.history === 'memory' || !hash || hash === '#' || hash === '#/')) {
        router.replace(config.initial);
      }
    };
    if (!window.Vue) return router;
    // asking the server needs it: the first navigation waits for Shiny
    if (config.guard === 'server' && window.Shiny && Shiny.shinyapp && !connected() && window.jQuery) {
      jQuery(document).one('shiny:connected', start);
    } else {
      start();
    }
    return router;
  };


  // ── optional props ──────────────────────────────────────────────────────
  //
  // A prop the component library defaults when it is not given. Vue applies
  // a prop's default for undefined only, and JSON has no undefined: unset in
  // R (NULL, or NA in an update) arrives as null, and for the fields a
  // component lists as optional (spec.optional, {group: {prop: field}}) it
  // is made undefined here -- before revive(), so that JS("null"), revived
  // after, stays a deliberate null. A template binds a group with
  // v-bind="$optional('group')", which gives the props whose field is not
  // undefined. An entry may be {field, wrap}: the value goes through
  // sv.optionalWraps[wrap], which a component library registers, called
  // on the component (`this`).
  sv.optionalWraps = sv.optionalWraps || {};
  function optionalEntry(e) { return typeof e === 'string' ? { field: e } : e; }
  function optionalFields(optional) {
    var out = {};
    Object.keys(optional || {}).forEach(function(g) {
      Object.keys(optional[g]).forEach(function(p) { out[optionalEntry(optional[g][p]).field] = true; });
    });
    return out;
  }
  // null -> undefined for the optional ones among `data`'s keys
  function unsetOptional(fields, data) {
    if (!data) return;
    Object.keys(data).forEach(function(k) {
      if (fields[k] && data[k] === null) data[k] = undefined;
    });
  }
  function optionalOf(vm) { return optionalFields(vm && vm.$options && vm.$options.shinyVueOptional); }
  function optionalProps(group) {
    var map = (this.$options.shinyVueOptional || {})[group], out = {};
    if (!map) { warn('$optional: no group "' + group + '"'); return out; }
    for (var prop in map) {
      var e = optionalEntry(map[prop]), v = this[e.field];
      if (v === undefined) continue;
      if (e.wrap) {
        var wrap = sv.optionalWraps[e.wrap];
        if (typeof wrap !== 'function') { warn('$optional: no wrap "' + e.wrap + '"'); continue; }
        v = wrap.call(this, v);
      }
      out[prop] = v;
    }
    return out;
  }


  // Stores: state shared by components. Each component is an app of its
  // own, so Vue's provide/inject cannot reach across them; a store is what
  // Vue recommends instead, Pinia's -- reached in any template as
  // $vueStore.<id>, its getters and actions with it. A store is itself a host
  // (vue_store()) exposing the store, so the bridge treats it as any
  // component: its model is input$<id>, update_vue() sets its state,
  // call_vue() runs its actions, a bookmark restores it.
  var storeRegistry = null, storeHosts = {};
  sv.stores = function() {
    if (!storeRegistry) storeRegistry = Vue.reactive({});
    return storeRegistry;
  };
  // One Pinia for the page; a store defined from a vue_store()'s spec
  var pinia = null;
  function piniaOf() {
    if (!pinia && window.Pinia) pinia = Pinia.createPinia();
    return pinia;
  }
  function defineStore(id, state, def) {
    if (!window.Pinia) { warn('vue_store("' + id + '"): Pinia is not on the page'); return null; }
    var p = piniaOf();
    // a store drawn again starts from its new state, not the old one's
    if (p.state.value[id]) delete p.state.value[id];
    var useStore = Pinia.defineStore(id, typeof def.setup === 'function' ? def.setup : {
      state: function() { return state; },
      getters: def.getters || {},
      actions: def.actions || {}
    });
    var store = useStore(p);
    sv.stores()[id] = store;
    // a store that comes late is watched for by the bindings that waited; what
    // was said about it missing earlier no longer holds
    (waitingFor[id] || []).forEach(function(k) { failed[k] = false; });
    delete waitingFor[id];
    return store;
  }
  // What a store's host exposes: its state and getters as refs, its actions
  function storeFields(store) {
    var out = {}, refs = Pinia.storeToRefs(store);
    Object.keys(refs).forEach(function(k) { out[k] = refs[k]; });
    Object.keys(store).forEach(function(k) {
      if (typeof store[k] === 'function' && k.charAt(0) !== '$' && k.charAt(0) !== '_') out[k] = store[k];
    });
    return out;
  }
  // A store in a component's setup(): the Pinia store vue_store() made
  sv.useStore = function(id) {
    var st = sv.stores()[id];
    if (!st) warn('useStore(): no store "' + id + '" on the page');
    return st || null;
  };

  // Vue's ref(), reactive() and computed() for the page (vue_ref(),
  // vue_reactive(), vue_computed()): each kept by its id in a registry every
  // app reads as $vueRef, $vueReactive, $vueComputed -- the name follows
  // the R function -- where a reactive registry unwraps the refs, so
  // $vueRef.count reads and sets the value. `raw` keeps the refs themselves
  // for setup()'s shinyVue.useRef().
  var states = {}, rawStates = {}, stateHosts = {};
  function stateRegistry(kind) {
    if (!states[kind]) { states[kind] = Vue.reactive({}); rawStates[kind] = {}; }
    return states[kind];
  }
  sv.vueRefs = function() { return stateRegistry('ref'); };
  sv.vueReactives = function() { return stateRegistry('reactive'); };
  sv.vueComputeds = function() { return stateRegistry('computed'); };
  function useState(kind, fn) {
    return function(id) {
      stateRegistry(kind);
      var v = rawStates[kind][id];
      if (!v) warn(fn + '(): no ' + kind + ' "' + id + '" on the page');
      return v || null;
    };
  }
  sv.useRef = useState('ref', 'useRef');
  sv.useReactive = useState('reactive', 'useReactive');
  sv.useComputed = useState('computed', 'useComputed');

  // The component behind an id, in the browser, as call_el() reaches it
  // from the server: $find('tree').filter(q). Vue's $refs finds a child in
  // one tree; each component here is rendered as a tree of its own.
  sv.findComponent = function(id) {
    var host = byId(String(id));
    if (host && !host.hasAttribute('data-shiny-vue') && host._svMethods) return host._svMethods;
    var vm = host && host.hasAttribute('data-shiny-vue') ? mount(host) : null;
    if (!vm) { warn('$find: no component "' + id + '" on the page'); return null; }
    return componentOf(vm) || vm;
  };
  // ── the page's state in the browser: v_bind(), v_model(), v_on() ────────
  //
  // Each component is rendered as a tree of its own, and a template compiled
  // in the browser cannot import: the state components share is what every
  // host sees -- $vueStore.<id> (vue_store()), $inputs.<id> (the values the
  // page's components report), $route. An argument given v_bind("<expr>")
  // in R follows an expression over them; v_model("<path>") follows a
  // store's field and sets it when the component changes. In a module
  // (`ns =`) the expression is left as written and the names are scoped --
  // $inputs.size is the module's input, $vueStore.ui its store -- as
  // input$size is inside moduleServer(). A bound field stays in the
  // component's data -- its template, $optional, updates and its input as
  // they were -- kept in step by two watchers (bindFields).
  //
  // $store was $vueStore's name until 0.3.1: kept a version, said once.
  var storeRenamed = false;
  function oldStore() {
    if (!storeRenamed) {
      storeRenamed = true;
      warn('$store is $vueStore now; $store goes in 0.5.0');
    }
    return sv.stores();
  }
  // a registry seen under a prefix: a module's inputs and stores
  function prefixed(target, prefix) {
    if (!prefix) return target;
    return new Proxy(target, {
      get: function(t, k) { return typeof k === 'string' ? t[prefix + k] : t[k]; },
      has: function(t, k) { return typeof k === 'string' ? (prefix + k) in t : k in t; }
    });
  }
  // The names an expression is evaluated with, scoped as the binding says
  function pageScope(scope) {
    scope = scope || {};
    var s = {
      $vueStore: prefixed(sv.stores(), scope.store),
      $vueRef: prefixed(sv.vueRefs(), scope.store),
      $vueReactive: prefixed(sv.vueReactives(), scope.store),
      $vueComputed: prefixed(sv.vueComputeds(), scope.store),
      $inputs: prefixed(sv.inputs(), scope.inputs),
      $find: function(id) { return sv.findComponent((scope.inputs || '') + id); }
    };
    // read each time, so a watcher follows the route
    Object.defineProperty(s, '$route', {
      get: function() { var r = routerRef().value; return r ? r.currentRoute.value : undefined; },
      enumerable: true
    });
    Object.defineProperty(s, '$store', {
      get: function() { return prefixed(oldStore(), scope.store); },
      enumerable: true
    });
    return s;
  }
  // An expression, a path assigned to, or a statement, as a function of
  // the names it is evaluated with. Function() makes a function that is not
  // strict, so `with` holds them: the code runs as written.
  var compiled = {};
  function compile(kind, code) {
    var key = kind + '\u0000' + code;
    if (!compiled.hasOwnProperty(key)) {
      var body = kind === 'read' ? 'with (__s) { return (' + code + '); }' :
                 kind === 'write' ? 'with (__s) { ' + code + ' = __v; }' :
                 'with (__s) { ' + code + '\n}';
      try { compiled[key] = new Function('__s', '__v', body); }
      catch (e) { warn('"' + code + '" is not JavaScript: ' + e.message); compiled[key] = null; }
    }
    return compiled[key];
  }
  // A binding's value: undefined while what it reads is not on the page yet
  // -- a store or a router drawn later, by renderUI() or a data output -- and
  // one line in the console when it still cannot be read once the page has
  // drawn what it starts with: a store the page does not have, a router it
  // does not have, a misspelt path. Said once per expression, naming what is
  // missing; the value stays unset either way.
  var failed = {};
  // The store a binding reads, by its full id: the module's prefix and the
  // name the expression starts with -- or null
  function storeOf(b) {
    var m = /^\s*\$vueStore(?:\.([A-Za-z_$][\w$]*)|\[\s*(['"])(.*?)\2\s*\])/.exec(b.expr);
    return m ? ((b.scope && b.scope.store) || '') + (m[1] || m[3]) : null;
  }
  // the bindings that failed for want of a store, by its id: what was said
  // about them no longer holds once it comes
  var waitingFor = {};
  function unreadable(b) {
    var id = storeOf(b);
    if (id !== null) {
      return id in sv.stores() ? null : 'no store "' + id + '" on the page (yet)';
    }
    if (!sv.router && /\$route\b/.test(b.expr)) {
      return 'the page has no vue_router()';
    }
    return null;
  }
  // The page has drawn what it starts with: loaded, and with Shiny, its
  // first round of outputs sent (the first shiny:idle)
  var settled = null, idleSeen = false;
  if (window.jQuery) jQuery(document).one('shiny:idle', function() { idleSeen = true; });
  function whenSettled(fn) {
    if (!settled) {
      settled = new Promise(function(resolve) {
        var loaded = function() {
          var shiny = window.Shiny && window.jQuery && Shiny.shinyapp;
          if (!shiny || idleSeen) { setTimeout(resolve, 0); return; }
          jQuery(document).one('shiny:idle', function() { setTimeout(resolve, 0); });
        };
        if (document.readyState === 'complete') loaded();
        else window.addEventListener('load', loaded);
      });
    }
    settled.then(fn);
  }
  // A quiet moment: the next shiny:idle, or a pause where the page does not
  // idle -- renderUI() draws a store or a router after one of these
  function nextQuiet() {
    return new Promise(function(resolve) {
      var done = false;
      var fire = function() { if (!done) { done = true; resolve(); } };
      if (window.jQuery) jQuery(document).one('shiny:idle', fire);
      setTimeout(fire, 800);
    });
  }
  // `check()` reads again: null once it can, else the error. A binding that
  // fails is read again at each quiet moment, a few times, before it is
  // reported: a store or a router drawn after the page settled -- by a
  // click, an observer, a second renderUI() -- is waited for too.
  // A bare name the page does not have is, as often as not, text meant as
  // text: v_bind("large") for "large". Said with the way to it -- the
  // expression is run as written all the same, as Vue runs :size="large"
  function textHint(b, e) {
    var name = /^\s*([A-Za-z_$][\w$]*)\s*$/.exec(b.expr);
    if (!name || !(e instanceof ReferenceError)) return '';
    return "; for the text itself, quote it, v_bind(\"'" + name[1] + "'\"), " +
      'or give it with no v_bind()';
  }
  function said(b, fn, check, hint) {
    var key = fn + '\u0000' + b.expr + '\u0000' + JSON.stringify(b.scope || {});
    if (failed[key]) return;
    failed[key] = true;
    var store = storeOf(b);
    if (store !== null) (waitingFor[store] = waitingFor[store] || []).push(key);
    whenSettled(function() {
      var tries = 0;
      var attempt = function() {
        var e = check();
        if (!e) { failed[key] = false; return; } // it arrived meanwhile
        if (++tries >= 3) {
          warn(fn + '("' + b.expr + '"): ' + (unreadable(b) || e.message) + (hint || '') + textHint(b, e));
          return;
        }
        nextQuiet().then(attempt);
      };
      attempt();
    });
  }
  // A binding's names, made once: the registries they read are the page's
  // own, live, so the same names serve every evaluation
  function scopeOf(b) {
    if (!b._names) {
      Object.defineProperty(b, '_names', { value: pageScope(b.scope), enumerable: false });
    }
    return b._names;
  }
  function reader(b) {
    var f = compile('read', b.expr);
    var check = function() {
      try { f(scopeOf(b)); return null; } catch (e) { return e; }
    };
    return function() {
      if (!f) return undefined;
      try { return f(scopeOf(b)); }
      catch (e) { said(b, 'v_bind', check); return undefined; }
    };
  }
  function writer(b) {
    var f = compile('write', b.expr);
    return function(v) {
      if (!f) return;
      try { f(scopeOf(b), v); }
      catch (e) {
        // a write is the user's doing, on a drawn page: said as it fails
        said(b, 'v_model', function() { return e; }, '; the change stays with the component');
      }
    };
  }
  // a copy, as Shiny is sent a value: what $inputs keeps of a component's
  // value. A binding's value is never copied -- it reaches the component as
  // it is, as upstream's :prop="value" (functions, Dates, components kept)
  function copied(v) { return v !== null && typeof v === 'object' ? plain(v) : v; }
  // A bound field the bridge itself is about to change in place -- a
  // server's .edit or .set -- is first made the component's own (a shallow
  // copy), so the change reaches this component and not the state it
  // follows; a v_model() then writes it back, as the user's change would
  function ownField(vm, name) {
    var bound = vm.$options && vm.$options.shinyVueBound;
    if (!bound || !bound[name]) return vm[name];
    var v = vm[name];
    if (Array.isArray(v)) vm[name] = v.slice();
    else if (v !== null && typeof v === 'object') vm[name] = Object.assign({}, v);
    return vm[name];
  }
  // the same, one level down: a container inside it made its own
  function ownChild(o, k) {
    var v = o[k];
    if (Array.isArray(v)) o[k] = v.slice();
    else if (v !== null && typeof v === 'object' && Object.getPrototypeOf(v) === Object.prototype) o[k] = Object.assign({}, v);
    return o[k];
  }
  function same(a, b) {
    if (a === b) return true;
    // a function (a render function, a validator) is itself: JSON makes
    // every function, and undefined, the same nothing
    if (typeof a === 'function' || typeof b === 'function') return false;
    return JSON.stringify(plain(a)) === JSON.stringify(plain(b));
  }
  // What Vue's compiler takes for a handler rather than a statement (its
  // isMemberExpression and fnExpRE, compiler-core): a method path, `save`
  // or `$vueStore.cart.add`, or a function expression, `(a, b) => ...` --
  // called with all the event's arguments
  var MEMBER_FIRST = /[A-Za-z_$\xA0-\uFFFF]/, MEMBER_REST = /[\.\?\w$\xA0-\uFFFF]/,
      MEMBER_WS = /\s+[.[]\s*|\s*[.[]\s+/g;
  var FN_EXP = /^\s*(?:async\s*)?(?:\([^)]*?\)|[\w$_]+)\s*(?::[^=]+)?=>|^\s*(?:async\s+)?function(?:\s+[\w$]+)?\s*\(/;
  function isMemberExpression(src) {
    var t = src.trim().replace(MEMBER_WS, function(m) { return m.trim(); });
    var state = 0, stack = [], brackets = 0, parens = 0, quote = null;
    for (var i = 0; i < t.length; i++) {
      var c = t.charAt(i);
      switch (state) {
        case 0:
          if (c === '[') { stack.push(state); state = 1; brackets++; }
          else if (c === '(') { stack.push(state); state = 2; parens++; }
          else if (!(i === 0 ? MEMBER_FIRST : MEMBER_REST).test(c)) return false;
          break;
        case 1:
          if (c === "'" || c === '"' || c === '`') { stack.push(state); state = 3; quote = c; }
          else if (c === '[') brackets++;
          else if (c === ']' && !--brackets) state = stack.pop();
          break;
        case 2:
          if (c === "'" || c === '"' || c === '`') { stack.push(state); state = 3; quote = c; }
          else if (c === '(') parens++;
          else if (c === ')') {
            if (i === t.length - 1) return false;
            if (!--parens) state = stack.pop();
          }
          break;
        case 3:
          if (c === quote) { state = stack.pop(); quote = null; }
      }
    }
    return !brackets && !parens;
  }
  // v_on(statement, ns =), run with the module's names and the component's
  // own, as a template's: a handler (above) is called with the event's
  // arguments; a statement runs with $event, the first
  sv.run = function(vm, statement, scope, args) {
    var handler = isMemberExpression(statement) || FN_EXP.test(statement);
    var f = compile(handler ? 'read' : 'run', statement);
    if (!f) return undefined;
    var page = pageScope(scope);
    var names = new Proxy({}, {
      has: function(t, k) {
        return k === '$event' || k in page || (typeof k === 'string' && k in vm);
      },
      get: function(t, k) {
        if (k === '$event') return args && args[0];
        if (k in page) return page[k];
        return vm[k];
      },
      set: function(t, k, v) { vm[k] = v; return true; }
    });
    if (!handler) return f(names);
    var fn = f(names);
    return typeof fn === 'function' ? fn.apply(null, args || []) : undefined;
  };
  // Run when an instance is created, before its first render: each bound
  // field takes its binding's value and follows it, and -- for v_model() --
  // writes the field back when it changes (the component's user, an update)
  // Vue's development build on the page (its `dev = TRUE`): where Vue
  // checks props, the bridge checks a bound value's form too
  var devBuild = null;
  function isDevBuild() {
    if (devBuild === null) devBuild = !!document.querySelector('script[src*="vue.global.js"]');
    return devBuild;
  }
  // A binding R marked as giving records -- a library's [{ value, label }] --
  // said once when it gives something else; the value is written all the
  // same, as Vue writes a prop it warns about
  var shapeSaid = {};
  function checkShape(b, field, v) {
    if (b.shape !== 'records' || !Array.isArray(v) || !isDevBuild()) return;
    var bad = v.filter(function(o) { return o === null || typeof o !== 'object'; })[0];
    if (bad === undefined || shapeSaid[b.expr]) return;
    shapeSaid[b.expr] = true;
    warn('v_bind("' + b.expr + '") gives ' + field + ' ' + JSON.stringify(bad) +
      ' among its items; the component takes records, [{ value, label }]');
  }
  var bindFields = {
    created: function() {
      var bound = this.$options.shinyVueBound, vm = this;
      if (!bound) return;
      // The value is the state's own object (passed as it is), so what
      // changes inside it the component sees by itself, as a prop given an
      // object does: the watchers follow what the expression reads and the
      // field being reassigned -- no deep traversal, no copies compared
      Object.keys(bound).forEach(function(field) {
        var b = bound[field], read = reader(b);
        vm.$watch(read, function(v) {
          checkShape(b, field, v);
          if (!Object.is(v, vm[field])) vm[field] = v;
        }, { immediate: true });
        if (b.model) {
          var write = writer(b);
          vm.$watch(field, function(v) {
            if (!Object.is(v, read())) write(v);
          });
        }
      });
    }
  };

  // Which data outputs Shiny is recalculating, by output id --
  // $recalculating.<id> in templates
  var recalculating = null;
  sv.recalculating = function() {
    if (!recalculating) recalculating = Vue.reactive({});
    return recalculating;
  };
  // A data output's error, by output id -- $errors.<id>: {message, type},
  // gone once it renders again -- as Shiny draws an output's error
  var errors = null;
  sv.errors = function() {
    if (!errors) errors = Vue.reactive({});
    return errors;
  };
  // The page's input values, by id without a :type -- $inputs.<id>: what a
  // template can read of the page's other inputs. Each component puts its
  // value here as it changes (feedInputs()), with or without Shiny on the
  // page; Shiny's own inputs come from shiny:inputchanged. Read-only: an
  // input is set through its own component, or $setInput.
  var inputs = null;
  sv.inputs = function() {
    if (!inputs) {
      inputs = Vue.reactive({});
      var put = function(name, value) { inputs[String(name).replace(/:.*$/, '')] = value; };
      if (window.Shiny && Shiny.shinyapp && Shiny.shinyapp.$inputValues) {
        Object.keys(Shiny.shinyapp.$inputValues).forEach(function(k) {
          if (k.charAt(0) !== '.') put(k, Shiny.shinyapp.$inputValues[k]);
        });
      }
      if (window.jQuery) {
        jQuery(document).on('shiny:inputchanged', function(e) {
          if (e.name && String(e.name).charAt(0) !== '.') put(e.name, plain(e.value));
        });
      }
    }
    return inputs;
  };
  // The values data outputs rendered, by output id: what useOutput() reads
  var outputValues = null;
  sv.outputValues = function() {
    if (!outputValues) outputValues = Vue.reactive({});
    return outputValues;
  };

  // Composables, for setup(): what templates read as $inputs, $busy,
  // $recalculating and $errors, and an input of one's own -- shinyreact's
  // hooks, the Vue way. Ids are the page's, a module's namespace included.
  //
  //   setup() {
  //     const pick = shinyVue.useInput('pick', 'a');   // a ref, input$pick
  //     const n = shinyVue.useInputValue('counter');    // another input
  //     const stats = shinyVue.useOutput('stats');      // {value, recalculating, error}
  //     const busy = shinyVue.useBusy();
  //     return { pick, n, stats, busy };
  //   }
  sv.useInput = function(name, initial, opts) {
    var inputs = sv.inputs();
    var value = Vue.ref(name in inputs ? inputs[name] : initial);
    var send = function(v) {
      if (window.Shiny && Shiny.setInputValue) Shiny.setInputValue(name, reported(v), opts || {});
    };
    // sent on load, as an input is, and on every change
    if (window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected && Shiny.shinyapp.isConnected()) send(value.value);
    else if (window.jQuery) jQuery(document).one('shiny:connected', function() { send(value.value); });
    Vue.watch(value, send, { deep: true });
    // and follows the input when something else sets it
    Vue.watch(function() { return inputs[name]; }, function(v) {
      if (JSON.stringify(v) !== JSON.stringify(plain(value.value))) value.value = v;
    });
    return value;
  };
  sv.useInputValue = function(name) {
    var inputs = sv.inputs();
    return Vue.computed(function() { return inputs[name]; });
  };
  sv.useOutput = function(id) {
    var values = sv.outputValues(), recalc = sv.recalculating(), errs = sv.errors();
    // an output of render_vue_data(): placed in the component, as `outputs`
    // places it, so Shiny holds it back while the component is hidden
    if (sv.mountingHost && !document.getElementById(id)) placeOutputs(sv.mountingHost, null, [id]);
    return Vue.reactive({
      value: Vue.computed(function() { return values[id]; }),
      recalculating: Vue.computed(function() { return !!recalc[id]; }),
      error: Vue.computed(function() { return errs[id] || null; })
    });
  };
  sv.useBusy = function() {
    var state = sv.state();
    return Vue.computed(function() { return state.busy; });
  };

  // Whether the server is working -- $busy, as Shiny's shiny:busy and
  // shiny:idle tell it
  var shinyState = null;
  sv.state = function() {
    if (!shinyState) {
      shinyState = Vue.reactive({ busy: false });
      if (window.jQuery) {
        jQuery(document).on('shiny:busy', function() { shinyState.busy = true; });
        jQuery(document).on('shiny:idle', function() { shinyState.busy = false; });
      }
      if (document.documentElement.classList.contains('shiny-busy')) shinyState.busy = true;
    }
    return shinyState;
  };

  function islandHolder(host) {
    return host.querySelector(':scope > [data-shiny-vue-islands]');
  }
  // the host whose template an instance was compiled from: the nearest one
  // its tree provides (a nested host's, then its context's)
  function ownerHost() {
    var own = Vue.inject(HOST_KEY, null);
    if (own) return own.host;
    var inst = Vue.getCurrentInstance();
    return (inst && inst.appContext.app._shinyVueHost) || null;
  }
  // the island of a name, in any of the host's holders -- the one it was
  // drawn with, or one the server inserted since (insertUI())
  function islandOf(host, name) {
    var esc = window.CSS && CSS.escape ? CSS.escape(String(name)) : String(name).replace(/"/g, '\\"');
    return host.querySelector(':scope > [data-shiny-vue-islands] > [data-shiny-island-of="' + esc + '"]');
  }
  sv.islandOf = islandOf;
  // drawn and bound the first time it is shown: what an island holds in
  // <template data-shiny-vue-lazy> (a lazy tab's content)
  function wake(node) {
    var tpl = node.querySelector(':scope > template[data-shiny-vue-lazy]');
    if (!tpl) return;
    node.appendChild(document.importNode(tpl.content, true));
    tpl.parentNode.removeChild(tpl);
    if (window.Shiny && Shiny.bindAll && Shiny.shinyapp) Shiny.bindAll(node);
    else mountAll(node);
  }
  var islandComponent = {
    props: ['name'],
    setup: function() { return { shinyVueOwner: ownerHost() }; },
    render: function() {
      return Vue.h('div', { class: 'shiny-island', style: 'display: contents' });
    },
    mounted: function() {
      var host = this.shinyVueOwner;
      var node = host && islandOf(host, this.name);
      if (!node) {
        warn('"' + (host && host.id) + '": Shiny UI number ' + this.name + ' is shown once only -- it is elsewhere already');
        return;
      }
      node._svHolder = node.parentNode;
      this.$el.appendChild(node);
      wake(node);
      // Shiny looks again at what is visible: an output held back while
      // hidden is drawn now
      if (window.jQuery) jQuery(node).trigger('shown');
    },
    beforeUnmount: function() {
      var node = this.$el.firstElementChild;
      var holder = node && (node._svHolder || islandHolder(this.shinyVueOwner));
      if (!holder || !node) return;
      holder.appendChild(node);
      if (window.jQuery) jQuery(node).trigger('hidden');
    }
  };

  function makeState(host, data, st, options) {
    var kind = st.kind, id = host.id;
    if (kind !== 'watch') {
      var key = kind + '\u0000' + id, owner = stateHosts[key];
      if (owner && owner !== host && document.contains(owner)) {
        warn('vue_' + kind + '("' + id + '") is on the page twice: the second replaces the first' +
             ' (in a module, name it ns("' + id + '"))');
      }
      stateHosts[key] = host;
    }
    host._shinyVueState = kind;
    options.setup = function() {
      if (kind === 'ref') {
        var r = Vue.ref(data.value === undefined ? null : data.value);
        stateRegistry('ref')[id] = r;
        rawStates.ref[id] = r;
        return { value: r };
      }
      if (kind === 'reactive') {
        var o = Vue.reactive(Object.assign({}, data));
        stateRegistry('reactive')[id] = o;
        rawStates.reactive[id] = o;
        return Object.assign({ shinyVueValue: o }, Vue.toRefs(o));
      }
      if (kind === 'computed') {
        var c = Vue.computed(reader(st.expr));
        stateRegistry('computed')[id] = c;
        rawStates.computed[id] = c;
        return { value: c };
      }
      // watch: a statement with $value and $oldValue, or a function of the
      // two; the statement also reaches what a template does ($message ...)
      var source = reader(st.source);
      var run = st.statement ? compile('run', st.handler) : null;
      var self = Vue.getCurrentInstance().proxy;
      Vue.watch(source, function(v, old) {
        try {
          if (run) {
            var page = pageScope(st.source.scope);
            run(new Proxy(page, {
              has: function(t, k) {
                return k === '$value' || k === '$oldValue' || k in t ||
                  (typeof k === 'string' && k in self);
              },
              get: function(t, k) {
                return k === '$value' ? v : k === '$oldValue' ? old : k in t ? t[k] : self[k];
              }
            }));
          } else if (typeof st.handler === 'function') {
            st.handler(v, old);
          }
        } catch (e) { warn('vue_watch(): ' + e.message); }
      }, { immediate: !!st.immediate, deep: !!st.deep });
      return {};
    };
    return {};
  }

  // ── the page's root app ─────────────────────────────────────────────────
  //
  // One Vue app for the page, made when the first host mounts and never
  // mounted itself: the page's Pinia and router are installed on it once,
  // and a component library's components, which every host registers
  // through its plugin, are kept in its registry once. Each host is
  // rendered into its own box with Vue.render() and a context of its own
  // derived from the root's -- as a component library mounts its message
  // boxes into a user's app (vnode.appContext) -- so mounting stays
  // synchronous, as
  // Shiny reads a host's value right after find(). What a host's app held
  // of its own before -- globalProperties scoped to a module, the island
  // component bound to it, its mixins and provides -- its context holds:
  // read through to the root's, written to its own.
  var root = null, rootPlugins = [];
  // what a host provides its tree: the host, and the page's names as its
  // scope sees them (hostGlobals())
  var HOST_KEY = typeof Symbol === 'function' ? Symbol('shinyVueHost') : 'shinyVueHost';
  function theRoot() {
    if (root) return root;
    root = Vue.createApp({ render: function() { return null; } });
    var gp = root.config.globalProperties;
    // A template cannot reach window.Shiny: Vue allows only a few globals in
    // its expressions. $setInput(name, value) is Shiny.setInputValue for
    // templates -- a checkbox in a table cell reporting the rows ticked.
    // An event's value by default, so the same value twice still counts.
    gp.$setInput = function(name, value, opts) {
      if (window.Shiny && Shiny.setInputValue) {
        Shiny.setInputValue(name, plain(value), opts || { priority: 'event' });
      }
    };
    gp.$recalculating = sv.recalculating();
    gp.$errors = sv.errors();
    // a getter, so a template reading $busy follows it
    Object.defineProperty(gp, '$busy', {
      get: function() { return sv.state().busy; }, enumerable: true, configurable: true
    });
    gp.$optional = optionalProps;
    // Shiny UI taken out of a template, and a component rendered inside
    // another: one each for the page, reading their host from the tree
    root.component('shiny-island', islandComponent);
    root.component('shiny-vue-host', nestedHost);
    // a component nested in another is rendered in that one's context: the
    // names its own scope gives the page's state are set on each instance
    // of its tree, over the context's
    root.mixin(scopeMixin);
    return root;
  }
  // The page's root app, for a plugin's page-wide part: a component
  // library's components, which every host would otherwise register again,
  // installed on the root once, where every host's context reads them
  sv.rootApp = function() { return theRoot(); };
  // a plugin of the page's (Pinia, the router), installed on the root once
  function rootUse(plugin) {
    if (rootPlugins.indexOf(plugin) >= 0) return;
    rootPlugins.push(plugin);
    theRoot().use(plugin);
  }
  // The app a host's code sees -- its plugins' install(app), its
  // component's appContext.app: the root's registries read through, its
  // own written. A component or directive goes to the root's registry
  // when the root has none of that name (a component library's, which
  // every host registers, are kept once), to the host's own when the
  // root's differs (shiny-island, bound to its host).
  function hostApp(host) {
    var rc = theRoot()._context;
    var own = function(o) { return Object.defineProperties({}, Object.getOwnPropertyDescriptors(o)); };
    // Vue reads a global property only as an own one (hasOwn), so the
    // root's are copied rather than inherited
    var config = own(rc.config);
    config.globalProperties = own(rc.config.globalProperties);
    var ctx = Object.assign({}, rc, {
      config: config,
      mixins: rc.mixins.slice(),
      components: Object.create(rc.components),
      directives: Object.create(rc.directives),
      provides: Object.create(rc.provides),
      // options are merged with the context's mixins, so cached per context
      optionsCache: new WeakMap(), propsCache: new WeakMap(), emitsCache: new WeakMap()
    });
    var installed = [], unmounts = [];
    var asset = function(kind) {
      return function(name, def) {
        if (def === undefined) return ctx[kind][name];
        var shared = rc[kind];
        if (!Object.prototype.hasOwnProperty.call(shared, name)) shared[name] = def;
        else if (shared[name] !== def) ctx[kind][name] = def;
        return app;
      };
    };
    // the fields of Vue's own app object, as libraries read them
    var app = {
      _uid: -1, _component: null, _props: null, _container: null, _instance: null,
      _context: ctx,
      _shinyVueHost: host,
      version: Vue.version,
      config: config,
      use: function(plugin) {
        if (installed.indexOf(plugin) >= 0) return app;
        installed.push(plugin);
        var args = [app].concat(Array.prototype.slice.call(arguments, 1));
        if (plugin && typeof plugin.install === 'function') plugin.install.apply(plugin, args);
        else if (typeof plugin === 'function') plugin.apply(null, args);
        return app;
      },
      component: asset('components'),
      directive: asset('directives'),
      mixin: function(m) { if (ctx.mixins.indexOf(m) < 0) ctx.mixins.push(m); return app; },
      provide: function(key, value) { ctx.provides[key] = value; return app; },
      runWithContext: function(fn) { return fn(); },
      onUnmount: function(fn) { unmounts.push(fn); },
      _shinyVueUnmount: function() {
        unmounts.splice(0).forEach(function(fn) {
          try { fn(); } catch (e) { warn('"' + host.id + '": ' + e.message); }
        });
      }
    };
    ctx.app = app;
    return app;
  }

  // The page's names as a host's template sees them: narrowed to a module's
  // when its component was given one (vue_app(ns =)), as Shiny's
  // conditionalPanel(ns =) narrows `input` -- and to the prefix an
  // article gives its examples' ids. Strictly: a name outside it is not
  // reached, as input.x outside a module's conditionalPanel is not.
  // Properties, to be set on a host's context, or on the instances of a
  // nested host's tree.
  function hostGlobals(spec) {
    var sc = spec.scope || {}, g = {};
    g.$vueStore = prefixed(sv.stores(), sc.store);
    g.$vueRef = prefixed(sv.vueRefs(), sc.store);
    g.$vueReactive = prefixed(sv.vueReactives(), sc.store);
    g.$vueComputed = prefixed(sv.vueComputeds(), sc.store);
    g.$find = sc.inputs ? function(id) { return sv.findComponent(sc.inputs + id); } : sv.findComponent;
    // $store, as 0.3.1 named it: said once; a plugin that sets its own
    // $store (Vuex) replaces it
    Object.defineProperty(g, '$store', {
      get: function() { return prefixed(oldStore(), sc.store); },
      set: function(v) {
        Object.defineProperty(this, '$store', { value: v, writable: true, configurable: true, enumerable: true });
      },
      enumerable: true, configurable: true
    });
    g.$inputs = prefixed(Vue.readonly(sv.inputs()), sc.inputs);
    return g;
  }
  // A nested host's names, on each instance of its tree: an instance's own
  // properties are read before its context's globalProperties
  var scopeMixin = {
    beforeCreate: function() {
      var own = Vue.inject(HOST_KEY, null), inst = this.$;
      if (!own || !own.nested || own.host === inst.appContext.app._shinyVueHost) return;
      var d = Object.getOwnPropertyDescriptors(own.globals);
      Object.keys(d).forEach(function(k) {
        d[k].configurable = true;
        d[k].enumerable = false;
        Object.defineProperty(inst.ctx, k, d[k]);
      });
    }
  };

  // The hosts a template renders as children of its own (<shiny-vue-host>):
  // kept in its holder, as .vue_islands() placed them
  function nestedHosts(host) {
    var holder = islandHolder(host);
    return holder ? Array.prototype.slice.call(holder.querySelectorAll(':scope > [data-shiny-vue-nested]')) : [];
  }
  // the host whose template renders a nested one: its holder's, as
  // .vue_islands() placed it
  function nestParent(host) {
    if (host._svNestParent) return host._svNestParent;
    var holder = host.parentElement;
    return holder && holder.hasAttribute('data-shiny-vue-islands') ? holder.parentElement : null;
  }

  // a copy of plain data -- objects and arrays copied, the rest (functions,
  // a store's refs) kept
  function fresh(x) {
    if (Array.isArray(x)) return x.map(fresh);
    if (x && typeof x === 'object' && Object.getPrototypeOf(x) === Object.prototype) {
      var o = {};
      Object.keys(x).forEach(function(k) { o[k] = fresh(x[k]); });
      return o;
    }
    return x;
  }

  // What a host's component is made of, read from its spec once: its
  // options, the listeners of its events, and the app it is rendered in --
  // its own, or the one of the host whose template renders it
  function prepare(host, parentApp) {
    if (host._svPrepared) return host._svPrepared;
    var tpl = host.querySelector(':scope > script[data-shiny-vue-template]');
    var opt = host.querySelector(':scope > script[data-shiny-vue-options]');
    if (!tpl || !opt) return null;
    var spec = JSON.parse(opt.textContent);
    if (spec.optional) unsetOptional(optionalFields(spec.optional), spec.options.data);
    revive(spec, spec.evals);
    var options = spec.options;
    if (spec.optional) options.shinyVueOptional = spec.optional;
    if (spec.bound) options.shinyVueBound = spec.bound;
    aliasComponents(options);
    options.template = tpl.textContent;
    // read when a router comes late: this component, or a child of its, uses
    // the router, so mounting without it costs it something
    host._shinyVueRoutes = usesRouter(options);
    // Vue 3: data is a function, and the lifecycle hooks have new names
    var data = options.data || {};
    // A store (vue_store()) is a Pinia store, defined here from its spec:
    // state, getters and actions, or a setup function. Its host's own
    // instance exposes the store's state and getters (refs) and actions, so
    // the bridge reaches it as any component -- the binding's value,
    // update_vue(), call_vue(), outputs.
    if (spec.store) {
      // one store per id: a second on the page replaces the first -- two
      // instances of a module that did not namespace it
      var owner = storeHosts[host.id];
      if (owner && owner !== host && document.contains(owner)) {
        warn('vue_store("' + host.id + '") is on the page twice: the second replaces the first' +
             ' (in a module, name it ns("' + host.id + '"))');
      }
      storeHosts[host.id] = host;
      var store = defineStore(host.id, data, spec.storeDef || {});
      if (store) {
        host._shinyVueStore = store;
        data = {};
        options.setup = function() { return storeFields(store); };
      }
    }
    // page state of Vue's kinds (vue_ref() and the rest): made in the host's
    // setup(), so it lives and goes with the host, and exposed by its id
    if (spec.state) {
      data = makeState(host, data, spec.state, options);
    }
    // A fresh copy for each mounting, as Vue's data() is, of the data as
    // the server last set it: a component its parent removes and draws
    // again (v-if, a dialog's destroy-on-close) starts from there, and one
    // not shown yet takes the server's updates there (sv.update())
    var served = fresh(data);
    options.data = function() { return fresh(served); };
    if (options.beforeDestroy) { options.beforeUnmount = options.beforeDestroy; delete options.beforeDestroy; }
    if (options.destroyed) { options.unmounted = options.destroyed; delete options.destroyed; }
    // emits: Vue's own way for a component to send something out. The root
    // component's listeners are props of its vnode; each declared event
    // becomes input$<id>_<event>.
    // Its arguments arrive as sv.emit() sends any event's: none is TRUE, one is
    // itself, several an object of arg1, arg2, ...
    var rootProps = {};
    (Array.isArray(options.emits) ? options.emits : []).forEach(function(ev) {
      var name = 'on' + ev.charAt(0).toUpperCase() + ev.slice(1).replace(/-(\w)/g, function(m, c) { return c.toUpperCase(); });
      var event = ev.replace(/-/g, '_');
      rootProps[name] = function() { sv.emit(host.getAttribute('data-shiny-vue-id') || host.id, event, arguments); };
    });
    // The page's Pinia, which vue_store()'s stores are made with, and its
    // router (vue_router()), on the root: every host reaches them from there
    // (shinyVue.useStore(), $router, $route, <router-link>)
    if (window.Pinia) rootUse(piniaOf());
    if (sv.router) rootUse(sv.router);
    var app = parentApp || hostApp(host);
    var globals = hostGlobals(spec);
    if (!parentApp) {
      Object.defineProperties(app.config.globalProperties, Object.getOwnPropertyDescriptors(globals));
      app.provide(HOST_KEY, { host: host, globals: globals, nested: false });
    }
    // fields given v_bind() or v_model(), kept in step with what they follow
    if (spec.bound) app.mixin(bindFields);
    // Vue plugins the component asks for (`use`), by their global names --
    // a component library, an i18n plugin: app.use() on each
    // -- a name, or {name, options} for a plugin that takes them
    // the host being mounted, for a plugin to read what is around it.
    // A nested component's go on the app it is rendered in: Vue installs a
    // plugin on an app, and the tree is that app's
    sv.mountingHost = host;
    // -- or a plugin written in R, revived here: {plugin}
    (spec.use || []).forEach(function(p) {
      if (p && typeof p === 'object' && p.plugin) { app.use(p.plugin); return; }
      var name = typeof p === 'string' ? p : p.name;
      var plugin = name.split('.').reduce(function(o, k) { return o && o[k]; }, window);
      if (plugin) app.use(plugin, typeof p === 'string' ? undefined : p.options);
      else if (window.console) console.warn('[shiny-vue] "' + host.id + '" asks for plugin ' + name + ', which is not on the page');
    });
    sv.mountingHost = null;
    // the user's plugin wins, as the user's code does; said, since the
    // component's own optional props then bind through it
    if (app.config.globalProperties.$optional !== optionalProps && spec.optional) {
      warn('"' + host.id + '": a plugin replaced $optional; its optional props bind through that one');
    }
    // what the binding reads, before the component mounts: a nested one is
    // bound as the page is, whether its parent shows it yet or not
    host._shinyVueSpec = { input: spec.input || null, type: spec.type || null,
                           rate: spec.rate || null, renamed: spec.renamed || null };
    // the template without its box-less root, for when it is nested
    var bare = host.querySelector(':scope > script[data-shiny-vue-bare]');
    var p = host._svPrepared = { spec: spec, options: options, rootProps: rootProps,
                                 app: app, globals: globals, data: served,
                                 bare: bare ? bare.textContent : null };
    // the components its template renders as children of its own
    nestedHosts(host).forEach(function(child) {
      child._svNestParent = host;
      prepare(child, app);
    });
    return p;
  }

  function mount(host) {
    if (host._shinyVue) return host._shinyVue;
    // A nested component is its parent's to render: mounted with it, when
    // the parent's template shows it
    if (host.hasAttribute('data-shiny-vue-nested')) {
      var parent = nestParent(host);
      if (parent) mount(parent);
      return host._shinyVue || null;
    }
    var p = prepare(host);
    if (!p) return null;
    var app = p.app;
    var box = boxOf(host);
    // One component that fails to compile or mount is reported, and the
    // rest of the page carries on
    var vm, vnode;
    try {
      // the host being mounted, for setup()'s composables (useOutput())
      sv.mountingHost = host;
      vnode = Vue.createVNode(p.options, p.rootProps);
      vnode.appContext = app._context;
      app._component = p.options;
      app._props = p.rootProps;
      app._container = box;
      Vue.render(vnode, box);
      vm = vnode.component.proxy;
      sv.mountingHost = null;
    } catch (e) {
      sv.mountingHost = null;
      if (window.console) console.error('[shiny-vue] "' + host.id + '" could not be mounted: ' + e.message);
      try { Vue.render(null, box); } catch (e2) {}
      app._shinyVueUnmount();
      host._svPrepared = null;
      if (box.parentNode) box.parentNode.removeChild(box);
      host._shinyVueBox = null;
      return null;
    }
    // as app.mount() marks its container: vue-router's <router-view> reads
    // _container, tools look for __vue_app__
    app._instance = vnode.component;
    box.__vue_app__ = app;
    host._shinyVueApp = app;
    afterMount(host, vm, p, function() { return box; });
    boxTrigger(host);
    return vm;
  }

  // The component is rendered into a box of its own in its host: Vue owns
  // its container
  function boxOf(host) {
    if (host._shinyVueBox) return host._shinyVueBox;
    var box = document.createElement('div');
    box.setAttribute('data-shiny-vue-root', '');
    box.style.display = 'contents';
    host.appendChild(box);
    host._shinyVueBox = box;
    return box;
  }

  // What follows a component's mounting, on the page or in its parent: the
  // host gets its instance, and what reads it -- shinyjs, the binding,
  // outputs, reset -- is put in place
  function afterMount(host, vm, p, root) {
    var spec = p.spec;
    vm._shinyVueHost = host;
    // a bookmarked value for an input field that setup() defines -- one in
    // data was restored on the server, into the data itself
    if (spec.restored !== undefined && spec.input && /^[A-Za-z_$][\w$]*$/.test(spec.input)) {
      vm[spec.input] = spec.restored;
    }
    host._shinyVue = vm;
    watchDisabled(host, vm);
    forwardClick(host, root);
    reportFromOutput(host, vm);
    applyPending(host);
    // outputs are bound where they are seen: in the host, or -- a nested
    // component, its host held back -- in the nearest host on the page
    var shown = host;
    while (shown.hasAttribute('data-shiny-vue-nested') && nestParent(shown)) shown = nestParent(shown);
    placeOutputs(shown, vm, spec.outputs);
    host._svInitial = initialValues(host, vm);
    feedInputs(host, vm, spec);
    // a binding that subscribed before the component was shown follows it now
    if (host._svCallback) { watchValue(host); host._svCallback(true); }
    // and what the server sent it meanwhile that its data could not hold
    var queued = host._svQueued;
    host._svQueued = null;
    if (queued) queued.forEach(function(d) { sv.update(host.id, d); });
  }

  // An update of a nested component not shown: declared fields into the
  // data it starts from (an input's value too, through .value), the rest
  // -- edits, labels, method-like keys -- once it mounts
  function holdUpdate(host, data) {
    var p = host._svPrepared, served = p.data, rest = {}, field = p.spec.input;
    unsetOptional(optionalFields(p.spec.optional), data);
    if (data['.evals']) { revive(data, data['.evals']); delete data['.evals']; }
    if ('.value' in data && field && /^[A-Za-z_$][\w$]*$/.test(field)) {
      data[field] = data['.value'];
      delete data['.value'];
    }
    Object.keys(data).forEach(function(k) {
      if (k === 'id') return;
      if (k.charAt(0) !== '.' && Object.prototype.hasOwnProperty.call(served, k)) served[k] = fresh(data[k]);
      else rest[k] = data[k];
    });
    if (Object.keys(rest).length) (host._svQueued = host._svQueued || []).push(rest);
    // the binding reports the value it now starts from
    if (host._svCallback) host._svCallback(true);
  }

  // A component that is not the binding's own any more -- its parent hides
  // it, or the host leaves the page -- stops being followed
  function detach(host) {
    if (host._shinyVueUnwatch) { host._shinyVueUnwatch(); host._shinyVueUnwatch = null; }
    if (host._shinyVueObserver) { host._shinyVueObserver.disconnect(); host._shinyVueObserver = null; }
    if (host._svHideObserver) { host._svHideObserver.disconnect(); host._svHideObserver = null; }
    host._shinyVue = null;
  }

  // <shiny-vue-host of="id">: the component of a host nested in this
  // template (.vue_islands()), rendered here as a child of this one -- so
  // what Vue and the component library pass down a tree (provide/inject:
  // a form's items, a config provider's size) reaches it -- and as the
  // element it is on its own, from its template without the box-less root
  // (a tooltip's trigger is the button; a space's or a button group's CSS
  // for its direct children reaches it), as upstream's DOM. Its host stays
  // in the holder, hidden: the binding's element, shinyjs's, update_*()'s;
  // shinyjs::hide() on it hides the component (mirrorHidden()).
  var nestedHost = {
    name: 'ShinyVueHost',
    inheritAttrs: false,
    // v-model on it follows the component's value, the field Shiny reads,
    // as on any Vue component: a form's model holds the value of a control
    // written in R, as a Vue form's v-model on its controls
    props: { of: { type: String, required: true }, modelValue: null },
    emits: ['update:modelValue'],
    setup: function(props, ctx) {
      var host = document.getElementById(props.of);
      var vnodeProps = Vue.getCurrentInstance().vnode.props || {};
      var modelled = Object.prototype.hasOwnProperty.call(vnodeProps, 'onUpdate:modelValue');
      var p = host && host.hasAttribute('data-shiny-vue-nested') ? host._svPrepared : null;
      if (!p) {
        warn('<shiny-vue-host of="' + props.of + '">: no nested component of that id');
        return function() { return null; };
      }
      if (p.bare && !p.inlineDef) p.inlineDef = Object.assign({}, p.options, { template: p.bare });
      var def = p.inlineDef || p.options;
      Vue.provide(HOST_KEY, { host: host, globals: p.globals, nested: true });
      var child = Vue.ref(null), failed = Vue.ref(false);
      // one that fails to compile or mount is reported, and its parent
      // carries on; later errors go on as any component's do
      Vue.onErrorCaptured(function(e) {
        if (host._shinyVue) return;
        if (window.console) console.error('[shiny-vue] "' + host.id + '" could not be mounted: ' + e.message);
        failed.value = true;
        return false;
      });
      Vue.onMounted(function() {
        if (!child.value) return;
        var root = function() { return child.value && elementOf(child.value); };
        // the element that stands for it here is marked with its id, and
        // takes the id of the root it has on its own, <id>_container,
        // unless the component library gave it one of its own
        var el = root();
        if (el && el.nodeType === 1) {
          el.setAttribute('data-shiny-vue-of', host.id);
          if (p.bare && !el.id) el.id = host.id + '_container';
        }
        afterMount(host, child.value, p, root);
        mirrorHidden(host, root);
        if (modelled) modelValue(host, child.value, p.spec.input, props, ctx.emit);
      });
      Vue.onBeforeUnmount(function() { detach(host); });
      return function() {
        if (failed.value) return null;
        // the attributes and directives the tag it is in gives it -- a
        // tooltip's listeners and ref -- go on to the component's element
        return Vue.h(def, Object.assign({ ref: child }, ctx.attrs, p.rootProps));
      };
    }
  };
  // v-model on <shiny-vue-host>: the model takes the component's value as
  // it mounts and on every change -- at once (flush: 'sync'), so a form
  // item validating on that change reads it -- and the component takes the
  // model's when the model changes (a form's resetFields(), the server's
  // update of the model). The value is the field Shiny reads; one reported
  // by an expression can be read but not written.
  function modelValue(host, vm, input, props, emit) {
    if (!input) { warn('<shiny-vue-host of="' + host.id + '" v-model>: the component has no value'); return; }
    var read = getter(input), writable = /^[A-Za-z_$][\w$]*$/.test(input);
    var same = function(a, b) { return a === b || JSON.stringify(a) === JSON.stringify(b); };
    var cur = read(vm);
    if (!same(cur, props.modelValue)) emit('update:modelValue', cur);
    Vue.watch(function() { return read(vm); }, function(v) {
      if (!same(v, props.modelValue)) emit('update:modelValue', v);
    }, { flush: 'sync', deep: true });
    Vue.watch(function() { return props.modelValue; }, function(v) {
      if (writable && !same(v, read(vm))) vm[input] = v;
    }, { deep: true });
  }
  // The element a component stands as: its root, or -- a root that is a
  // fragment or a teleport's anchor (a dialog) -- the first element it
  // renders
  function elementOf(vm) {
    var n = vm.$el, sub = vm.$.subTree, end = sub && sub.anchor;
    for (var i = 0; n && n.nodeType !== 1 && n !== end && i < 20; i++) n = n.nextSibling;
    return n && n.nodeType === 1 ? n : null;
  }

  // shinyjs::hide() and hidden() set display: none on a host, or the class
  // shinyjs-hide: carried over to the element of a nested component, whose
  // host is out of sight in its parent's holder
  function mirrorHidden(host, root) {
    if (typeof MutationObserver === 'undefined') return;
    var apply = function() {
      var el = root();
      if (!el || el.nodeType !== 1) return;
      var hide = host.style.display === 'none' || host.classList.contains('shinyjs-hide');
      if (hide && el.style.display !== 'none') { el._svDisplay = el.style.display; el.style.display = 'none'; }
      else if (!hide && el.style.display === 'none' && el._svDisplay !== undefined) {
        el.style.display = el._svDisplay; el._svDisplay = undefined;
      }
    };
    apply();
    if (host._svHideObserver) host._svHideObserver.disconnect();
    host._svHideObserver = new MutationObserver(apply);
    host._svHideObserver.observe(host, { attributes: true, attributeFilter: ['style', 'class'] });
  }

  // The component's value, in
  // $inputs as they change -- before any debounce, and with no Shiny on the
  // page, so another component's v_bind("$inputs.<id>") follows at once
  function feedInputs(host, vm, spec) {
    var inputs = sv.inputs();
    var follow = function(name, expr) {
      var get = getter(expr);
      vm.$watch(function() { return get(this); }, function(v) {
        inputs[name] = copied(v);
      }, { immediate: true, deep: true });
    };
    if (spec.input) follow(host.getAttribute('data-shiny-vue-id') || host.id, spec.input);
  }

  // A component an output renders (render_el_table()) shares the output's
  // id, and Shiny warns of an input and an output bound to one id. Its value
  // is sent as rhandsontable sends its own, with setInputValue() and no
  // binding: on load, and on every change.
  function reportFromOutput(host, vm) {
    var id = host.getAttribute('data-shiny-vue-id');
    var spec = host._shinyVueSpec;
    if (!id || !spec.input || !window.Shiny) return;
    var get = getter(spec.input);
    var name = id + (spec.type ? ':' + spec.type : '');
    var send = function() { Shiny.setInputValue(name, reported(get(vm))); };
    // stopped with the instance when Vue unmounts it
    vm.$watch(function() { return get(this); }, send, { deep: true });
    if (Shiny.shinyapp && Shiny.shinyapp.isConnected && Shiny.shinyapp.isConnected()) send();
    else if (window.jQuery) jQuery(document).one('shiny:connected', send);
  }

  // A click on the host itself -- shinyjs::click(id), el.click() -- is the
  // component's: the host has no box to be clicked, so it goes to the first
  // thing in the component that takes a click. A user's click lands inside
  // and bubbles up with another target, and is left alone.
  function forwardClick(host, root) {
    host._svClickRoot = root;
    if (host._svClickForward) return;
    host._svClickForward = true;
    var sel = 'button, a[href], input, select, textarea, [role="button"], [tabindex]:not([tabindex="-1"])';
    host.addEventListener('click', function(e) {
      if (e.target !== host || !host._shinyVue) return;
      var el = host._svClickRoot && host._svClickRoot();
      if (!el || el.nodeType !== 1) return;
      var target = (el.matches(sel) ? el : el.querySelector(sel)) || el.firstElementChild;
      if (target && typeof target.click === 'function') target.click();
    });
  }

  // Data outputs a component's data follows (vue_app(outputs =)): an
  // element for each, which Shiny binds as an output -- visible while the
  // component is, so held back with it when it is hidden
  function placeOutputs(host, vm, outputs) {
    var ids = Array.isArray(outputs) ? outputs : (outputs ? [outputs] : []);
    if (!ids.length) return;
    var holder = document.createElement('span');
    holder.setAttribute('data-shiny-vue-outputs', '');
    ids.forEach(function(id) {
      var out = document.getElementById(id);
      if (!out) {
        out = document.createElement('span');
        out.id = id;
        out.className = 'shiny-vue-data-output';
        holder.appendChild(out);
      }
      // a component's fields follow it; useOutput() only reads it
      if (vm) {
        (out._svTargets = out._svTargets || []).push({ vm: vm, host: host });
        if (out._svFields !== undefined) assignFields(vm, host, id, out._svFields);
      }
    });
    host.appendChild(holder);
    // bound with the page if Shiny has not started yet, here if it has
    if (window.Shiny && Shiny.initializedPromise && Shiny.bindAll) {
      Promise.resolve(Shiny.initializedPromise).then(function() { Shiny.bindAll(holder); });
    } else if (window.Shiny && Shiny.shinyapp && Shiny.bindAll) {
      Shiny.bindAll(holder);
    }
  }
  // A data output's fields, set on a component as update_vue() sets them:
  // only fields it declares, as Vue tracks no others
  function assignFields(vm, host, output, fields) {
    var setupState = vm.$ && vm.$.setupState;
    Object.keys(fields).forEach(function(k) {
      if (!(k in vm.$data) && !(setupState && k in setupState)) {
        warn('output "' + output + '" sets "' + k + '", which is not a field of "' + host.id + '"; declare it in data');
        return;
      }
      vm[k] = fields[k];
    });
  }

  // Updates sent to an output before it drew its component, applied now
  function applyPending(host) {
    var id = host.getAttribute('data-shiny-vue-id');
    var output = id && document.getElementById(id);
    if (!output || !output._svPending) return;
    var pending = output._svPending;
    output._svPending = null;
    Promise.resolve().then(function() {
      pending.forEach(function(data) { sv.update(id, data); });
    });
  }

  // Bootstrap's tooltip and popover -- bslib's tooltip() and popover() --
  // take the element they wrap as their trigger: here the host, which has
  // no box (display: contents), so they could neither place the tip nor see
  // the trigger on screen, and hid it again at once. A host that is a
  // trigger gets a box the size of the component: a block around one that
  // fills its line (an input), inline-block around one narrower (a button).
  // Measured again as the tip opens, for a component hidden when mounted.
  function boxTrigger(host) {
    if (!/^(tooltip|popover)$/.test(host.getAttribute('data-bs-toggle') || '')) return;
    var fit = function() {
      host.style.display = 'block';
      host.style.width = '';
      var el = host.querySelector(':scope > [data-shiny-vue-root]');
      while (el && getComputedStyle(el).display === 'contents') el = el.firstElementChild;
      if (el && el.getBoundingClientRect().width < host.getBoundingClientRect().width - 1) {
        // fit-content, or a flex container (bslib's main) stretches it
        host.style.display = 'inline-block';
        host.style.width = 'fit-content';
      }
    };
    fit();
    if (!host._svTriggerFit) {
      host._svTriggerFit = true;
      host.addEventListener('show.bs.tooltip', fit);
      host.addEventListener('show.bs.popover', fit);
    }
  }

  // The data fields an input reads: "value", "active || null" (active),
  // "({from: from, to: to})" (from, to).
  function inputFields(expr) {
    if (!expr) return [];
    var several = expr.match(/^\(\{(.*)\}\)$/);
    if (several) return several[1].split(',').map(function(p) { return p.split(':')[0].trim(); });
    var head = expr.match(/^[A-Za-z_$][\w$]*/);
    return head ? [head[0]] : [];
  }
  // What they held when the component was put on the page, for
  // shinyjs::reset()
  function initialValues(host, vm) {
    var out = {};
    inputFields(host._shinyVueSpec.input).forEach(function(f) {
      if (f in vm) out[f] = JSON.stringify(plain(vm[f]) === undefined ? null : plain(vm[f]));
    });
    return out;
  }

  // shinyjs::reset() puts Shiny's own inputs back as the page first had
  // them -- it knows them by their markup and calls update*Input(). The
  // components under the element reset go back the same way, here.
  function resetHosts(id) {
    var el = id ? document.getElementById(id) : document.body;
    if (!el) return;
    var hosts = el.matches && el.matches(HOST) ? [el] : [];
    hosts = hosts.concat(Array.prototype.slice.call(el.querySelectorAll(HOST)));
    hosts.forEach(function(host) {
      var vm = host._shinyVue, initial = host._svInitial;
      if (!vm || !initial) return;
      Object.keys(initial).forEach(function(f) { vm[f] = JSON.parse(initial[f]); });
    });
  }
  function wrapShinyjsReset() {
    var js = window.shinyjs;
    if (!js || typeof js.reset !== 'function' || js.reset._shinyVue) return;
    var original = js.reset;
    js.reset = function(params) {
      var out = original.apply(this, arguments);
      try { resetHosts(params && params.id); } catch (e) {
        if (window.console) console.error('[shiny-vue] shinyjs::reset(): ' + e.message);
      }
      return out;
    };
    js.reset._shinyVue = true;
  }
  if (window.jQuery) {
    jQuery(document).on('shiny:connected shiny:value', wrapShinyjsReset);
  }

  // shinyjs::disable() sets `disabled` on the element it is given, which is
  // the host. A component's own `disabled` field is what it draws from, so
  // carry the attribute over.
  // Enabled again, the field goes back to what it was before -- often unset,
  // so that the component follows what is around it again (a form's
  // disabled, which an explicit false would override) -- not to
  // false. Kept on the host, which outlives a nested component's instance.
  function watchDisabled(host, vm) {
    if (typeof MutationObserver === 'undefined' || !('disabled' in vm.$data)) return;
    var apply = function() {
      var on = host.hasAttribute('disabled');
      if (on && !host._svDisabledByAttr) {
        host._svDisabledByAttr = true;
        host._svDisabledBefore = vm.disabled;
        vm.disabled = true;
      } else if (!on && host._svDisabledByAttr) {
        host._svDisabledByAttr = false;
        vm.disabled = host._svDisabledBefore;
      }
    };
    // disabled before it mounted -- shinyjs::disabled() in the UI
    if (host.hasAttribute('disabled')) {
      if (host._svDisabledByAttr) vm.disabled = true;
      else apply();
    }
    var obs = new MutationObserver(apply);
    obs.observe(host, { attributes: true, attributeFilter: ['disabled'] });
    host._shinyVueObserver = obs;
  }

  // a store, a ref, a reactive, a computed, a watch: state the page reads
  function isStore(host) {
    var opt = host.querySelector(':scope > script[data-shiny-vue-options]');
    return !!opt && /"store":\s*true|"state":\s*\{/.test(opt.textContent);
  }
  function mountAll(scope) {
    scope = scope || document;
    var hosts = [];
    if (scope.matches && scope.matches(HOST)) hosts.push(scope);
    if (scope.querySelectorAll) {
      hosts = hosts.concat(Array.prototype.slice.call(scope.querySelectorAll(HOST)));
    }
    // stores first: the components that read them may come earlier
    hosts.filter(isStore).forEach(mount);
    hosts.forEach(mount);
    return hosts;
  }

  // The component behind an id, mounted first if need be, as {instance: vm}.
  sv.find = function(id) {
    var host = byId(String(id).replace(/^#/, ''));
    if (!host || !host.hasAttribute('data-shiny-vue')) return null;
    var vm = mount(host);
    return vm ? { instance: vm } : null;
  };
  sv.mount = mountAll;

  // The reported value: a field, or an expression over the fields ("active
  // || null" reports nothing selected as NULL rather than "").
  function getter(expr) {
    if (/^[A-Za-z_$][\w$]*$/.test(expr)) return function(vm) { return vm[expr]; };
    var f = new Function('with (this) { return (' + expr + '); }');
    return function(vm) { return f.call(vm); };
  }

  // A host leaving the page takes its instance and its questions with it. A
  // bound host hears it from Shiny (unsubscribe); a host with no value of its
  // own -- a table, an alert -- is never bound, so removals are watched for.
  function release(host) {
    if (host._shinyVueObserver) host._shinyVueObserver.disconnect();
    host._shinyVueObserver = null;
    dropQuestions(host);
    if (host._shinyVueApp) {
      try { Vue.render(null, host._shinyVueBox); } catch (e) {
        warn('"' + host.id + '" could not be unmounted: ' + e.message);
      }
      host._shinyVueApp._shinyVueUnmount();
    }
    // a store goes with its host; drawn again, it starts from its state
    if (host._shinyVueStore) {
      if (storeRegistry) delete storeRegistry[host.id];
      if (host._shinyVueStore.$dispose) host._shinyVueStore.$dispose();
      if (pinia) delete pinia.state.value[host.id];
      host._shinyVueStore = null;
    }
    // so does a ref, a reactive or a computed
    var kind = host._shinyVueState;
    if (kind && kind !== 'watch' && states[kind] && stateHosts[kind + '\u0000' + host.id] === host) {
      delete states[kind][host.id];
      delete rawStates[kind][host.id];
      delete stateHosts[kind + '\u0000' + host.id];
    }
    host._shinyVueApp = null;
    host._shinyVue = null;
    // drawn again, it is read again from its spec
    host._svPrepared = null;
  }
  sv.release = release;
  if (typeof MutationObserver !== 'undefined' && typeof document !== 'undefined') {
    var gone = new MutationObserver(function(records) {
      records.forEach(function(r) {
        Array.prototype.forEach.call(r.removedNodes, function(n) {
          if (n.nodeType !== 1) return;
          var hosts = n.matches && n.matches('[data-shiny-vue]') ? [n] : [];
          hosts = hosts.concat(Array.prototype.slice.call(n.querySelectorAll('[data-shiny-vue]')));
          hosts.forEach(function(h) {
            // Moved rather than removed -- a dialog appended to <body> -- is
            // still on the page
            if (h._shinyVue && !document.documentElement.contains(h)) release(h);
          });
        });
      });
    });
    var startWatching = function() {
      gone.observe(document.documentElement, { childList: true, subtree: true });
    };
    if (document.documentElement) startWatching();
  }

  // ── updates and method calls from the server ────────────────────────────
  //
  // One message type each, whatever the component. Not the binding's
  // receiveMessage(): Shiny hands an input message only to a *bound* input,
  // and a component with no value of its own -- an avatar, a progress bar, a
  // table -- is mounted but not bound, so its updates would be dropped
  // without a word. These find the host by id, bound or not.

  function warn(text) { if (window.console) console.warn('[shiny-vue] ' + text); }
  var warned = {};
  function warnOnce(text) { if (!warned[text]) { warned[text] = true; warn(text); } }

  // Assign the fields a component declares. A field it does not declare is
  // refused with a warning rather than assigned: Vue would not track it, so
  // the update could never take effect. A component with something to do
  // beyond assigning -- move a carousel, check tree nodes -- defines
  // shinyVueReceive(data), which handles what it can and returns the rest.
  // Keys starting with a dot are the bridge's, not fields. A layer above it
  // registers what it handles -- a label, an error message, say -- and
  // `.resolve` answers a question a component asked.
  sv.hooks = sv.hooks || {};
  // How a component layer finds an object a method takes, by index or name
  sv.refs = sv.refs || {};

  // The element a component's id names: its host, or -- a component an
  // output renders, the output holding that id -- the host whose inputs are
  // named after it (data-shiny-vue-id)
  function byId(id) {
    var el = document.getElementById(id);
    if (el && el.hasAttribute('data-shiny-vue')) return el;
    var named = document.querySelectorAll('[data-shiny-vue-id]');
    for (var i = 0; i < named.length; i++) {
      if (named[i].getAttribute('data-shiny-vue-id') === id) return named[i];
    }
    return el;
  }
  sv.byId = byId;
  // the component instance under a host's: a table's el-table
  sv.componentOf = componentOf;

  // Changes made in place (update_vue(insert =, replace =, delete =, set =)):
  // `.edit` splices a list field -- rows inserted at a position, replaced or
  // deleted by position, or by a key field's value -- and `.set` assigns
  // by path ("items", 2, "done"), so a long list or a deep object is not
  // sent whole. `nameOf` gives the field's name in the instance, or null.
  // A component that has to know --
  // a table renumbering its selection -- gets shinyVueEdited(edit).
  // By key, an edit may also say `merge` (a replaced row's fields go into
  // the row, the rest kept), `children` (the field holding a row's rows: a
  // tree, searched through), `atKeys` (`at` holds keys, not positions), and
  // `key: true` (the field the component keys its rows by, from its
  // shinyVueRowKey()).
  function applyEdits(vm, data, nameOf, id) {
    var e = data['.edit'];
    if (e) {
      delete data['.edit'];
      var name = nameOf(e.field), list = name ? ownField(vm, name) : null;
      if (!Array.isArray(list)) {
        warn('update: "' + e.field + '" is not a list of "' + id + '"; the edit was ignored');
      } else {
        var rows = e.rows || [], at = e.at === null || e.at === undefined ? [] : [].concat(e.at);
        // key: true -- the field the component keys its rows by, as it says
        if (e.key === true) {
          e.key = (typeof vm.shinyVueRowKey === 'function' && vm.shinyVueRowKey(e.field)) || 'id';
        }
        var find = function(v) {
          for (var i = 0; i < list.length; i++) {
            if (list[i] && String(list[i][e.key]) === String(v)) return i;
          }
          return -1;
        };
        if (e.op === 'insert') {
          // before the row with the key `at`, or at a position
          var i0 = !at.length ? list.length : e.atKeys ? find(at[0]) : at[0] - 1;
          if (i0 < 0) i0 = list.length;
          list.splice.apply(list, [i0, 0].concat(rows));
        } else if (e.key && (e.merge || e.children) && e.op !== 'insert') {
          // by key, in a tree (`children` names the rows under a row), and
          // merged (only the fields given change): the row is replaced by
          // a copy, and each row above it by a copy holding the new rows,
          // so no list or row the component was given is changed in place
          var pathOf = function(rs, v) {
            for (var i = 0; i < rs.length; i++) {
              if (rs[i] && String(rs[i][e.key]) === String(v)) return [i];
              var sub = e.children && rs[i] && rs[i][e.children];
              var p = Array.isArray(sub) ? pathOf(sub, v) : null;
              if (p) return [i].concat(p);
            }
            return null;
          };
          // the rows at the end of the path: replaced by `by`, [] deletes
          var rebuild = function(rs, p, by) {
            var out = rs.slice(), old = rs[p[0]];
            if (p.length === 1) {
              out.splice.apply(out, [p[0], 1].concat(by(old)));
              return out;
            }
            var copy = Object.assign({}, old);
            copy[e.children] = rebuild(old[e.children], p.slice(1), by);
            out.splice(p[0], 1, copy);
            return out;
          };
          var targets = e.op === 'delete' ? at : rows;
          targets.forEach(function(r, k) {
            // a replaced row's key: `at`'s, or its own
            var v = e.op === 'delete' ? r : at.length ? at[k] : r[e.key], path = pathOf(list, v);
            if (!path) {
              if (e.op === 'replace' && !e.merge) list.push(r);
              else warn('update: no row of "' + id + '" has ' + e.key + ' ' + v + '; the row was not changed');
              return;
            }
            var next = rebuild(list, path, function(old) {
              return e.op === 'delete' ? [] : [e.merge ? Object.assign({}, old, r) : r];
            });
            // only the top row on the path changed: splice that one
            if (next.length < list.length) list.splice(path[0], 1);
            else list.splice(path[0], 1, next[path[0]]);
          });
        } else if (e.op === 'replace') {
          rows.forEach(function(r, k) {
            if (e.key) {
              // by key: the row with that key, or a new one at the end
              var i = find(r[e.key]);
              if (i >= 0) list.splice(i, 1, r); else list.push(r);
            } else if (at[k] !== undefined) {
              list.splice(at[k] - 1, 1, r);
            }
          });
        } else if (e.op === 'delete') {
          var idx = e.key ? at.map(find).filter(function(i) { return i >= 0; })
                          : at.map(function(i) { return i - 1; });
          idx.sort(function(a, b) { return b - a; }).forEach(function(i) { list.splice(i, 1); });
        }
        if (typeof vm.shinyVueEdited === 'function') vm.shinyVueEdited(e);
      }
    }
    var sets = data['.set'];
    if (sets) {
      delete data['.set'];
      sets.forEach(function(st) {
        var parts = [].concat(st.path), first = nameOf(parts[0]);
        if (!first) { warn('update: "' + parts[0] + '" is not a field of "' + id + '"; the update was ignored'); return; }
        parts[0] = first;
        var bound = vm.$options && vm.$options.shinyVueBound && vm.$options.shinyVueBound[first];
        var o = vm;
        for (var i = 0; i < parts.length - 1; i++) {
          o = !bound ? o[parts[i]] : i === 0 ? ownField(vm, parts[0]) : ownChild(o, parts[i]);
          if (o === null || typeof o !== 'object') {
            warn('update: "' + st.path.join('.') + '" of "' + id + '" does not exist; the update was ignored');
            return;
          }
        }
        o[parts[parts.length - 1]] = st.value;
      });
    }
  }

  sv.update = function(id, data) {
    var host = byId(id);
    // a field the component library renamed: the old name still reaches it,
    // deprecated (the spec's `renamed`, old name -> field)
    var renamed = host && host._shinyVueSpec && host._shinyVueSpec.renamed;
    if (renamed) {
      Object.keys(data).forEach(function(k) {
        if (!Object.prototype.hasOwnProperty.call(renamed, k)) return;
        warnOnce('update: "' + k + '" of "' + id + '" is deprecated; its name is now "' +
                 renamed[k] + '"');
        data[renamed[k]] = data[k];
        delete data[k];
      });
    }
    var vm = host && host.hasAttribute('data-shiny-vue') ? mount(host) : null;
    // An output not drawn yet -- an update sent while the server renders it,
    // from an observer of an input that reports on load -- gets it once drawn
    if (!vm && host && host.classList.contains('shiny-vue-output')) {
      (host._svPending = host._svPending || []).push(data);
      return;
    }
    // an answer to a question asked under an id with no component -- the
    // router's guard -- settles it all the same
    if (!vm && data['.resolve'] && typeof sv.hooks['.resolve'] === 'function') {
      sv.hooks['.resolve'](host || null, data['.resolve'], null);
      return;
    }
    // A nested component its parent does not show yet -- a dialog's body
    // before it first opens: its fields are set in the data it will start
    // from, the rest waits for it to mount
    if (!vm && host && host.hasAttribute('data-shiny-vue-nested') && host._svPrepared) {
      holdUpdate(host, data);
      return;
    }
    if (!vm) { warn('update: no component with id "' + id + '"'); return; }
    // what the server sets is what a nested component starts from when its
    // parent draws it again
    var served = host.hasAttribute('data-shiny-vue-nested') && host._svPrepared && host._svPrepared.data;
    if (served) {
      Object.keys(data).forEach(function(k) {
        if (k.charAt(0) !== '.' && k !== 'id' && Object.prototype.hasOwnProperty.call(served, k)) {
          served[k] = fresh(data[k]);
        }
      });
    }
    // announced to screen readers, as Shiny's update*Input() does
    if (!host.hasAttribute('aria-live')) host.setAttribute('aria-live', 'polite');
    // NA in R: back to the component library's default
    unsetOptional(optionalOf(vm), data);
    // A function in an update -- a new formatter, a form rule's validator --
    // travels as source too
    if (data['.evals']) { revive(data, data['.evals']); delete data['.evals']; }
    var setupFields = vm.$ && vm.$.setupState;
    applyEdits(vm, data, function(f) {
      return f in vm.$data || (setupFields && f in setupFields) ? f : null;
    }, id);
    var rest = {};
    Object.keys(data).forEach(function(k) {
      if (k === 'id' || k === '.value') return;
      if (k.charAt(0) === '.' && typeof sv.hooks[k] === 'function') {
        sv.hooks[k](host, data[k], vm);
      } else {
        rest[k] = data[k];
      }
    });
    if (typeof vm.shinyVueReceive === 'function') rest = vm.shinyVueReceive(rest) || {};
    // `.value` is the component's value, whichever field that is
    if ('.value' in data && host._shinyVueSpec && host._shinyVueSpec.input) {
      var field = host._shinyVueSpec.input.match(/^[A-Za-z_$][\w$]*$/);
      if (field) rest[field[0]] = data['.value'];
      else warn('update: "' + id + '" reports an expression, so `value` cannot be set');
    }
    // fields of the instance: data, or state returned by setup()
    var setupState = vm.$ && vm.$.setupState;
    Object.keys(rest).forEach(function(k) {
      if (!(k in vm.$data) && !(setupState && k in setupState)) {
        warn('update: "' + k + '" is not a field of "' + id + '"; the update was ignored');
        return;
      }
      // R sends a vector of one as a bare value; a field that holds a list
      // -- a multiple select's selection, a tree's expanded keys -- keeps
      // holding one
      var v = rest[k];
      if (Array.isArray(vm[k]) && v !== null && v !== undefined && !Array.isArray(v) &&
          typeof v !== 'object') {
        v = [v];
      }
      vm[k] = v;
    });
    // Report the new value, as Shiny's own update*Input() does
    if (vm._svReport) vm._svReport();
  };

  // ── asking the server ───────────────────────────────────────────────────
  //
  // A component that cannot go on without the server -- a tree node's
  // children, a cascader's next column, a select's matches -- asks: the
  // question goes to input$<input> with a request number, and the promise
  // settles when an update carries `.resolve: {request, value}` back. With
  // no server to ask, the answer is null at once.
  //
  // A question is not kept for ever: one the server never answers -- no
  // observer, an error, a lost connection -- settles as null after
  // sv.askTimeout (30 s), and the questions of a component that leaves the
  // page settle at once, so nothing waits on a spinner or stays in memory.
  var pending = {}, nextRequest = 0;
  sv.askTimeout = 30000;
  // An answer can also be a refusal (`failed`): the promise rejects, and a
  // lazy loader can tell its library the load failed, so it can be tried
  // again.
  function settle(request, value, failed) {
    var p = pending[request];
    if (!p) return false;
    delete pending[request];
    clearTimeout(p.timer);
    if (failed) p.reject(new Error('the server refused request ' + request));
    else p.resolve(value);
    return true;
  }
  sv.ask = function(input, question, owner) {
    if (typeof Shiny === 'undefined' || !Shiny.setInputValue) return Promise.resolve(null);
    var request = ++nextRequest;
    var payload = plain(question) || {};
    payload.request = request;
    var host = owner && owner._shinyVueHost ? owner._shinyVueHost : null;
    return new Promise(function(resolve, reject) {
      pending[request] = {
        resolve: resolve, reject: reject, host: host,
        timer: setTimeout(function() {
          if (settle(request, null)) warn('no answer to input$' + input + ' request ' + request +
                                          ' within ' + sv.askTimeout / 1000 + ' s');
        }, sv.askTimeout)
      };
      // Shiny drops a value set before its socket is open (a lazy tree
      // asks for its roots as it mounts, with the page): sent once it is
      var send = function() { Shiny.setInputValue(input, payload, { priority: 'event' }); };
      var open = Shiny.shinyapp && Shiny.shinyapp.isConnected && Shiny.shinyapp.isConnected();
      if (open || !window.jQuery) send();
      else jQuery(document).one('shiny:connected', send);
    });
  };
  sv.hooks['.resolve'] = function(host, answer) {
    if (!answer || !settle(answer.request, answer.value, answer.failed)) {
      warn('update: "' + (host ? host.id : 'the router') + '" answered request ' + (answer && answer.request) +
           ', which nothing is waiting for');
    }
  };
  function dropQuestions(host) {
    Object.keys(pending).forEach(function(r) {
      if (!host || pending[r].host === host) settle(r, null);
    });
  }
  if (typeof jQuery !== 'undefined') {
    jQuery(document).on('shiny:disconnected', function() { dropQuestions(null); });
  }

  // The component the instance renders, whose methods its library documents:
  // $refs.el if marked, else the first child of the given name, else the
  // first child at all.
  function componentOf(vm, name) {
    // A component named outright is looked for; otherwise the one the
    // template marks ref="el", or the first
    if (!name && vm.$refs && vm.$refs.el) return vm.$refs.el;
    var found = null;
    (function walk(node, depth) {
      if (found || depth > 4) return;
      var kids = children(node);
      for (var i = 0; i < kids.length; i++) {
        if (!name || kids[i].name === name) { found = kids[i]; return; }
      }
      for (var j = 0; j < kids.length && !found; j++) walk(kids[j].instance, depth + 1);
    })(vm.$, 0);
    if (found) return publicOf(found.instance);
    var first = children(vm.$)[0];
    return first ? publicOf(first.instance) : null;
  }
  // Vue 3 has no $children: the component instances are found in the
  // rendered tree, each with its component's name
  function children(inst) {
    var out = [];
    (function walk(vnode) {
      if (!vnode) return;
      if (vnode.component) {
        out.push({ instance: vnode.component,
                   name: (vnode.type && (vnode.type.name || vnode.type.__name)) || '' });
        return;
      }
      if (Array.isArray(vnode.children)) vnode.children.forEach(walk);
    })(inst && inst.subTree);
    return out;
  }
  // What a template ref would give: the exposed methods of a <script setup>
  // component, the instance otherwise
  function publicOf(inst) {
    if (inst.exposed) {
      if (!inst.exposeProxy) inst.exposeProxy = new Proxy(inst.exposed, {
        get: function(t, k) { return k in t ? Vue.unref(t[k]) : inst.proxy[k]; }
      });
      return inst.exposeProxy;
    }
    return inst.proxy;
  }

  var SAFE_NAME = /^[A-Za-z][A-Za-z0-9_]*$/;

  function reportResult(input, value) {
    if (!input || typeof Shiny === 'undefined' || !Shiny.setInputValue) return;
    Shiny.setInputValue(input, plain(value === undefined ? true : value), { priority: 'event' });
  }

  // Call a method of the component behind an id, and report what it returns
  // -- a promise's value once it settles -- as input$<input>.
  sv.call = function(msg) {
    if (!SAFE_NAME.test(msg.method)) { warn('call: refusing method name "' + msg.method + '"'); return; }
    var args = msg.args || [];
    if (!Array.isArray(args)) args = [args];
    var host = byId(msg.id);
    // A component drawn as markup with a binding of its own (a drawer)
    // lists its methods on the element
    if (host && !host.hasAttribute('data-shiny-vue') && host._svMethods &&
        Object.prototype.hasOwnProperty.call(host._svMethods, msg.method)) {
      reportResult(msg.input, host._svMethods[msg.method].apply(host, args));
      return;
    }
    var vm = host && host.hasAttribute('data-shiny-vue') ? mount(host) : null;
    var owner = vm;
    if (!vm) { warn('call: no component with id "' + msg.id + '"'); return; }
    var target = componentOf(vm, msg.component);
    // a host with no component under it -- a store -- runs its own: a
    // store's actions are its host's methods
    if (!target && !msg.component && typeof vm[msg.method] === 'function') target = vm;
    if (!target) { warn('call: no component under "' + msg.id + '"'); return; }
    // An argument that names an object the component holds -- a table's
    // row, an upload's file -- by an index or a name, since the object
    // itself cannot cross the wire: {".ref": kind, value: ...}
    args = args.map(function(a) {
      if (!a || typeof a !== 'object' || !a['.ref']) return a;
      var resolve = sv.refs[a['.ref']];
      if (!resolve) { warn('call: no way to find a "' + a['.ref'] + '"'); return a; }
      var found = resolve(a.value, owner, target);
      if (found === undefined) warn('call: no ' + a['.ref'] + ' ' + JSON.stringify(a.value) + ' in "' + msg.id + '"');
      return found;
    });
    if (typeof target[msg.method] !== 'function') {
      warn('call: "' + msg.method + '" is not a method of the component behind "' + msg.id + '"');
      return;
    }
    var result;
    try { result = target[msg.method].apply(target, args); }
    catch (e) { warn('call: ' + msg.method + '() raised: ' + e.message); return; }
    if (vm._svReport) vm._svReport();   // a method can change a reported value
    // A promise that rejects -- a form's validate() on invalid fields -- is
    // an answer, not an error: with no input to report it to, it is dropped
    // rather than left unhandled
    if (!msg.input) {
      if (result && typeof result.then === 'function') result.then(null, function() {});
      return;
    }
    if (result && typeof result.then === 'function') {
      result.then(function(v) { reportResult(msg.input, v); },
                  function() { reportResult(msg.input, false); });
    } else {
      reportResult(msg.input, result);
    }
  };

  var hasShiny = typeof Shiny !== 'undefined' && !!Shiny.InputBinding && !!Shiny.inputBindings;
  if (hasShiny && Shiny.addCustomMessageHandler) {
    Shiny.addCustomMessageHandler('shinyVueUpdate', function(msg) { sv.update(msg.id, msg); });
    Shiny.addCustomMessageHandler('shinyVueCall', sv.call);
    Shiny.addCustomMessageHandler('shinyVueRouter', function(msg) {
      if (!sv.router) { warn('update_vue_router(): no vue_router() on the page'); return; }
      if (msg.id !== sv.routerId) { warn('update_vue_router(): no router "' + msg.id + '"'); return; }
      sv.router[msg.replace ? 'replace' : 'push'](msg.path);
    });
  }
  if (!hasShiny) {
    // A page with no Shiny -- R Markdown, a static site: mount once it is there
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', function() { mountAll(document); });
    } else {
      mountAll(document);
    }
    return;
  }

  // ── the Shiny binding ───────────────────────────────────────────────────

  // the binding's callback, on every change of the component's value
  function watchValue(el) {
    var vm = el._shinyVue, field = el._shinyVueSpec && el._shinyVueSpec.input;
    if (!vm || !field || !el._svCallback || el._shinyVueUnwatch) return;
    var get = getter(field), callback = el._svCallback;
    el._shinyVueUnwatch = vm.$watch(function() { return get(this); },
                                    function() { callback(true); }, { deep: true });
  }

  var binding = new Shiny.InputBinding();
  jQuery.extend(binding, {
    // Shiny calls find() whenever it binds a piece of the page -- start-up,
    // renderUI(), insertUI() -- so mounting here covers all three, before
    // Shiny asks for a value.
    find: function(scope) {
      var node = scope && scope.nodeType ? scope : (jQuery(scope)[0] || document);
      return jQuery(mountAll(node));
    },
    // Only a component with a value is an input; the others are mounted all
    // the same, but binding them would add an input$<id> of NULL for each.
    getId: function(el) {
      // one an output holds reports through reportFromOutput(), unbound
      if (!(el._shinyVueSpec && el._shinyVueSpec.input)) return null;
      if (el.hasAttribute('data-shiny-vue-id')) return null;
      return el.id;
    },
    getType: function(el) {
      return (el._shinyVueSpec && el._shinyVueSpec.type) || false;
    },
    getValue: function(el) {
      var vm = el._shinyVue, field = el._shinyVueSpec && el._shinyVueSpec.input;
      if (!field) return null;
      // a nested component its parent does not show yet: the value it has
      // in its data, which it starts from once shown
      if (!vm) {
        var p = el._svPrepared;
        return p && p.data ? reported(getter(field)(fresh(p.data))) : null;
      }
      return reported(getter(field)(vm));
    },
    setValue: function(el, value) {
      var vm = el._shinyVue, field = el._shinyVueSpec && el._shinyVueSpec.input;
      var target = field && field.match(/^[A-Za-z_$][\w$]*/);
      if (vm && target && target[0] in vm.$data) vm[target[0]] = value;
    },
    // A nested component its parent does not show yet is subscribed all
    // the same, and followed from when it is shown (afterMount())
    subscribe: function(el, callback) {
      el._svCallback = callback;
      watchValue(el);
    },
    // Leaving the page -- removeUI(), a renderUI() redrawn: the instance goes
    // too, rather than living on over detached DOM.
    unsubscribe: function(el) {
      if (el._shinyVueUnwatch) el._shinyVueUnwatch();
      el._shinyVueUnwatch = null;
      el._svCallback = null;
      release(el);
    },
    getRatePolicy: function(el) {
      return (el._shinyVueSpec && el._shinyVueSpec.rate) || null;
    },
    // shinyvalidate asks the binding to show a rule's message before it looks
    // for a Bootstrap .form-group, so a component library can show it its
    // own way: shinyVue.setInvalid / clearInvalid, or a plain message below.
    setInvalid: function(el, data) {
      var msg = (data && data.message) || '';
      if (typeof sv.setInvalid === 'function') return sv.setInvalid(el, msg);
      var box = el.querySelector(':scope > .shiny-vue-invalid');
      if (!box) {
        box = document.createElement('div');
        box.className = 'shiny-vue-invalid';
        box.style.color = '#dc3545';
        box.style.fontSize = '0.875em';
        el.appendChild(box);
      }
      box.textContent = msg;
    },
    clearInvalid: function(el) {
      if (typeof sv.clearInvalid === 'function') return sv.clearInvalid(el);
      var box = el.querySelector(':scope > .shiny-vue-invalid');
      if (box) box.parentNode.removeChild(box);
    },
    // session$sendInputMessage(id, list(field = value)), for anyone who sends
    // one to a component with a value: the same as shinyVueUpdate.
    receiveMessage: function(el, data) {
      sv.update(el.id, data);
    }
  });
  Shiny.inputBindings.register(binding, 'shiny.vue');

  // ── render_vue(): an output that keeps what the user did ────────────
  //
  // renderUI() replaces everything on every render, and with it what the
  // user had done: a table's sort, a tree's open nodes, the tab they were
  // on. render_vue() applies a render as a change instead -- a three-way
  // comparison of the server's last render, its new one and the page:
  //
  // * markup the server did not change is left as the page has it, so
  //   bindings that changed it (an open tab, a moved dialog) keep that;
  // * text and attributes the server did change are set on the page;
  // * each component (a host) whose template and options are unchanged
  //   gets only the data fields the server changed since its last render,
  //   so a field the user changed and the server did not stays the user's.
  //
  // Anything else -- an element added or removed, a component's template
  // or options changed, a host where there was none -- and the output is
  // rendered afresh, as renderUI() would.
  function topHosts(root) {
    return Array.prototype.filter.call(root.querySelectorAll(HOST), function(h) {
      return !h.parentElement.closest(HOST) || !root.contains(h.parentElement.closest(HOST));
    });
  }
  function hostSpec(host) {
    var tpl = host.querySelector(':scope > script[data-shiny-vue-template]');
    var opt = host.querySelector(':scope > script[data-shiny-vue-options]');
    if (!tpl || !opt) return null;
    var spec = JSON.parse(opt.textContent);
    var data = (spec.options && spec.options.data) || {};
    var rest = JSON.parse(opt.textContent);
    if (rest.options) delete rest.options.data;
    // functions in the data (a column's formatter) may change from render
    // to render; they are revived when sent, so they are data like any other
    rest.evals = (rest.evals || []).filter(function(p) { return !/^options\.data\./.test(p); });
    // An id drawn at random each render -- the R side marks one it drew for
    // a component given none -- is not a difference; an id the author gave
    // is the component's identity, and another one is another component.
    var generated = spec.generated === true;
    var norm = function(x) { return generated ? x.split(host.id).join('\u0000') : x; };
    return { id: generated ? null : host.id,
             data: data, evals: (spec.evals || []).filter(function(p) { return /^options\.data\./.test(p); }),
             keys: Object.keys(data).sort().join(','),
             shape: norm(tpl.textContent) + '\u0001' + norm(JSON.stringify(rest)) };
  }
  // Text and attributes the server changed between its last render and this
  // one, set on the page. False when the structure differs: then nothing is
  // touched and the caller renders afresh.
  function changes(last, next, live, out) {
    if (last.isEqualNode(next)) return true;          // nothing the server changed here
    if (!live || last.nodeType !== next.nodeType || last.nodeName !== next.nodeName) return false;
    if (last.nodeType === 3) { out.push(function() { live.data = next.data; }); return true; }
    if (last.nodeType !== 1) return true;
    if (last.matches(HOST)) return true;              // a component: compared by its spec
    if (last.nodeName === 'SCRIPT' || last.nodeName === 'STYLE') return false;
    var names = {};
    Array.prototype.forEach.call(last.attributes, function(a) { names[a.name] = 1; });
    Array.prototype.forEach.call(next.attributes, function(a) { names[a.name] = 1; });
    Object.keys(names).forEach(function(n) {
      var v = next.getAttribute(n);
      if (last.getAttribute(n) === v) return;
      out.push(function() { if (v === null) live.removeAttribute(n); else live.setAttribute(n, v); });
    });
    var lk = last.childNodes, nk = next.childNodes, vk = live.childNodes;
    if (lk.length !== nk.length || lk.length !== vk.length) return false;
    for (var i = 0; i < lk.length; i++) if (!changes(lk[i], nk[i], vk[i], out)) return false;
    return true;
  }
  // The components a host holds in its holders -- a tab's content, a
  // nested one -- are on the page where its template put them, not where
  // the server's markup has them: found by id, each patched as the host
  // is. False when anything else there changed, or one has no id of its
  // own: the output is rendered afresh.
  function held(host) {
    return Array.prototype.slice.call(host.querySelectorAll(':scope > [data-shiny-vue-islands] ' + HOST));
  }
  function bare(host) {
    var c = host.cloneNode(true);
    Array.prototype.forEach.call(c.querySelectorAll(':scope > [data-shiny-vue-islands] ' + HOST), function(h) {
      h.textContent = '';
    });
    return c;
  }
  function heldChanges(last, next, el, updates) {
    var lh = held(last), nh = held(next);
    if (lh.length !== nh.length) return false;
    if (!lh.length) return true;
    if (!bare(last).isEqualNode(bare(next))) return false;
    for (var i = 0; i < nh.length; i++) {
      var a = hostSpec(lh[i]), b = hostSpec(nh[i]);
      if (!a || !b || !a.id || a.id !== b.id || a.shape !== b.shape || a.keys !== b.keys) return false;
      var live = byId(b.id);
      if (!live || !el.contains(live) || !live._shinyVue) return false;
      updates.push({ host: live, spec: b });
    }
    return true;
  }
  function parse(html) {
    var holder = document.createElement('div');
    holder.innerHTML = html || '';
    return holder;
  }
  function remember(el, html) {
    el._svLast = parse(html);
    var live = topHosts(el), last = topHosts(el._svLast);
    last.forEach(function(h, i) {
      var spec = hostSpec(h);
      if (live[i] && spec) live[i]._svSent = JSON.parse(JSON.stringify(spec.data));
      held(h).forEach(function(k) {
        var ks = hostSpec(k), lk = ks && ks.id && byId(ks.id);
        if (lk && el.contains(lk)) lk._svSent = JSON.parse(JSON.stringify(ks.data));
      });
    });
  }
  function applyRender(el, content) {
    var last = el._svLast;
    if (!last || !content) return false;
    var next = parse(content.html);
    var lastHosts = topHosts(last), nextHosts = topHosts(next), liveHosts = topHosts(el);
    if (lastHosts.length !== nextHosts.length || liveHosts.length !== lastHosts.length) return false;
    var updates = [];
    for (var i = 0; i < nextHosts.length; i++) {
      var a = hostSpec(lastHosts[i]), b = hostSpec(nextHosts[i]), host = liveHosts[i];
      if (!a || !b || a.id !== b.id || a.shape !== b.shape || a.keys !== b.keys || !host._shinyVue) return false;
      updates.push({ host: host, spec: b });
      if (!heldChanges(lastHosts[i], nextHosts[i], el, updates)) return false;
    }
    // the page's elements: a moved node (a dialog appended to <body>) has
    // left the output, so the walk below finds fewer children and gives up
    var edits = [];
    if (!changes(last, next, el, edits)) return false;
    edits.forEach(function(f) { f(); });
    updates.forEach(function(u) {
      var vm = u.host._shinyVue, sentBefore = u.host._svSent || {};
      // compared as sent -- functions still their source text -- then revived
      var asSent = JSON.parse(JSON.stringify(u.spec.data));
      unsetOptional(optionalOf(vm), u.spec.data);
      revive({ options: { data: u.spec.data } }, u.spec.evals);
      Object.keys(asSent).forEach(function(k) {
        if (JSON.stringify(asSent[k]) === JSON.stringify(sentBefore[k])) return;
        if (k in vm.$data) vm[k] = u.spec.data[k];
      });
      u.host._svSent = asSent;
      if (vm._svReport) vm._svReport();
    });
    el._svLast = next;
    return true;
  }
  // A render that changed only data comes as data: each changed field, JSON
  // as the page reads it ({value, evals}), assigned as applyRender() would.
  // A page that cannot apply it -- its component gone -- asks for the
  // markup: input$<output>__vue_redraw renders the output again, whole.
  function applyPatch(el, patch) {
    var host = document.getElementById(patch.host);
    var vm = host && el.contains(host) && host._shinyVue;
    if (!vm) {
      if (window.Shiny && Shiny.setInputValue) {
        Shiny.setInputValue(el.id + '__vue_redraw', Date.now(), { priority: 'event' });
      }
      return;
    }
    var sent = host._svSent || (host._svSent = {});
    Object.keys(patch.fields || {}).forEach(function(k) {
      var asSent = JSON.parse(patch.fields[k]);
      var field = JSON.parse(patch.fields[k]);
      if (field.value === null && optionalOf(vm)[k]) field.value = undefined;
      revive(field, field.evals);
      sent[k] = asSent.value;
      if (k in vm.$data) vm[k] = field.value;
      // the server's own loading, kept when the recalculation's mask ends
      if (k === 'loading' && el._svLoading !== undefined) el._svLoading = field.value;
    });
    if (vm._svReport) vm._svReport();
  }
  // An output drawing a component with a `loading` field (a table) shows
  // that field's mask while Shiny recalculates it, in place of fading it
  function showLoading(el, show) {
    if (!el.hasAttribute('data-shiny-vue-loading')) return;
    var hosts = topHosts(el);
    var vm = hosts.length && hosts[0]._shinyVue;
    if (!vm || !('loading' in vm.$data)) return;
    if (show) {
      if (el._svLoading === undefined) el._svLoading = vm.loading;
      vm.loading = true;
    } else if (el._svLoading !== undefined) {
      vm.loading = el._svLoading;
      el._svLoading = undefined;
    }
  }
  var outputBinding = new Shiny.OutputBinding();
  jQuery.extend(outputBinding, {
    find: function(scope) { return jQuery(scope).find('.shiny-vue-output'); },
    showProgress: function(el, show) {
      Shiny.OutputBinding.prototype.showProgress.call(this, el, show);
      showLoading(el, show);
    },
    renderValue: function(el, content) {
      if (content && content.patch) {
        applyPatch(el, content.patch);
        jQuery(el).trigger('shiny-vue:patched');
        return;
      }
      var deps = (content && content.deps) || [];
      return Promise.resolve(deps.length ? Shiny.renderDependenciesAsync(deps) : null).then(function() {
        if (applyRender(el, content)) { jQuery(el).trigger('shiny-vue:patched'); return; }
        return Promise.resolve(Shiny.renderContentAsync(el, content)).then(function() {
          remember(el, content && content.html);
          jQuery(el).trigger('shiny-vue:rendered');
        });
      });
    }
  });
  Shiny.outputBindings.register(outputBinding, 'shiny.vue.output');

  // render_vue_data(): fields of a component's data, JSON as the page reads
  // it ({fields, evals}), set on every component following the output
  var dataBinding = new Shiny.OutputBinding();
  jQuery.extend(dataBinding, {
    find: function(scope) { return jQuery(scope).find('.shiny-vue-data-output'); },
    renderValue: function(el, json) {
      delete sv.errors()[el.id];
      var data = typeof json === 'string' ? JSON.parse(json) : { fields: json };
      revive(data, data.evals);
      el._svFields = data.fields || {};
      sv.outputValues()[el.id] = el._svFields;
      (el._svTargets || []).forEach(function(t) {
        assignFields(t.vm, t.host, el.id, el._svFields);
      });
    },
    showProgress: function(el, show) {
      Shiny.OutputBinding.prototype.showProgress.call(this, el, show);
      sv.recalculating()[el.id] = !!show;
    },
    // the error reaches the components, $errors.<id>; the element itself,
    // hidden in them, shows nothing. A silent req() is not an error.
    renderError: function(el, err) {
      if (!err || !err.message) { delete sv.errors()[el.id]; return; }
      sv.errors()[el.id] = { message: err.message, type: err.type || null };
    },
    clearError: function(el) {
      delete sv.errors()[el.id];
    }
  });
  Shiny.outputBindings.register(dataBinding, 'shiny.vue.data');
})();
