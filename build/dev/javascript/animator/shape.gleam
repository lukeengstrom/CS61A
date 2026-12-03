//// The drawing Path types produced by the evaluator and rendered by the
//// animator.
////
//// The canvas maps a 1000-wide box centred on the origin onto its full size, and
//// x, y, and thickness are all in those units.

/// A point in world coordinates.
pub type Point {
  Point(x: Float, y: Float)
}

pub type Shape {
  Line(start: Point, end: Point)
  Circle(center: Point, radius: Float)
  Arc(center: Point, radius: Float, start_deg: Float, end_deg: Float)
  Polygon(points: List(Point))
  ColorShape(shape: Shape, color: String)
}

pub type Path {
  Path(shape: Shape, start: Float, end: Float, thickness: Float)
}
