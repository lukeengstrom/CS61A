//// The library of saved drawings. A drawing is a name and the source of its draw
//// function.

import examples
import gleam/list
import gleam/string

const storage_key = "animator_library"

// ASCII Record Separator (0x1E) and Unit Separator (0x1F) keep user code
// verbatim in localStorage without escaping newlines or quotes.
const record_sep = "\u{001E}"

const field_sep = "\u{001F}"

pub type Library {
  Library(active: String, drawings: List(#(String, String)))
}

// ── localStorage (data_ffi.mjs) ───────────────────────────────────────────────

/// The string stored in localStorage under key, or an Error if there isn't one.
@external(javascript, "./data_ffi.mjs", "storageGet")
pub fn storage_get(key: String) -> Result(String, Nil)

/// Store value in localStorage under key, replacing anything already there. If that
/// isn't possible, this logs the reason to the browser console.
@external(javascript, "./data_ffi.mjs", "storageSet")
pub fn storage_set(key: String, value: String) -> Nil

// ── The new-drawing prompt (data_ffi.mjs) ─────────────────────────────────────

/// Prompt the user to name a new drawing; "" (empty string) means they
/// cancelled or left it blank.
@external(javascript, "./data_ffi.mjs", "promptDrawingName")
pub fn prompt_drawing_name() -> String

// ── Library persistence ───────────────────────────────────────────────────────

pub fn default_library() -> Library {
  let active = case examples.all {
    [#(name, _), ..] -> name
    [] -> "untitled"
  }
  Library(active: active, drawings: examples.all)
}

pub fn load_library() -> Library {
  case storage_get(storage_key) {
    Error(Nil) -> default_library()
    Ok(raw) -> decode_library(raw)
  }
}

pub fn save_library(lib: Library) -> Nil {
  storage_set(storage_key, encode_library(lib))
}

fn encode_library(lib: Library) -> String {
  let encoded_items =
    list.map(lib.drawings, fn(item) {
      let #(name, source) = item
      name <> field_sep <> source
    })
  string.join([lib.active, ..encoded_items], record_sep)
}

fn decode_library(raw: String) -> Library {
  case string.split(raw, record_sep) {
    [active, ..raw_items] -> {
      let drawings =
        list.filter_map(raw_items, fn(entry) {
          case string.split_once(entry, field_sep) {
            Ok(#(name, source)) -> Ok(#(name, source))
            Error(Nil) -> Error(Nil)
          }
        })
      case drawings {
        [] -> default_library()
        _ -> Library(active: active, drawings: drawings)
      }
    }
    [] -> default_library()
  }
}

pub fn get_source(lib: Library, name: String) -> String {
  case list.key_find(lib.drawings, name) {
    Ok(source) -> source
    Error(Nil) ->
      case lib.drawings {
        [#(_, first_source), ..] -> first_source
        [] -> ""
      }
  }
}

pub fn update_drawing(lib: Library, name: String, source: String) -> Library {
  let updated = upsert(lib.drawings, name, source)
  Library(active: name, drawings: updated)
}

fn upsert(
  drawings: List(#(String, String)),
  name: String,
  source: String,
) -> List(#(String, String)) {
  case drawings {
    [] -> [#(name, source)]
    [#(k, _), ..rest] if k == name -> [#(name, source), ..rest]
    [first, ..rest] -> [first, ..upsert(rest, name, source)]
  }
}