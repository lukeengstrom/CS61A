//# sourceMappingURL=data.mjs.map
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $string from "../gleam_stdlib/gleam/string.mjs";
import {
  storageGet as storage_get,
  storageSet as storage_set,
  promptDrawingName as prompt_drawing_name,
} from "./data_ffi.mjs";
import * as $examples from "./examples.mjs";
import {
  Ok,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
} from "./gleam.mjs";

export { prompt_drawing_name, storage_get, storage_set };

export class Library extends $CustomType {
  constructor(active, drawings) {
    super();
    this.active = active;
    this.drawings = drawings;
  }
}
export const Library$Library = (active, drawings) =>
  new Library(active, drawings);
export const Library$isLibrary = (value) => value instanceof Library;
export const Library$Library$active = (value) => value.active;
export const Library$Library$0 = (value) => value.active;
export const Library$Library$drawings = (value) => value.drawings;
export const Library$Library$1 = (value) => value.drawings;

const field_sep = "\u{001F}";

const record_sep = "\u{001E}";

const storage_key = "animator_library";

export function default_library() {
  let _block;
  let $ = $examples.all;
  if ($ instanceof $Empty) {
    _block = "untitled";
  } else {
    let name = $.head[0];
    _block = name;
  }
  let active = _block;
  return new Library(active, $examples.all);
}

function decode_library(raw) {
  let $ = $string.split(raw, record_sep);
  if ($ instanceof $Empty) {
    return default_library();
  } else {
    let active = $.head;
    let raw_items = $.tail;
    let drawings = $list.filter_map(
      raw_items,
      (entry) => {
        let $1 = $string.split_once(entry, field_sep);
        if ($1 instanceof Ok) {
          return $1;
        } else {
          return $1;
        }
      },
    );
    if (drawings instanceof $Empty) {
      return default_library();
    } else {
      return new Library(active, drawings);
    }
  }
}

export function load_library() {
  let $ = storage_get(storage_key);
  if ($ instanceof Ok) {
    let raw = $[0];
    return decode_library(raw);
  } else {
    return default_library();
  }
}

function encode_library(lib) {
  let encoded_items = $list.map(
    lib.drawings,
    (item) => {
      let name = item[0];
      let source = item[1];
      return (name + field_sep) + source;
    },
  );
  return $string.join(listPrepend(lib.active, encoded_items), record_sep);
}

export function save_library(lib) {
  return storage_set(storage_key, encode_library(lib));
}

export function get_source(lib, name) {
  let $ = $list.key_find(lib.drawings, name);
  if ($ instanceof Ok) {
    let source = $[0];
    return source;
  } else {
    let $1 = lib.drawings;
    if ($1 instanceof $Empty) {
      return "";
    } else {
      let first_source = $1.head[1];
      return first_source;
    }
  }
}

function upsert(drawings, name, source) {
  if (drawings instanceof $Empty) {
    return listPrepend([name, source], $List$Empty$const);
  } else {
    let k = drawings.head[0];
    if (k === name) {
      let rest = drawings.tail;
      return listPrepend([name, source], rest);
    } else {
      let first = drawings.head;
      let rest$1 = drawings.tail;
      return listPrepend(first, upsert(rest$1, name, source));
    }
  }
}

export function update_drawing(lib, name, source) {
  let updated = upsert(lib.drawings, name, source);
  return new Library(name, updated);
}
