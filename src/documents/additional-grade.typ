// JSON-driven individual grades without a test correction.

#import "exam.typ": parent-path, path-string
#import "manifest.typ": (
  file-name,
  load-roster,
  publish-state,
  roster-entry,
  student-name-from-entry,
)
#import "../components/lib.typ": fmt-voto, titolo-griglia
#import "../theme/esame.typ": theme
#import "../theme/labels.typ": etichetta
#import "../theme/palette.typ": palette
#import "../theme/spacing.typ": spazio

/// Default roster path, resolved from the Typst root.
#let default-students-json = "/content/students.json"

/// Load one individual grade from a class-level additional-grades file.
///
/// The file stem is the grade type (e.g. `voto-interrogazione`). Each student
/// key maps to an array of grades; `index` selects one of them.
#let load-additional-grade(
  grade-path,
  student,
  index: 0,
  students-json: default-students-json,
) = {
  if type(grade-path) == str and not grade-path.starts-with("/") {
    panic("additional-grade: json-path must start with '/': " + grade-path)
  }
  if type(student) != str or student.len() == 0 {
    panic("additional-grade: student must be a non-empty string")
  }
  if type(index) != int or index < 0 {
    panic("additional-grade: index must be a non-negative integer")
  }

  let descriptor = json(grade-path)
  let fail(message) = panic("additional-grade: " + message)
  let is-dict(value) = type(value) == dictionary
  let is-array(value) = type(value) == array
  let has-key(dict, key) = dict.keys().contains(key)

  if not is-dict(descriptor) {
    fail("il descrittore deve essere un oggetto JSON")
  }

  let required-string(key) = {
    if not has-key(descriptor, key) {
      fail("manca \"" + key + "\"")
    }
    let value = descriptor.at(key)
    if type(value) != str or value.len() == 0 {
      fail("\"" + key + "\" deve essere una stringa non vuota")
    }
    value
  }
  let optional-number(key) = {
    if not has-key(descriptor, key) {
      return none
    }
    let value = descriptor.at(key)
    if type(value) != int and type(value) != float {
      fail("\"" + key + "\" deve essere un numero")
    }
    value
  }
  let optional-bool(key, default) = {
    if not has-key(descriptor, key) {
      return default
    }
    let value = descriptor.at(key)
    if type(value) != bool {
      fail("\"" + key + "\" deve essere un booleano")
    }
    value
  }

  let date = required-string("date")
  let title = required-string("title")
  let publish = if has-key(descriptor, "publish") {
    publish-state(descriptor.at("publish"), "\"publish\"")
  } else {
    "on"
  }
  let count-in-stats = optional-bool("count-in-stats", true)
  let grade-hard-min = optional-number("grade-hard-min")
  let grade-hard-max = optional-number("grade-hard-max")
  if grade-hard-min != none and grade-hard-max != none and grade-hard-min > grade-hard-max {
    fail("\"grade-hard-min\" non può superare \"grade-hard-max\"")
  }

  let entries = descriptor.at(student, default: none)
  if not is-array(entries) {
    fail("lo studente \"" + student + "\" non ha un array di voti")
  }
  if index >= entries.len() {
    fail("indice " + str(index) + " fuori intervallo per \"" + student + "\"")
  }

  let entry = entries.at(index)
  if not is-dict(entry) {
    fail("il voto " + str(index + 1) + " di \"" + student + "\" non è un oggetto")
  }

  if has-key(entry, "publish") {
    publish = publish-state(
      entry.at("publish"),
      "il voto " + str(index + 1) + " di \"" + student + "\".publish",
    )
  }

  let allowed-entry-keys = ("date", "publish", "count-in-stats", "grade", "comment")
  for key in entry.keys() {
    if not (key in allowed-entry-keys) {
      fail("il voto " + str(index + 1) + " contiene la chiave sconosciuta \"" + key + "\"")
    }
  }

  if not has-key(entry, "grade") {
    fail("il voto " + str(index + 1) + " manca \"grade\"")
  }
  let raw-grade = entry.at("grade")
  if type(raw-grade) != int and type(raw-grade) != float {
    fail("il voto " + str(index + 1) + ".grade deve essere un numero")
  }
  let grade = raw-grade
  if grade-hard-min != none {
    grade = calc.max(grade, grade-hard-min)
  }
  if grade-hard-max != none {
    grade = calc.min(grade, grade-hard-max)
  }

  let entry-date = date
  if has-key(entry, "date") {
    let value = entry.at("date")
    if type(value) != str or value.len() == 0 {
      fail("il voto " + str(index + 1) + ".date deve essere una stringa non vuota")
    }
    entry-date = value
  }

  let comment = none
  if has-key(entry, "comment") {
    let value = entry.at("comment")
    if type(value) != str {
      fail("il voto " + str(index + 1) + ".comment deve essere una stringa")
    }
    comment = if value.trim().len() == 0 { none } else { value }
  }

  let base-dir = parent-path(path-string(grade-path))
  let class-name = file-name(base-dir)
  let roster = load-roster(students-json)
  let roster-entry-value = roster-entry(roster, class-name, student)
  let student-name = student-name-from-entry(roster-entry-value, student)

  (
    path: path-string(grade-path),
    class: class-name,
    student: student,
    student-name: student-name,
    title: title,
    date: entry-date,
    grade: grade,
    comment: comment,
    publish: publish,
    count-in-stats: count-in-stats,
  )
}

/// Render the PDF for one individual grade.
///
/// A grade without a comment must not be compiled: the build only calls this
/// renderer for grades that have a comment.
#let render-additional-grade(
  grade-path,
  student,
  index: 0,
  students-json: default-students-json,
) = {
  let grade = load-additional-grade(
    grade-path,
    student,
    index: index,
    students-json: students-json,
  )
  if grade.comment == none {
    panic("additional-grade: nessun commento, il PDF non deve essere generato")
  }

  set document(title: grade.title, author: "Marini Mattia")
  show: doc => theme(doc, footer-text: grade.title)

  block(
    width: 100%,
    fill: palette.tint,
    stroke: (left: 2.6pt + palette.accent),
    radius: (top-right: 3pt, bottom-right: 3pt),
    inset: (x: 12pt, y: 10pt),
    below: spazio.lg,
  )[
    #grid(
      columns: (1fr, auto),
      column-gutter: 14pt,
      align: horizon,
      stack(
        dir: ttb,
        spacing: spazio.lg,
        etichetta(grade.title),
        text(size: 18pt, weight: 800, fill: palette.ink)[#grade.student-name],
        text(size: 9.5pt, fill: luma(110))[#grade.date],
      ),
      align(right)[
        #stack(
          dir: ttb,
          spacing: spazio.lg,
          etichetta("Voto"),
          text(size: 26pt, weight: 800, fill: palette.accent-dark)[
            #fmt-voto(grade.grade) / 10
          ],
        )
      ],
    )
  ]

  titolo-griglia("Commento")
  eval(grade.comment, mode: "markup")
}
