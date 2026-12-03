//// The drawings that a browser with no saved library starts with: each one's
//// name and source.

pub const all = [
  #(
    "fan",
    "fn draw(shape_slider: Int) -> List(Path) {
  fan(30, Point(-200, -200))
}

fn fan(n: Int, start: Point) -> List(Path) {
  case n > 0 {
    True -> [Path(Line(start, Point(n * 10, 200)), 0, 30, 3), ..fan(n - 1, start)]
    False -> []
  }
}
",
  ),
  #(
    "square_spiral",
    "fn draw(shape_slider: Int) -> List(Path) {
  let turns = 20 + shape_slider / 4
  spiral(Point(0, 0), Point(1, 0), 0, turns)
}

fn spiral(p: Point, d: Point, i: Int, n: Int) -> List(Path) {
  case i == n {
    True -> []
    False -> {
      let len = { i / 2 + 1 } * 24
      let q = Point(p.x + d.x * len, p.y + d.y * len)
      [
        Path(Line(p, q), i * 3, i * 3 + 3, 3),
        ..spiral(q, Point(0 - d.y, d.x), i + 1, n)
      ]
    }
  }
}
",
  ),
  #(
    "string_art",
    "fn draw(shape_slider: Int) -> List(Path) {
  let n = 8 + shape_slider / 10
  list.flatten([
    quadrant(1, 1, n, 0),
    quadrant(-1, 1, n, n + 1),
    quadrant(-1, -1, n, { n + 1 } * 2),
    quadrant(1, -1, n, { n + 1 } * 3),
  ])
}

fn quadrant(sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  strings(0, sx, sy, n, base)
}

fn strings(i: Int, sx: Int, sy: Int, n: Int, base: Int) -> List(Path) {
  case i > n {
    True -> []
    False -> {
      let a = Point(sx * 420 * i / n, 0)
      let b = Point(0, sy * 420 * { n - i } / n)
      let t = { base + i } * 2
      [Path(Line(a, b), t, t + 8, 2), ..strings(i + 1, sx, sy, n, base)]
    }
  }
}
",
  ),
  #(
    "tree",
    "fn draw(shape_slider: Int) -> List(Path) {
  let depth = 4 + shape_slider / 20
  branch(Point(0, 420), Point(0, -220), 0, depth)
}

fn branch(p: Point, d: Point, level: Int, depth: Int) -> List(Path) {
  case level == depth {
    True -> []
    False -> {
      let q = Point(p.x + d.x, p.y + d.y)
      let left = Point({ d.x - d.y } / 2, { d.y + d.x } / 2)
      let right = Point({ d.x + d.y } / 2, { d.y - d.x } / 2)
      [
        Path(Line(p, q), level * 4, level * 4 + 4, depth - level),
        ..list.append(
          branch(q, left, level + 1, depth),
          branch(q, right, level + 1, depth),
        )
      ]
    }
  }
}
",
  ),
  #(
    "kaleidoscope",
    "fn draw(shape_slider: Int) -> List(Path) {
  let petals = 12 + shape_slider / 5
  list.flatten([
    rings(0, petals),
    [
      Path(
        ColorShape(Polygon(star_points(0, 10, 180, 75)), HSL(45, 90, 65)),
        0,
        40,
        3,
      ),
    ],
  ])
}

fn rings(i: Int, n: Int) -> List(Path) {
  case i >= n {
    True -> []
    False -> {
      let deg = i * 360 / n
      let c = polar(Point(0, 0), 220, deg)
      let color = HSL(deg, 80, 60)
      [
        Path(ColorShape(Circle(c, 90), color), i * 2, i * 2 + 12, 2),
        Path(ColorShape(Arc(Point(0, 0), 340, deg, deg + 45), color), i * 2, i * 2 + 15, 4),
        ..rings(i + 1, n)
      ]
    }
  }
}

fn star_points(i: Int, n: Int, r_out: Int, r_in: Int) -> List(Point) {
  case i >= n {
    True -> []
    False -> {
      let r = case i % 2 == 0 {
        True -> r_out
        False -> r_in
      }
      [polar(Point(0, 0), r, i * 360 / n), ..star_points(i + 1, n, r_out, r_in)]
    }
  }
}
",
  ),
]