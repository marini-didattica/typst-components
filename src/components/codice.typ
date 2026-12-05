// Copy-resistant source code.
//
// `crypt-code` renders source exactly like `raw`, but inserts an invisible
// zero-width character after every visible character. Copying the code out of
// the PDF therefore produces text that no longer parses or runs, while the
// rendered page looks unchanged.
//
// This is a best-effort deterrent, not real protection: a student can still
// retype the code, OCR it, or strip the zero-width characters. It is meant for
// snippets shown to the class that are not supposed to be executed directly.

// Zero-width characters used as the invisible padding. They are all valid
// Unicode in every PDF viewer and are invisible in the rendered document.
#let zw-chars = (
  "\u{200B}", // zero width space
  "\u{200C}", // zero width non-joiner
  "\u{200D}", // zero width joiner
  "\u{FEFF}", // zero width no-break space
)

/// Render `code` as raw source with invisible characters between the glyphs.
///
/// - code: the source text. A `raw` element is also accepted; its `text`,
///   `lang` and `block` fields are reused automatically.
/// - lang: syntax-highlighting language. Defaults to `"python"` for plain
///   strings and to the element's own language for `raw` input.
/// - block: render a block (`true`) or inline raw. Defaults to `true` for
///   strings and to the element's own value for `raw` input.
#let crypt-code(code, lang: auto, block: auto) = {
  let is-raw = type(code) != str and code.func() == raw

  let testo = if is-raw { code.text } else { code }
  let lang = if lang != auto {
    lang
  } else if is-raw and code.lang != none {
    code.lang
  } else {
    "python"
  }
  let block = if block != auto {
    block
  } else if is-raw {
    code.block
  } else {
    true
  }

  show regex("."): it => {
    let idx = calc.rem(str.to-unicode(it.text), zw-chars.len())
    it + zw-chars.at(idx)
  }

  raw(testo, lang: lang, block: block)
}
