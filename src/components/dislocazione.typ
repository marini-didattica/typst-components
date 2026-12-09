// Seating-plan table for exams.

#import "../theme/palette.typ": font-sans

#let dislocazione-ink = rgb("#0f172a")
#let dislocazione-grid = rgb("#cbd5e1")
#let dislocazione-cell = luma(200)
#let dislocazione-absent = rgb("#94a3b8")

#let dislocazione-number(n) = if n < 10 { "0" + str(n) } else { str(n) }

#let dislocazione-name(value, font) = {
  let parts = if value.contains("|") {
    value.split("|")
  } else {
    let words = value.split(" ")
    if words.len() <= 1 {
      (value,)
    } else {
      (words.slice(0, -1).join(" "), words.last())
    }
  }

  let lines = parts.map(part => upper(part.trim()))
  text(font: font)[#lines.join(linebreak())]
}

#let dislocazione-empty = table.cell(
  fill: none,
  stroke: none,
)[]

#let dislocazione-empty-station = table.cell(
  fill: none,
  stroke: dislocazione-cell,
  inset: 8pt,
)[]

// The manifest stores cells as dictionaries with a `kind`; strings and none are
// kept as a compatibility layer for older descriptors and hand-written plans.
#let dislocazione-cell-kind(value) = {
  if value == none {
    "space"
  } else if type(value) == str {
    "student"
  } else if type(value) == dictionary {
    let kind = value.at("kind", default: none)
    if kind != "student" and kind != "empty" and kind != "space" {
      panic("dislocazione: cell kind must be student, empty or space")
    }
    kind
  } else {
    panic("dislocazione: cells must be dictionaries, strings or none")
  }
}

#let dislocazione-cell-name(value) = {
  if value == none {
    none
  } else if type(value) == str {
    value
  } else if type(value) == dictionary {
    value.at("name", default: none)
  } else {
    none
  }
}

/// Render a classroom seating plan from a normalized manifest plan.
///
/// The plan is the object returned by `load-manifest(...).dislocazione`.
/// Render a classroom seating plan.
///
/// `rows` is an array of rows. Each cell is a dictionary from the manifest
/// syntax (`kind: "student"` + `name`, `kind: "empty"` or `kind: "space"`).
/// Legacy string (student) and `none` (space) cells are also accepted.
///
/// `absent` is a list of student names; those cells get a dashed border.
///
/// `cattedra` is the number of columns spanned by the top-left desk; pass
/// `none` to omit it. Numbering is automatic, row-major, and includes absent
/// students.
#let dislocazione(
  rows,
  absent: (),
  columns: auto,
  cattedra: 2,
  numbering: true,
  start: 1,
  font: font-sans,
) = {
  if type(rows) != array {
    panic("dislocazione: rows must be an array")
  }
  if type(absent) != array {
    panic("dislocazione: absent must be an array")
  }
  if cattedra != none and type(cattedra) != int {
    panic("dislocazione: cattedra must be an integer or none")
  }

  let widths = rows.map(row => {
    if type(row) != array {
      panic("dislocazione: every row must be an array")
    }
    row.len()
  })
  let inferred = widths.fold(0, (acc, width) => calc.max(acc, width))
  let column-count = if columns == auto { inferred } else { columns }

  if type(column-count) != int or column-count <= 0 {
    panic("dislocazione: columns must be a positive integer")
  }
  for row in rows {
    if row.len() > column-count {
      panic(
        "dislocazione: a row has more than "
          + str(column-count)
          + " cells",
      )
    }
  }

  for name in absent {
    if type(name) != str {
      panic("dislocazione: absent must contain only strings")
    }
    let found = false
    for row in rows {
      for cell in row {
        if dislocazione-cell-name(cell) == name {
          found = true
        }
      }
    }
    if not found {
      panic("dislocazione: absent student not found: " + name)
    }
  }

  let cells = ()
  let n = start

  if cattedra != none and cattedra > 0 {
    let span = calc.min(cattedra, column-count)
    cells.push(table.cell(
      colspan: span,
      fill: dislocazione-ink,
      inset: 8pt,
    )[#text(font: font, fill: white, size: 15pt)[CATTEDRA]])
    for _ in range(column-count - span) {
      cells.push(dislocazione-empty)
    }
  }

  for row in rows {
    for i in range(column-count) {
      let value = if i < row.len() { row.at(i) } else { none }
      let kind = dislocazione-cell-kind(value)

      if kind == "space" {
        cells.push(dislocazione-empty)
      } else if kind == "empty" {
        cells.push(dislocazione-empty-station)
      } else {
        let name = dislocazione-cell-name(value)
        if type(name) != str or name.len() == 0 {
          panic("dislocazione: student cells need a non-empty name")
        }
        let is-absent = name in absent
        cells.push(table.cell(
          stroke: if is-absent {
            (
              paint: dislocazione-absent,
              thickness: 1pt,
              dash: (4pt, 3pt),
            )
          } else {
            dislocazione-cell
          },
          inset: 8pt,
          stack(
            spacing: 8pt,
            dislocazione-name(name, font),
            if numbering {
              text(font: font, size: 8pt)[
                temi\_#dislocazione-number(n)
              ]
            },
          ),
        ))
        n = n + 1
      }
    }
  }

  align(center + horizon, table(
    columns: column-count,
    align: center + horizon,
    stroke: dislocazione-grid,
    column-gutter: 10pt,
    row-gutter: 10pt,
    ..cells,
  ))
}

/// Render a classroom seating plan from a normalized manifest plan.
///
/// The plan is the object returned by `load-manifest(...).dislocazione`.
#let dislocazione-plan(
  plan,
  cattedra: 2,
  numbering: true,
  start: 1,
  font: font-sans,
) = {
  if type(plan) != dictionary {
    panic("dislocazione-plan: plan must be a dictionary")
  }
  dislocazione(
    plan.rows,
    absent: plan.at("absent", default: ()),
    columns: plan.at("columns", default: auto),
    cattedra: cattedra,
    numbering: numbering,
    start: start,
    font: font,
  )
}
