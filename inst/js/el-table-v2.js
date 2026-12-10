// el_table_v2()'s selection column and editable columns, built as Element's
// own table-v2 examples build them (docs/examples/table-v2/selection.vue,
// inline-editing.vue): a column whose cellRenderer returns Element's
// checkbox or editor. The state is the component's -- the ticked keys in
// `selectedKeys`, the cell being edited in `editing` -- not written into
// the user's rows, as upstream's example writes `checked` and `editing`.
(function () {
  var se = window.shinyElement = window.shinyElement || {};

  // the component's id, for its inputs
  var ids = new WeakMap();
  function h() { return Vue.h.apply(null, arguments); }
  function EP() { return window.ElementPlus; }
  function report(vm, name, value) {
    if (window.Shiny && Shiny.setInputValue) {
      Shiny.setInputValue(ids.get(vm) + '_' + name, value, { priority: 'event' });
    }
  }
  function keyOf(vm) { return vm.rowKey || 'id'; }
  function kids(row) { return row && Array.isArray(row.children) ? row.children : []; }

  // Every row shown, children included
  function walk(rows, fn) {
    (rows || []).forEach(function (r) { fn(r); walk(kids(r), fn); });
  }

  // A row's state: a leaf from the set, a parent from its descendants
  function state(vm, row, set) {
    var c = kids(row);
    if (!c.length) {
      var on = set.has(String(row[keyOf(vm)]));
      return { all: on, some: on };
    }
    var all = true, some = false;
    c.forEach(function (r) {
      var s = state(vm, r, set);
      all = all && s.all;
      some = some || s.some;
    });
    return { all: all, some: some };
  }

  // The keys as Element's el-tree getCheckedKeys() gives them: a parent
  // whose descendants are all ticked is ticked with them, a half-ticked one
  // not. Keys not among the rows -- the data replaced -- stay.
  function settle(vm, set) {
    var k = keyOf(vm);
    walk(vm.data, function (r) {
      if (kids(r).length) {
        if (state(vm, r, set).all) set.add(String(r[k]));
        else set.delete(String(r[k]));
      }
    });
    return set;
  }

  function setKeys(vm, set) {
    settle(vm, set);
    // the keys as the rows give them, a number staying a number
    var shown = {};
    walk(vm.data, function (r) { shown[String(r[keyOf(vm)])] = r[keyOf(vm)]; });
    var old = vm.selectedKeys || [];
    var given = {};
    old.forEach(function (x) { given[String(x)] = x; });
    var keys = [];
    set.forEach(function (s) {
      keys.push(Object.prototype.hasOwnProperty.call(shown, s) ? shown[s] :
                Object.prototype.hasOwnProperty.call(given, s) ? given[s] : s);
    });
    vm.selectedKeys = keys;
    report(vm, 'selection_change', keys.length ? keys : null);
  }

  function toggle(vm, row, on) {
    var set = new Set((vm.selectedKeys || []).map(String)), k = keyOf(vm);
    var mark = function (r) {
      if (on) set.add(String(r[k])); else set.delete(String(r[k]));
      kids(r).forEach(mark);
    };
    mark(row);
    setKeys(vm, set);
  }

  function selectionColumn(vm) {
    return {
      key: 'shinyElementSelection',
      width: 48,
      align: 'center',
      cellRenderer: function (p) {
        var set = new Set((vm.selectedKeys || []).map(String));
        var s = state(vm, p.rowData, set);
        return h(EP().ElCheckbox, {
          modelValue: s.all,
          indeterminate: s.some && !s.all,
          'onUpdate:modelValue': function (v) { toggle(vm, p.rowData, !!v); },
          onClick: function (e) { e.stopPropagation(); }
        });
      },
      headerCellRenderer: function () {
        var set = new Set((vm.selectedKeys || []).map(String));
        var all = true, some = false, rows = vm.data || [];
        rows.forEach(function (r) {
          var s = state(vm, r, set);
          all = all && s.all;
          some = some || s.some;
        });
        all = all && rows.length > 0;
        return h(EP().ElCheckbox, {
          modelValue: all,
          indeterminate: some && !all,
          'onUpdate:modelValue': function (v) {
            var next = new Set((vm.selectedKeys || []).map(String)), k = keyOf(vm);
            walk(rows, function (r) {
              if (v) next.add(String(r[k])); else next.delete(String(r[k]));
            });
            setKeys(vm, next);
          }
        });
      }
    };
  }

  function isEditing(vm, row, col) {
    var e = vm.editing;
    return !!e && String(e.key) === String(row[keyOf(vm)]) && e.column === col;
  }

  function commit(vm) {
    var e = vm.editing;
    if (!e) return;
    vm.editing = null;
    if (e.value === e.old) return;
    e.row[e.column] = e.value;
    report(vm, 'cell_edit', { row: e.key, column: e.column, value: e.value, old: e.old });
  }

  // Element's editors under the names el_table_column(editable =) uses
  function editor(vm, col, p) {
    var row = p.rowData, kind = col.editable === true ? 'input' : col.editable;
    var props = Object.assign({}, col.editor || {});
    var choices = props.choices || [];
    delete props.choices;
    var common = Object.assign({
      size: 'small',
      style: 'width: 100%',
      modelValue: vm.editing.value,
      'onUpdate:modelValue': function (v) { if (vm.editing) vm.editing.value = v; },
      onKeydown: function (ev) {
        if (ev.key === 'Enter') commit(vm);
        else if (ev.key === 'Escape') vm.editing = null;
      },
      onVnodeMounted: function (vn) {
        var el = vn.el && vn.el.querySelector ? vn.el.querySelector('input, textarea') : null;
        if (el) el.focus();
      }
    }, props);
    if (kind === 'number') {
      return h(EP().ElInputNumber, Object.assign(common, {
        controlsPosition: 'right', onBlur: function () { commit(vm); }
      }));
    }
    if (kind === 'select') {
      return h(EP().ElSelect, Object.assign(common, {
        automaticDropdown: true,
        onChange: function () { commit(vm); },
        onVisibleChange: function (open) { if (!open) commit(vm); }
      }), {
        default: function () {
          return choices.map(function (c) {
            return h(EP().ElOption, { key: c.value, value: c.value, label: c.label });
          });
        }
      });
    }
    if (kind === 'date') {
      return h(EP().ElDatePicker, Object.assign(common, {
        type: 'date', valueFormat: 'YYYY-MM-DD',
        onChange: function () { commit(vm); }
      }));
    }
    return h(EP().ElInput, Object.assign(common, { onBlur: function () { commit(vm); } }));
  }

  function editableColumn(vm, col) {
    return Object.assign({}, col, {
      cellRenderer: function (p) {
        var row = p.rowData, key = col.dataKey || col.key;
        if (isEditing(vm, row, key)) return editor(vm, col, p);
        var v = row[key];
        return h('div', {
          class: 'el-table-v2-edit-cell',
          // an empty cell can still be double-clicked
          style: 'width: 100%; min-height: 23px; cursor: text',
          onDblclick: function () {
            vm.editing = { key: row[keyOf(vm)], row: row, column: key, value: v, old: v };
          }
        }, v === null || v === undefined ? '' : String(v));
      }
    });
  }

  // The columns Element is given: the user's, a selection column first,
  // editable ones drawn with an editor. A column with a cellRenderer of
  // its own keeps it.
  se.tableV2Columns = function (vm, columns, id) {
    ids.set(vm, id);
    var cols = (columns || []).map(function (c) {
      return c && c.editable && !c.cellRenderer ? editableColumn(vm, c) : c;
    });
    if (vm.selection) cols.unshift(selectionColumn(vm));
    return cols;
  };

  // update_el_table_v2(selected =)
  se.tableV2Select = function (vm, keys, id) {
    ids.set(vm, id);
    setKeys(vm, new Set([].concat(keys || []).map(String)));
  };
})();
