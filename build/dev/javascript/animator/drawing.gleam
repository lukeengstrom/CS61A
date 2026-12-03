import errors.{type EvalError, BadDrawing, PathLimit}
import evaluator.{type GlobalFrame, type Value, VData, VInt, VList}
import gleam/int
import gleam/list
import gleam/result
import limits
import shape.{
  type Path, type Point, type Shape, Arc, Circle, ColorShape, Line, Path, Point,
  Polygon,
}

pub fn try_draw(
  shape_slider: Int,
  global: GlobalFrame,
) -> Result(List(Path), EvalError) {
  case evaluator.run("draw", [VInt(shape_slider)], global) {
    Ok(VList(items)) ->
      case list.length(items) > limits.path_limit {
        True -> Error(PathLimit)
        False -> list.try_map(items, to_path)
      }
    Ok(_) -> Error(BadDrawing("return value of draw is not a list"))
    Error(err) -> Error(err)
  }
}

fn to_path(v: Value) -> Result(Path, EvalError) {
  case v {
    VData("Path", [shape, VInt(start), VInt(end), VInt(thickness)]) -> {
      use s <- result.try(to_shape(shape))
      Ok(Path(
        s,
        int.to_float(start),
        int.to_float(end),
        int.to_float(thickness),
      ))
    }
    _ -> Error(BadDrawing("some element is not a well-formed path"))
  }
}

fn to_shape(v: Value) -> Result(Shape, EvalError) {
  case v {
    VData("Line", [start, end]) -> {
      use a <- result.try(to_point(start))
      use b <- result.try(to_point(end))
      Ok(Line(a, b))
    }
    VData("Circle", [center, VInt(radius)]) -> {
      use c <- result.try(to_point(center))
      Ok(Circle(c, int.to_float(int.absolute_value(radius))))
    }
    VData("Arc", [center, VInt(radius), VInt(start_deg), VInt(end_deg)]) -> {
      use c <- result.try(to_point(center))
      Ok(Arc(
        c,
        int.to_float(int.absolute_value(radius)),
        int.to_float(start_deg),
        int.to_float(end_deg),
      ))
    }
    VData("Polygon", [VList(pts)]) -> {
      use points <- result.try(list.try_map(pts, to_point))
      Ok(Polygon(points))
    }
    VData("ColorShape", [inner, color_val]) -> {
      use s <- result.try(to_shape(inner))
      use css_color <- result.try(to_color(color_val))
      Ok(ColorShape(s, css_color))
    }
    _ -> Error(BadDrawing("a Path's shape must be a recognized shape"))
  }
}

fn to_color(v: Value) -> Result(String, EvalError) {
  case v {
    VData("RGB", [VInt(r), VInt(g), VInt(b)]) -> {
      let cr = int.clamp(r, min: 0, max: 255)
      let cg = int.clamp(g, min: 0, max: 255)
      let cb = int.clamp(b, min: 0, max: 255)
      Ok(
        "rgb("
        <> int.to_string(cr)
        <> ", "
        <> int.to_string(cg)
        <> ", "
        <> int.to_string(cb)
        <> ")",
      )
    }
    VData("HSL", [VInt(h), VInt(s), VInt(l)]) -> {
      let cs = int.clamp(s, min: 0, max: 100)
      let cl = int.clamp(l, min: 0, max: 100)
      Ok(
        "hsl("
        <> int.to_string(h)
        <> ", "
        <> int.to_string(cs)
        <> "%, "
        <> int.to_string(cl)
        <> "%)",
      )
    }
    _ -> Error(BadDrawing("ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color"))
  }
}

fn to_point(v: Value) -> Result(Point, EvalError) {
  case v {
    VData("Point", [VInt(x), VInt(y)]) ->
      Ok(Point(int.to_float(x), int.to_float(y)))
    _ -> Error(BadDrawing("expected a Point"))
  }
}