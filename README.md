# typst-components

Shared visual identity, reusable blocks and document templates for the Liceo
Russell Typst materials.

This package merges the former `typst-theme` and `typst-components`
repositories. The theme is no longer a separate dependency: colours, spacing,
labels, page setup and document templates all live here.

JSON-generated exams no longer ship a shared preamble. The descriptor can point
to an optional `preamble-file`; without it, the renderer goes straight from the
cover to the default delivery-instructions callout.

## What is exported

**Theme**

- `palette`, `palette-didattica` — exam and programme colour presets
- `font-mono`, `font-sans`
- `spazio`, `spazio-didattica` — vertical rhythm tokens
- `etichetta` — configurable uppercase/small-caps label
- `sezione-corrente` — running level-1 heading state
- `theme` — exam page/typography/heading show rule
- `tema-didattica` — programme page/typography show rule

**Exam components**

- `quesito`, `quesito2` — theory questions, exercises and snippets; `quesito2` also shows the answer file name
- `load-exam`, `render-exam` — load and render one set from a JSON exam descriptor
- `solo-nei-set` — render content only in some exam sets (see below)
- `load-correction`, `render-correction` — load and render a JSON correction descriptor
- `load-additional-grade`, `render-additional-grade` — load and render one individual grade from a class-level additional-grades file
- `load-stats`, `render-stats` — load a corrections folder and render per-set class statistics
- `istruzioni-consegna`, `risposta`, `risposta-nel-file`, `commento`, `nessuna-risposta`
- `griglia-punteggi`, `griglia-punteggi2`, `griglia-correzione`, `griglia-correzioni2`
- `cover`, `nota`, `template`, `esempi`
- `dislocazione` — classroom seating plan with automatic numbering
- `callout`, `checklist`, `consegna`
- `crypt-code` — code blocks with invisible characters that break copy-paste
- `stelle`, `righe-risposta`, `intestazione-correzione`

**Programme components**

- `programma-didattica` — full document template
- `copertina-programma` — cover page
- `quadro`, `sezione` — first-page framework table
- `modulo`, `sottosezione` — teaching modules

The old `domanda`, `esercizio`, `lettura`, `risposta-domanda`,
`risposta-esercizio` and `risposta-snippet` names remain as compatibility
wrappers.

## Layout

```text
typst-components/
├── examples/
│   └── programma.typ
├── src/
│   ├── lib.typ                 # umbrella entry point
│   ├── theme/
│   │   ├── palette.typ
│   │   ├── spacing.typ
│   │   ├── labels.typ
│   │   ├── esame.typ
│   │   ├── didattica.typ
│   │   └── lib.typ
│   ├── components/
│   │   ├── stelle.typ
│   │   ├── codice.typ
│   │   ├── righe-risposta.typ
│   │   ├── punteggi.typ
│   │   ├── blocchi.typ
│   │   ├── testata.typ
│   │   ├── quesito.typ
│   │   ├── risposta.typ
│   │   ├── riepilogo.typ
│   │   ├── nomi-file.typ
│   │   ├── dislocazione.typ
│   │   ├── compatibilita.typ
│   │   ├── copertina.typ
│   │   └── programma/
│   │       ├── copertina.typ
│   │       ├── quadro.typ
│   │       ├── modulo.typ
│   │       └── lib.typ
│   ├── documents/
│   │   ├── exam.typ
│   │   ├── correction.typ
│   │   ├── stats.typ
│   │   └── programma.typ
│   ├── exam.typ                # compatibility wrapper
│   ├── correction.typ          # compatibility wrapper
│   └── stats.typ               # compatibility wrapper
├── bin/
│   └── typst-stats             # command-line wrapper
└── typst.toml
```

## Usage: exam

The package must be available from the Typst root (as a sibling directory or a
git submodule):

```text
project/
└── typst-components/
```

```typ
#import "/typst-components/src/lib.typ": (
  theme, cover, quesito, griglia-punteggi,
)

#show: doc => theme(doc, footer-text: "Verifica di informatica")

#cover(
  title: "Simulazione verifica 1",
  descriptors: (("Durata", "80 minuti"),),
)

// The summary can be placed before the questions: it reads the final state.
#griglia-punteggi(titolo: "Riepilogo dei punteggi")

= Teoria (20 punti)

#quesito(
  category: "D",
  tag: "Domanda",
  title: [Le componenti di un computer],
  points: 7,
  righe: 6,
)[
  Descrivi le principali componenti di un personal computer.
]
```

`quesito` automatically numbers items per `category` (`D1`, `D2`, `E1`, …) and
registers each item in a document-global state. `griglia-punteggi()` reads that
state with `state.final()`, so it can be placed before the questions, after
them, or anywhere in between. It groups rows by the last level-1 heading.

### JSON descriptors

Use Typst's `path` constructor to resolve the descriptor relative to the
document that imports it:

```typ
#import "/typst-components/src/exam.typ": render-exam

#render-exam(path("prova-1.json"), "b")
```

Root-relative strings (starting with `/`) remain supported. Relative paths
inside the descriptor are resolved against the descriptor's directory.

The descriptor controls the conversion base with `laude-threshold`, which
defaults to the selected set's maximum score. Scores are mapped from
`0..laude-threshold`; scores above the threshold add “e lode”. The output range
of the conversion lives in the correction manifest, because it is a cohort-level
choice: see `grade-range-min`/`grade-range-max` below.

### Set-conditional content

An exercise can be included in several sets while some of its content only
applies to one. Use `solo-nei-set` from a part, preamble or category intro:

```typ
#import "/typst-components/src/lib.typ": solo-nei-set

#consegna[...]

#solo-nei-set("bes")[
  Testo che compare solo nella variante BES.
]

#solo-nei-set("bes", "recupero")[
  Testo che compare in entrambe le varianti.
]
```

The set name comes from `render-exam`, so no extra argument is needed. Outside
`render-exam` there is no current set and the body is never shown.

## Answer files

Each exercise can declare the name of the file where the answer must be
written:

```json
{
  "id": "E1",
  "file": "domande/E1.typ",
  "answer-file": "esercizio{ordinal}.py",
  "sets": ["a", "b"],
  "title": "Media degli elementi",
  "points": 12,
  "difficulty": 2
}
```

`answer-file` may contain these placeholders:

- `{ordinal}` — position of the exercise inside its category for the current set;
- `{id}` — exercise id from the descriptor (e.g. `E4`);
- `{category}` — category id (e.g. `E`);
- `{tag}` — lowercase badge label (e.g. `esercizio`);
- `{set}` — current exam variant (e.g. `b`).

`{ordinal}` depends on the set: an exercise excluded from a set does not consume
a number. If `answer-file` is omitted, the renderer falls back to the
conventional name derived from the badge tag and number. The answer file is
shown below the question header and in the `griglia-voti2` summary table.

## Seating plans

`dislocazione` renders a classroom seating table with automatic `temi_XX`
numbering. Correction manifests store the plan under the `dislocazione` key; use
`dislocazione-plan` to render the loaded manifest plan directly.

```typ
#import "/typst-components/src/lib.typ": (
  load-manifest, dislocazione, dislocazione-plan,
)

#let manifest = load-manifest("manifest.json")
#dislocazione-plan(manifest.dislocazione)
```

The component also accepts the rows directly. Each cell is a dictionary from
the manifest syntax: `kind: "student"` with a `name`, `kind: "empty"` for an
empty desk, or `kind: "space"` for an aisle/unusable spot.

```typ
#dislocazione(
  (
    (
      (kind: "student", name: "Battocletti Alessandro"),
      (kind: "student", name: "Bonetti Alessandra"),
      (kind: "empty"),
    ),
    (
      (kind: "student", name: "Dal Savio Daniele"),
      (kind: "space"),
      (kind: "student", name: "Filippi Renato"),
    ),
  ),
  columns: 3,
  absent: ("Battocletti Alessandro",),
)
```

- Legacy string cells are read as students and `none` as spaces.
- `absent` contains the raw student names that should get a dashed border.
- The cattedra spans the first two columns by default; pass `cattedra: none` to
  omit it or an integer to change the span.
- Names are uppercased and split on the last space. Use `"Dal Savio|Daniele"` to
  force the line break.
- Numbering is row-major, skips empty desks and spaces, and includes absent
  students by default. Pass `numbering: false` or `start:` to change that.

## Usage: programme

```typ
#import "/typst-components/src/lib.typ": (
  programma-didattica, modulo, quadro, sezione, sottosezione,
)

#show: programma-didattica.with(
  classe: "1D",
  docente: "Prof. Mattia Marini",
  anno-scolastico: "2026/27",
  ore-annue: 66,
)

#quadro[
  #sezione("COMPETENZE DA RAGGIUNGERE AL TERMINE DELL’ANNO SCOLASTICO")[
    - Saper analizzare un problema e formulare una soluzione algoritmica.
  ]
  #sezione("METODOLOGIE DIDATTICHE")[
    - Lezione frontale e dialogata.
  ]
]

#modulo("Modulo 1 – Introduzione all’informatica", ore: 5)[
  #sezione("CONOSCENZE E/O CONTENUTI")[
    - Concetto di algoritmo.
  ]
  #sezione("ABILITÀ E COMPETENZE")[
    - Riconoscere i principali componenti hardware.
  ]
]
```

`classe`, `docente`, `anno-scolastico` and `ore-annue` are required. The school
name, address and programme type have defaults; pass `istituto:`, `sede:` and
`indirizzo:` to override them.

`#sezione(...)` registers a row; `#quadro` and `#modulo` consume and clear the
registry after laying out their body. This keeps the source readable while
still producing a real table.

Compile from the project root with `--root .`:

```sh
typst compile --root . content/raw/public/prime/1d/programma.typ
```

## Spacing

The exam rhythm comes from `spazio`; the programme rhythm from
`spazio-didattica`. `quesito`, `risposta`, `griglia-punteggi()`,
`griglia-correzione()` and `griglia-correzioni2()` own the spacing around and
inside their own blocks, so documents should not insert manual `#v(...)`
between questions, answers or summaries.

## Copy-resistant code

Use `crypt-code` instead of a plain `raw` block for code that students should
read but not run. It renders the same code, but inserts an invisible zero-width
character after every visible character, so copying the text out of the PDF
produces source that no longer parses or runs.

````typ
#import "/typst-components/src/lib.typ": crypt-code

#crypt-code(
```python
l = [3, -1, 0, 7, -5, 12]
i = 0
while i < len(l):
    if l[i] > 0:
        print(l[i])
    i = i + 1
```
)
````

A plain string is also accepted; in that case the language defaults to Python
and the block is rendered as a block. Passing a `raw` element reuses its
`lang` and `block` fields automatically:

````typ
#crypt-code("print('ciao')")
#crypt-code("print('ciao')", block: false)
#crypt-code(```rust
fn main() {}
```)
````

The protection is a best-effort deterrent, not real security: retyping, OCR or
removing the invisible characters still recovers the code. The rendered page is
unaffected, and the technique works in every PDF viewer on macOS, Linux and
Windows. See `examples/crypt-code.typ` for a runnable example.

## Exam manifests

Every class exam folder contains a `manifest.json` next to `correzioni/` and
`risposte/`. It is the single source of truth for the test and the shared
correction defaults:

```json
{
  "$schema": "../../../misc/manifest.schema.json",
  "version": 1,
  "test": "1-prova-1a",
  "date": "2026-10-20",
  "publish": "on",
  "title": "Correzione — Simulazione 1"
}
```

`test` is a name under the tests root. A conventional test lives in
`<tests-root>/<name>/testo/<name>.json`; the default tests root is
`../../../tests`, relative to `admin/corrections/<class>/<cohort>/`, and can be
overridden with the optional `tests-root` field. `answer-folder` defaults to
`risposte` and is resolved relative to the manifest; the student slug is
appended automatically. `publish` accepts `"on"`, `"off"` and `"grade-only"`
(booleans are still accepted for backwards compatibility) and defaults to
`"off"`. With `"publish": "on"` the site build copies the student's answers into
`le-tue-risposte/` and generates `correzione.pdf` in a folder named by `name`
(default: the correction folder, e.g. `prova-1`) inside every present student's
private area; `"grade-only"` shows the grade in the student's private area but
uploads no folder or PDF. If that folder already exists the build fails, unless
`"force-publish": true` replaces its whole content. Present students are
inferred from the correction descriptors: a missing `correzioni/<student>.json`
means that student did not sit the exam, so the manifest does not need an
`absent` list. `title`, `subtitle` and `import-answers` are optional defaults.
The legacy `test-json` field still accepts an explicit path.

`count-in-stats` defaults to `true`; set it to `false` to keep the corrections
out of the class statistics. A single correction can override it.

`grade-range-min` and `grade-range-max` define the range the raw score is
compressed onto. They default to `3` and `10`, so scores are mapped from
`0..laude-threshold` onto `grade-range-min..grade-range-max`; scores above the
threshold add “e lode”. They shift the whole conversion scale.

`grade-hard-min` and `grade-hard-max` are hard bounds applied after that
conversion. A grade below `grade-hard-min` is raised to it, and a grade above
`grade-hard-max` is lowered to it. They do not shift the whole scale; leave them
out to keep the conversion unchanged. All four are cohort-wide and cannot be
overridden by a single correction.

`grade-rounding` sets the step used for the final “Il tuo voto” shown under the
correction header. It defaults to `0.5`, so `8.2` becomes `8`, `5.3` becomes
`5.5` and `5.8` becomes `6`.

## JSON-driven corrections

A correction descriptor now contains only student-specific data. Its class and
display name are derived from the file name, the folder path and
`content/students.json`. `test`, `answer-folder`, `date` and the other defaults
come from the class manifest.

```json
{
  "set": "a",
  "comment": "Buon lavoro, cura meglio i commenti al codice.",
  "exercises": {
    "E1": {
      "answer-file": "esercizio1.py",
      "score": 10,
      "comment": "Corretto."
    },
    "E2": null
  }
}
```

A single correction may override its final grade with `grade-override`, either
a number or `[number, reason]`:

```json
{
  "set": "default",
  "grade-override": [8, "Recupero orale"],
  "exercises": {
    "D1": { "answer-file": "domanda1.txt", "score": 7, "comment": "Corretta." }
  }
}
```

The reason is shown under the final grade in the correction PDF. The override is
applied after the manifest `grade-hard-min`/`grade-hard-max` bounds and wins over them.

A student who sat another section's test can override the manifest default:

```json
{
  "test": "1-prova-1b",
  "set": "default",
  "exercises": {
    "D1": { "answer-file": "domanda1.txt", "score": 7, "comment": "Corretta." }
  }
}
```

`set`, exercise IDs, maximum points, lode threshold and grade conversion then
come from the overridden test. Statistics group students by effective test, so
answers from different tests are never compared with each other.

- The students who sat the exam are exactly those with a file in
  `correzioni/`; the roster still supplies the complete class list and display
  names, so absentees need no separate list.
- Every exercise in the selected set must be present, either as an object or
  `null`. `null` renders the “Nessuna risposta consegnata.” placeholder with a
  score of 0.
- Non-null entries require `answer-file` and `score`.
- `date`, `title`, `subtitle`, `import-answers`, `publish` and
  `count-in-stats` can override the manifest defaults per correction. The
  per-correction `publish` accepts the same `on`/`off`/`grade-only` values.
- `grade-override` overrides the final grade per correction, after the manifest
  bounds; it accepts a number or `[number, reason]`.
- `grade-hard-min` and `grade-hard-max` are cohort-wide manifest settings, not per
  correction.
- `comment` at the descriptor top level adds a general Typst-markup note at the
  start of the correction PDF, rendered with `commento`.
- Each exercise `comment` is interpreted as Typst markup and rendered with
  `commento`.

An entry point only needs the descriptor path:

```typ
#import "/typst-components/src/correction.typ": render-correction

#render-correction("/content/raw/private/admin/corrections/2c/prova-1/correzioni/battocletti-alessandro.json")
```

`render-correction` renders the header, all answers and comments, and the final
score summary with the answer-file column. The header shows the automatic
“Voto convertito”; just below it, “Il tuo voto” shows the final grade rounded by
`grade-rounding`, followed by a footnote when the manifest bounds or a
correction `grade-override` changed it.

## Statistics

`render-stats` reads one class's `correzioni/` folder. The sibling
`manifest.json` supplies the test, while the roster supplies the complete class
list. The students who sat the exam are inferred from the correction files, and
the number of answer folders gives the participation count. Each set gets its
own independent statistics section; students who sat a
different test through a correction's `test` override are grouped under that
test instead. The per-student tables are sorted alphabetically by surname and
show the surname first, followed by the given names.

The site build generates the `misc/stats.typ` entry point for every cohort,
because Typst cannot list a directory. The generated file embeds the present
students and the answer-folder count:

```typ
#import "/typst-components/src/lib.typ": render-stats

#render-stats(
  path("../correzioni"),
  present: ("battocletti-alessandro", "bonetti-alessandra"),
  answer-count: 20,
)
```

Calling `render-stats` without `present` assumes the whole roster sat the exam;
pass the real list whenever some students are missing.

Corrections with `"count-in-stats": false` (in the manifest or in the single
correction) are still rendered but excluded from every statistic; the PDF lists
them separately as “Esclusi dalle statistiche”.

The command-line wrapper only needs the corrections folder:

```sh
typst-components/bin/typst-stats \
  materiale/content/raw/private/admin/corrections/2c/prova-1/correzioni
```

The output defaults to the class exam's `misc/stats.pdf`; use `--out` to
override it and `--root` if the Typst project root cannot be found
automatically.

Charts use [`@preview/cetz:0.5.0`](https://typst.app/universe/package/cetz).

## Manual correction components

`risposta` has the same fields as `quesito`, plus `score` (points awarded):

```typ
#import "/typst-components/src/lib.typ": (
  theme, intestazione-correzione, risposta, commento, griglia-correzione,
)

#intestazione-correzione(
  "Mario Rossi",
  title: "Correzione — Simulazione 1",
  subtitle: "Classe 1D",
)

= Teoria (20 punti)

#risposta(
  category: "D",
  tag: "Domanda",
  title: [Le componenti di un computer],
  points: 7,
  score: 6,
)[
  La risposta dello studente.
]
#commento[Corretto, ma manca una componente.]

= Riepilogo dei punteggi

#griglia-correzione()
```

If an answer is missing, pass `none` as the first positional argument (for
example `#risposta(none, category: "D", ..., points: 7, score: 0)`); the
component shows a dotted placeholder.

`intestazione-correzione` computes the total and the maximum from all `risposta`
calls with `state.final()`, so the score at the top of the page matches
`griglia-correzione()`. Pass `totale:` or `massimo:` explicitly only to override
the computed values.

`griglia-correzione()` shows awarded/max for every item, the total and the grade
in tenths. Like `griglia-punteggi()`, it reads the final registry, so it can be
placed before the answers or at the end. By default the first 100 points map to
10/10 and the remaining 10 points count as lode; pass `base:` to change the
threshold.

## Migration from typst-theme

Documents that used to import two packages now import one:

```typ
// before
#import "/typst-theme/src/lib.typ": theme
#import "/typst-components/src/lib.typ": cover, quesito

// after
#import "/typst-components/src/lib.typ": theme, cover, quesito
```

The former shared preamble path no longer exists. A JSON exam descriptor can
still add exam-specific content after the cover:

```json
{
  "preamble-file": "preamble.typ"
}
```

The path is relative to the descriptor's directory (or root-relative when it
starts with `/`). The referenced Typst file is included after the cover and
before the automatic delivery-instructions callout. If the key is omitted, no
preamble is included.

## Development

Compile the runnable programme example from the package root:

```sh
typst compile --root . examples/programma.typ /tmp/programma.pdf
```

The `materiale` repository consumes this package as a git submodule; `misc` is
legacy.
