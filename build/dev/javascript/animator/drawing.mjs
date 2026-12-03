//# sourceMappingURL=drawing.mjs.map
import * as $int from "../gleam_stdlib/gleam/int.mjs";
import * as $list from "../gleam_stdlib/gleam/list.mjs";
import * as $result from "../gleam_stdlib/gleam/result.mjs";
import * as $errors from "./errors.mjs";
import { BadDrawing, EvalError$PathLimit$const } from "./errors.mjs";
import * as $evaluator from "./evaluator.mjs";
import { VData, VInt, VList } from "./evaluator.mjs";
import {
  Ok,
  Error,
  Empty as $Empty,
  List$Empty$const as $List$Empty$const,
  prepend as listPrepend,
} from "./gleam.mjs";
import * as $limits from "./limits.mjs";
import * as $shape from "./shape.mjs";
import { Arc, Circle, ColorShape, Line, Path, Point, Polygon } from "./shape.mjs";

function to_color(v) {
  if (v instanceof VData) {
    let $ = v.fields;
    if ($ instanceof $Empty) {
      return new Error(
        new BadDrawing(
          "ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color",
        ),
      );
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        return new Error(
          new BadDrawing(
            "ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color",
          ),
        );
      } else {
        let $2 = $1.tail;
        if ($2 instanceof $Empty) {
          return new Error(
            new BadDrawing(
              "ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color",
            ),
          );
        } else if ($2.tail instanceof $Empty) {
          let $3 = $.head;
          if ($3 instanceof VInt) {
            let $4 = $1.head;
            if ($4 instanceof VInt) {
              let $5 = $2.head;
              if ($5 instanceof VInt) {
                let $6 = v.tag;
                if ($6 === "RGB") {
                  let r = $3[0];
                  let g = $4[0];
                  let b = $5[0];
                  let cr = $int.clamp(r, 0, 255);
                  let cg = $int.clamp(g, 0, 255);
                  let cb = $int.clamp(b, 0, 255);
                  return new Ok(
                    ((((("rgb(" + $int.to_string(cr)) + ", ") + $int.to_string(
                      cg,
                    )) + ", ") + $int.to_string(cb)) + ")",
                  );
                } else if ($6 === "HSL") {
                  let h = $3[0];
                  let s = $4[0];
                  let l = $5[0];
                  let cs = $int.clamp(s, 0, 100);
                  let cl = $int.clamp(l, 0, 100);
                  return new Ok(
                    ((((("hsl(" + $int.to_string(h)) + ", ") + $int.to_string(
                      cs,
                    )) + "%, ") + $int.to_string(cl)) + "%)",
                  );
                } else {
                  return new Error(
                    new BadDrawing(
                      "ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color",
                    ),
                  );
                }
              } else {
                return new Error(
                  new BadDrawing(
                    "ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color",
                  ),
                );
              }
            } else {
              return new Error(
                new BadDrawing(
                  "ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color",
                ),
              );
            }
          } else {
            return new Error(
              new BadDrawing(
                "ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color",
              ),
            );
          }
        } else {
          return new Error(
            new BadDrawing(
              "ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color",
            ),
          );
        }
      }
    }
  } else {
    return new Error(
      new BadDrawing("ColorShape expects an RGB(r, g, b) or HSL(h, s, l) color"),
    );
  }
}

function to_point(v) {
  if (v instanceof VData) {
    let $ = v.fields;
    if ($ instanceof $Empty) {
      return new Error(new BadDrawing("expected a Point"));
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        return new Error(new BadDrawing("expected a Point"));
      } else if ($1.tail instanceof $Empty) {
        let $2 = $.head;
        if ($2 instanceof VInt) {
          let $3 = $1.head;
          if ($3 instanceof VInt && v.tag === "Point") {
            let x = $2[0];
            let y = $3[0];
            return new Ok(new Point($int.to_float(x), $int.to_float(y)));
          } else {
            return new Error(new BadDrawing("expected a Point"));
          }
        } else {
          return new Error(new BadDrawing("expected a Point"));
        }
      } else {
        return new Error(new BadDrawing("expected a Point"));
      }
    }
  } else {
    return new Error(new BadDrawing("expected a Point"));
  }
}

function to_shape(v) {
  if (v instanceof VData) {
    let $ = v.fields;
    if ($ instanceof $Empty) {
      return new Error(
        new BadDrawing("a Path's shape must be a recognized shape"),
      );
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        let $2 = $.head;
        if ($2 instanceof VList && v.tag === "Polygon") {
          let pts = $2[0];
          return $result.try$(
            $list.try_map(pts, to_point),
            (points) => { return new Ok(new Polygon(points)); },
          );
        } else {
          return new Error(
            new BadDrawing("a Path's shape must be a recognized shape"),
          );
        }
      } else {
        let $2 = $1.tail;
        if ($2 instanceof $Empty) {
          let $3 = v.tag;
          if ($3 === "Line") {
            let start = $.head;
            let end = $1.head;
            return $result.try$(
              to_point(start),
              (a) => {
                return $result.try$(
                  to_point(end),
                  (b) => { return new Ok(new Line(a, b)); },
                );
              },
            );
          } else if ($3 === "Circle") {
            let $4 = $1.head;
            if ($4 instanceof VInt) {
              let center = $.head;
              let radius = $4[0];
              return $result.try$(
                to_point(center),
                (c) => {
                  return new Ok(
                    new Circle(c, $int.to_float($int.absolute_value(radius))),
                  );
                },
              );
            } else {
              return new Error(
                new BadDrawing("a Path's shape must be a recognized shape"),
              );
            }
          } else if ($3 === "ColorShape") {
            let inner = $.head;
            let color_val = $1.head;
            return $result.try$(
              to_shape(inner),
              (s) => {
                return $result.try$(
                  to_color(color_val),
                  (css_color) => { return new Ok(new ColorShape(s, css_color)); },
                );
              },
            );
          } else {
            return new Error(
              new BadDrawing("a Path's shape must be a recognized shape"),
            );
          }
        } else {
          let $3 = $2.tail;
          if ($3 instanceof $Empty) {
            return new Error(
              new BadDrawing("a Path's shape must be a recognized shape"),
            );
          } else if ($3.tail instanceof $Empty) {
            let $4 = $1.head;
            if ($4 instanceof VInt) {
              let $5 = $2.head;
              if ($5 instanceof VInt) {
                let $6 = $3.head;
                if ($6 instanceof VInt && v.tag === "Arc") {
                  let center = $.head;
                  let radius = $4[0];
                  let start_deg = $5[0];
                  let end_deg = $6[0];
                  return $result.try$(
                    to_point(center),
                    (c) => {
                      return new Ok(
                        new Arc(
                          c,
                          $int.to_float($int.absolute_value(radius)),
                          $int.to_float(start_deg),
                          $int.to_float(end_deg),
                        ),
                      );
                    },
                  );
                } else {
                  return new Error(
                    new BadDrawing("a Path's shape must be a recognized shape"),
                  );
                }
              } else {
                return new Error(
                  new BadDrawing("a Path's shape must be a recognized shape"),
                );
              }
            } else {
              return new Error(
                new BadDrawing("a Path's shape must be a recognized shape"),
              );
            }
          } else {
            return new Error(
              new BadDrawing("a Path's shape must be a recognized shape"),
            );
          }
        }
      }
    }
  } else {
    return new Error(
      new BadDrawing("a Path's shape must be a recognized shape"),
    );
  }
}

function to_path(v) {
  if (v instanceof VData) {
    let $ = v.fields;
    if ($ instanceof $Empty) {
      return new Error(new BadDrawing("some element is not a well-formed path"));
    } else {
      let $1 = $.tail;
      if ($1 instanceof $Empty) {
        return new Error(
          new BadDrawing("some element is not a well-formed path"),
        );
      } else {
        let $2 = $1.tail;
        if ($2 instanceof $Empty) {
          return new Error(
            new BadDrawing("some element is not a well-formed path"),
          );
        } else {
          let $3 = $2.tail;
          if ($3 instanceof $Empty) {
            return new Error(
              new BadDrawing("some element is not a well-formed path"),
            );
          } else if ($3.tail instanceof $Empty) {
            let $4 = $1.head;
            if ($4 instanceof VInt) {
              let $5 = $2.head;
              if ($5 instanceof VInt) {
                let $6 = $3.head;
                if ($6 instanceof VInt && v.tag === "Path") {
                  let shape = $.head;
                  let start = $4[0];
                  let end = $5[0];
                  let thickness = $6[0];
                  return $result.try$(
                    to_shape(shape),
                    (s) => {
                      return new Ok(
                        new Path(
                          s,
                          $int.to_float(start),
                          $int.to_float(end),
                          $int.to_float(thickness),
                        ),
                      );
                    },
                  );
                } else {
                  return new Error(
                    new BadDrawing("some element is not a well-formed path"),
                  );
                }
              } else {
                return new Error(
                  new BadDrawing("some element is not a well-formed path"),
                );
              }
            } else {
              return new Error(
                new BadDrawing("some element is not a well-formed path"),
              );
            }
          } else {
            return new Error(
              new BadDrawing("some element is not a well-formed path"),
            );
          }
        }
      }
    }
  } else {
    return new Error(new BadDrawing("some element is not a well-formed path"));
  }
}

export function try_draw(shape_slider, global) {
  let $ = $evaluator.run(
    "draw",
    listPrepend(new VInt(shape_slider), $List$Empty$const),
    global,
  );
  if ($ instanceof Ok) {
    let $1 = $[0];
    if ($1 instanceof VList) {
      let items = $1[0];
      let $2 = $list.length(items) > $limits.path_limit;
      if ($2) {
        return new Error(EvalError$PathLimit$const);
      } else {
        return $list.try_map(items, to_path);
      }
    } else {
      return new Error(new BadDrawing("return value of draw is not a list"));
    }
  } else {
    return $;
  }
}
