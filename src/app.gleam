//// Animator -- an application for program-generated drawings.

import builtins
import data.{type Library}
import drawing
import editor
import errors
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string
import lustre
import lustre/attribute as attr
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import parser
import render
import shape.{type Path}

/// Your app's public address, once you've deployed it in Problem 13, such as
/// "https://your-username.github.io/animator/".
pub const public_url = "https://lukeengstrom.github.io/CS61A/"

/// Set to True if you would like your app's URL included in the course gallery.
pub const include_app_in_gallery = False

/// A link to your video from Problem 14, which anyone with the link can watch.
pub const video_url = "https://drive.google.com/file/d/1wtmrt2oA3rhrY87J6XdQ0kZ1jvOkfPFa/view?usp=sharing"

/// Set to True if you would like your video included in the course gallery.
pub const include_video_in_gallery = False

const starter_code = "fn draw(shape_slider: Int) -> List(Path) {\n  [Path(Line(Point(0, 0), Point(100, 100)), 0, 10, 2)]\n}\n"

const initial_stroke_color = "#d4c5a0"

const new_drawing_value = "__new_drawing__"

// ── Model ──────────────────────────────────────────────────────────────────────

pub type Model {
  Model(
    library: Library,
    // The code currently in the editor.
    source: String,
    // Whether the code editor is shown.
    code_open: Bool,
    // Parse or evaluation error, if any.
    error: Option(String),
    // Playback, shape, and color controls.
    shape_slider: Int,
    speed: Float,
    default_color: String,
  )
}

pub type Msg {
  SetCode(String)
  SelectDrawing(String)

  // Playback & parameter controls
  SetShapeSlider(String)
  SetSpeed(String)
  SetDefaultColor(String)
  Pause
  Play
  ResetClock

  // Layout controls
  ToggleCode
}

// ── Init ───────────────────────────────────────────────────────────────────────

pub fn init(_flags: Nil) -> #(Model, Effect(Msg)) {
  let lib = data.load_library()
  let initial_source = data.get_source(lib, lib.active)
  #(
    Model(
      library: lib,
      source: initial_source,
      code_open: True,
      error: None,
      shape_slider: 50,
      speed: 1.0,
      default_color: initial_stroke_color,
    ),
    effect.batch([
      editor.mount(initial_source, SetCode),
      effect.from(fn(dispatch) { dispatch(SetCode(initial_source)) }),
    ]),
  )
}

// Parse and evaluate a draw function at the given shape-slider value, returning
// the rendered paths on success, or a human-readable message on failure.
fn run_source(shape_slider: Int, source: String) -> Result(List(Path), String) {
  case parser.parse_program(source, builtins.global_frame()) {
    Error(msg) -> Error(msg)
    Ok(program) ->
      drawing.try_draw(shape_slider, program)
      |> result.map_error(errors.error_message)
  }
}

fn evaluate_and_render(
  shape_slider: Int,
  source: String,
  color: String,
  reset: Bool,
) -> #(Option(String), Effect(Msg)) {
  case run_source(shape_slider, source) {
    Ok(paths) -> {
      let render_paths =
        list.map(paths, fn(p) { render.render_path(p, color) })
      #(
        None,
        effect.from(fn(_dispatch) {
          case reset {
            True -> render.reset_clock()
            False -> Nil
          }
          render.set_drawing(render_paths)
        }),
      )
    }
    Error(msg) -> #(
      Some(msg),
      effect.from(fn(_dispatch) { render.set_drawing([]) }),
    )
  }
}

fn parse_float_flexible(raw: String) -> Result(Float, Nil) {
  case float.parse(raw) {
    Ok(f) -> Ok(f)
    Error(Nil) ->
      case int.parse(raw) {
        Ok(i) -> Ok(int.to_float(i))
        Error(Nil) -> Error(Nil)
      }
  }
}

// ── Update ─────────────────────────────────────────────────────────────────────

pub fn update(model: Model, msg: Msg) -> #(Model, Effect(Msg)) {
  case msg {
    ToggleCode -> #(Model(..model, code_open: !model.code_open), effect.none())

    SetCode(text) -> {
      let updated_lib =
        data.update_drawing(model.library, model.library.active, text)
      let #(err, render_eff) =
        evaluate_and_render(
          model.shape_slider,
          text,
          model.default_color,
          True,
        )
      #(
        Model(..model, library: updated_lib, source: text, error: err),
        effect.batch([
          effect.from(fn(_dispatch) { data.save_library(updated_lib) }),
          render_eff,
        ]),
      )
    }

    SelectDrawing(choice) ->
      case choice == new_drawing_value {
        True -> {
          let raw_name = string.trim(data.prompt_drawing_name())
          case raw_name {
            "" -> #(model, effect.none())
            name -> {
              let source = case list.key_find(model.library.drawings, name) {
                Ok(existing) -> existing
                Error(Nil) -> starter_code
              }
              let updated_lib =
                data.update_drawing(model.library, name, source)
              let #(err, render_eff) =
                evaluate_and_render(
                  model.shape_slider,
                  source,
                  model.default_color,
                  True,
                )
              #(
                Model(
                  ..model,
                  library: updated_lib,
                  source: source,
                  error: err,
                ),
                effect.batch([
                  effect.from(fn(_dispatch) { data.save_library(updated_lib) }),
                  editor.mount(source, SetCode),
                  render_eff,
                ]),
              )
            }
          }
        }
        False -> {
          let source = data.get_source(model.library, choice)
          let updated_lib = data.Library(..model.library, active: choice)
          let #(err, render_eff) =
            evaluate_and_render(
              model.shape_slider,
              source,
              model.default_color,
              True,
            )
          #(
            Model(..model, library: updated_lib, source: source, error: err),
            effect.batch([
              effect.from(fn(_dispatch) { data.save_library(updated_lib) }),
              editor.mount(source, SetCode),
              render_eff,
            ]),
          )
        }
      }

    SetShapeSlider(raw) ->
      case int.parse(raw) {
        Error(Nil) -> #(model, effect.none())
        Ok(val) -> {
          let #(err, render_eff) =
            evaluate_and_render(val, model.source, model.default_color, False)
          #(Model(..model, shape_slider: val, error: err), render_eff)
        }
      }

    SetSpeed(raw) ->
      case parse_float_flexible(raw) {
        Error(Nil) -> #(model, effect.none())
        Ok(rate) -> #(
          Model(..model, speed: rate),
          effect.from(fn(_dispatch) { render.set_speed(rate) }),
        )
      }

    SetDefaultColor(hex) -> {
      let #(err, render_eff) =
        evaluate_and_render(model.shape_slider, model.source, hex, False)
      #(Model(..model, default_color: hex, error: err), render_eff)
    }

    Pause -> #(
      Model(..model, speed: 0.0),
      effect.from(fn(_dispatch) { render.set_speed(0.0) }),
    )

    Play -> {
      let rate = case model.speed == 0.0 {
        True -> 1.0
        False -> model.speed
      }
      #(
        Model(..model, speed: rate),
        effect.from(fn(_dispatch) { render.set_speed(rate) }),
      )
    }

    ResetClock -> #(
      model,
      effect.from(fn(_dispatch) { render.reset_clock() }),
    )
  }
}

// ── View ──────────────────────────────────────────────────────────────────

pub fn view(model: Model) -> Element(Msg) {
  let app_class = case model.code_open {
    True -> "app"
    False -> "app code-hidden"
  }
  html.div([attr.class(app_class)], [
    html.div([attr.class("code-col")], [
      view_library_bar(model),
      editor.view_panel(ToggleCode),
    ]),
    view_anim(model),
  ])
}

fn view_library_bar(model: Model) -> Element(Msg) {
  let drawing_options =
    list.map(model.library.drawings, fn(item) {
      let #(name, _) = item
      html.option(
        [attr.value(name), attr.selected(name == model.library.active)],
        name,
      )
    })

  let all_options =
    list.append(drawing_options, [
      html.option(
        [attr.value(new_drawing_value), attr.selected(False)],
        "+ New drawing...",
      ),
    ])

  html.div([attr.class("library-bar")], [
    html.label([attr.class("control-label")], [html.text("Drawing:")]),
    html.select(
      [
        attr.class("drawing-select"),
        attr.attribute("data-test-id", "drawing-select"),
        event.on_change(SelectDrawing),
      ],
      all_options,
    ),
  ])
}

fn view_anim(model: Model) -> Element(Msg) {
  html.div([attr.class("canvas-area")], [
    view_reveal_code(model),
    html.canvas([attr.id("animation-canvas"), attr.class("canvas")]),
    view_controls(model),
    view_error(model.error),
  ])
}

fn view_controls(model: Model) -> Element(Msg) {
  html.div([attr.class("controls-bar")], [
    html.div([attr.class("control-group")], [
      html.label([attr.class("control-label")], [
        html.text("Shape: " <> int.to_string(model.shape_slider)),
      ]),
      html.input([
        attr.type_("range"),
        attr.attribute("data-test-id", "shape-slider"),
        attr.min("0"),
        attr.max("100"),
        attr.value(int.to_string(model.shape_slider)),
        event.on_input(SetShapeSlider),
      ]),
    ]),
    html.div([attr.class("control-group")], [
      html.label([attr.class("control-label")], [
        html.text("Speed: " <> float.to_string(model.speed) <> "x"),
      ]),
      html.input([
        attr.type_("range"),
        attr.attribute("data-test-id", "speed-slider"),
        attr.min("-2.0"),
        attr.max("2.0"),
        attr.step("0.1"),
        attr.value(float.to_string(model.speed)),
        event.on_input(SetSpeed),
      ]),
    ]),
    html.div([attr.class("control-group")], [
      html.label([attr.class("control-label")], [html.text("Stroke:")]),
      html.input([
        attr.type_("color"),
        attr.class("color-picker"),
        attr.value(model.default_color),
        event.on_input(SetDefaultColor),
      ]),
    ]),
    html.div([attr.class("control-buttons")], [
      html.button(
        [
          attr.class("icon-btn"),
          attr.attribute("title", "Play"),
          event.on_click(Play),
        ],
        [html.text("▶")],
      ),
      html.button(
        [
          attr.class("icon-btn"),
          attr.attribute("title", "Pause"),
          event.on_click(Pause),
        ],
        [html.text("⏸")],
      ),
      html.button(
        [
          attr.class("icon-btn"),
          attr.attribute("title", "Restart"),
          event.on_click(ResetClock),
        ],
        [html.text("↺")],
      ),
    ]),
  ])
}

fn view_error(error: Option(String)) -> Element(Msg) {
  case error {
    None -> element.none()
    Some(msg) -> html.div([attr.class("error-banner")], [html.text(msg)])
  }
}

fn view_reveal_code(model: Model) -> Element(Msg) {
  case model.code_open {
    True -> element.none()
    False ->
      html.button(
        [
          attr.class("icon-btn reveal-code"),
          attr.attribute("title", "Show code"),
          event.on_click(ToggleCode),
        ],
        [html.text("⟩")],
      )
  }
}

// ── Main ───────────────────────────────────────────────────────────────────────

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}