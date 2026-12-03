//// Convert each shape into a list of points called a RenderPath.

import gleam/float
import gleam/int
import gleam/list
import shape.{
  type Path, type Point, type Shape, Arc, Circle, ColorShape, Line, Point,
  Polygon,
}

const pi = 3.141592653589793

pub type RenderPath {
  RenderPath(
    points: List(Point),
    thickness: Float,
    color: String,
    start: Float,
    end: Float,
  )
}

@external(javascript, "./canvas.mjs", "setDrawing")
pub fn set_drawing(paths: List(RenderPath)) -> Nil

@external(javascript, "./canvas.mjs", "setSpeed")
pub fn set_speed(rate: Float) -> Nil

@external(javascript, "./canvas.mjs", "resetClock")
pub fn reset_clock() -> Nil

@external(javascript, "./math_ffi.mjs", "cos")
fn cos(rad: Float) -> Float

@external(javascript, "./math_ffi.mjs", "sin")
fn sin(rad: Float) -> Float

pub fn render_path(path: Path, default_color: String) -> RenderPath {
  let #(points, color) = shape_to_polyline(path.shape, default_color)
  RenderPath(points, path.thickness, color, path.start, path.end)
}

fn shape_to_polyline(
  s: Shape,
  color: String,
) -> #(List(Point), String) {
  case s {
    Line(a, b) -> #([a, b], color)
    Circle(center, radius) -> #(arc_points(center, radius, 0.0, 360.0, 48), color)
    Arc(center, radius, start_deg, end_deg) -> {
      let span = float.absolute_value(end_deg -. start_deg)
      let steps = int.max(8, float.round(span /. 7.5))
      #(arc_points(center, radius, start_deg, end_deg, steps), color)
    }
    Polygon(pts) ->
      case pts {
        [first, ..] -> #(list.append(pts, [first]), color)
        [] -> #([], color)
      }
    ColorShape(inner, custom_color) -> shape_to_polyline(inner, custom_color)
  }
}

fn arc_points(
  center: Point,
  radius: Float,
  start_deg: Float,
  end_deg: Float,
  steps: Int,
) -> List(Point) {
  do_arc_points(0, steps, center, radius, start_deg, end_deg, [])
}

fn do_arc_points(
  i: Int,
  steps: Int,
  center: Point,
  radius: Float,
  start_deg: Float,
  end_deg: Float,
  acc: List(Point),
) -> List(Point) {
  case i > steps {
    True -> list.reverse(acc)
    False -> {
      let t = int.to_float(i) /. int.to_float(steps)
      let deg = start_deg +. t *. { end_deg -. start_deg }
      let rad = deg *. pi /. 180.0
      let pt =
        Point(
          center.x +. radius *. cos(rad),
          center.y +. radius *. sin(rad),
        )
      do_arc_points(i + 1, steps, center, radius, start_deg, end_deg, [pt, ..acc])
    }
  }
}