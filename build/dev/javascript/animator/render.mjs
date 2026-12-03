//# sourceMappingURL=render.mjs.map
import * as $float from "../gleam_stdlib/gleam/float.mjs";
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import {
  setDrawing as set_drawing,
  setSpeed as set_speed,
  resetClock as reset_clock,
} from "./canvas.mjs";
import {
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
  CustomType as $CustomType,
  divideFloat,
} from "./gleam.mjs";
import { cos, sin } from "./math_ffi.mjs";
import * as $shape from "./shape.mjs";
import { Arc, Circle, ColorShape, Line, Point, Polygon } from "./shape.mjs";

export { reset_clock, set_drawing, set_speed };

export class RenderPath extends $CustomType {
  constructor(points, thickness, color, start, end) {
    super();
    this.points = points;
    this.thickness = thickness;
    this.color = color;
    this.start = start;
    this.end = end;
  }
}
export const RenderPath$RenderPath = (points, thickness, color, start, end) =>
  new RenderPath(points, thickness, color, start, end);
export const RenderPath$isRenderPath = (value) => value instanceof RenderPath;
export const RenderPath$RenderPath$points = (value) => value.points;
export const RenderPath$RenderPath$0 = (value) => value.points;
export const RenderPath$RenderPath$thickness = (value) => value.thickness;
export const RenderPath$RenderPath$1 = (value) => value.thickness;
export const RenderPath$RenderPath$color = (value) => value.color;
export const RenderPath$RenderPath$2 = (value) => value.color;
export const RenderPath$RenderPath$start = (value) => value.start;
export const RenderPath$RenderPath$3 = (value) => value.start;
export const RenderPath$RenderPath$end = (value) => value.end;
export const RenderPath$RenderPath$4 = (value) => value.end;

const pi = 3.141592653589793;

function do_arc_points(
  loop$i,
  loop$steps,
  loop$center,
  loop$radius,
  loop$start_deg,
  loop$end_deg,
  loop$acc
) {
  while (true) {
    let i = loop$i;
    let steps = loop$steps;
    let center = loop$center;
    let radius = loop$radius;
    let start_deg = loop$start_deg;
    let end_deg = loop$end_deg;
    let acc = loop$acc;
    let $ = i > steps;
    if ($) {
      return $list.reverse(acc);
    } else {
      let t = divideFloat($int.to_float(i), $int.to_float(steps));
      let deg = start_deg + (t * (end_deg - start_deg));
      let rad = ((deg * pi)) / 180.0;
      let pt = new Point(
        center.x + (radius * cos(rad)),
        center.y + (radius * sin(rad)),
      );
      loop$i = i + 1;
      loop$steps = steps;
      loop$center = center;
      loop$radius = radius;
      loop$start_deg = start_deg;
      loop$end_deg = end_deg;
      loop$acc = listPrepend(pt, acc);
    }
  }
}

function arc_points(center, radius, start_deg, end_deg, steps) {
  return do_arc_points(
    0,
    steps,
    center,
    radius,
    start_deg,
    end_deg,
    $List$Empty$const,
  );
}

function shape_to_polyline(loop$s, loop$color) {
  while (true) {
    let s = loop$s;
    let color = loop$color;
    if (s instanceof Line) {
      let a = s.start;
      let b = s.end;
      return [listPrepend(a, listPrepend(b, $List$Empty$const)), color];
    } else if (s instanceof Circle) {
      let center = s.center;
      let radius = s.radius;
      return [arc_points(center, radius, 0.0, 360.0, 48), color];
    } else if (s instanceof Arc) {
      let center = s.center;
      let radius = s.radius;
      let start_deg = s.start_deg;
      let end_deg = s.end_deg;
      let span = $float.absolute_value(end_deg - start_deg);
      let steps = $int.max(8, $float.round(span / 7.5));
      return [arc_points(center, radius, start_deg, end_deg, steps), color];
    } else if (s instanceof Polygon) {
      let pts = s.points;
      if (pts instanceof $Empty) {
        return [$List$Empty$const, color];
      } else {
        let first = pts.head;
        return [$list.append(pts, listPrepend(first, $List$Empty$const)), color];
      }
    } else {
      let inner = s.shape;
      let custom_color = s.color;
      loop$s = inner;
      loop$color = custom_color;
    }
  }
}

export function render_path(path, default_color) {
  let $ = shape_to_polyline(path.shape, default_color);
  let points = $[0];
  let color = $[1];
  return new RenderPath(points, path.thickness, color, path.start, path.end);
}
