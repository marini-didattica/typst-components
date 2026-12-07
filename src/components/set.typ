// Set-conditional content for exam parts.

#import "../theme/labels.typ": set-corrente

/// Render `body` only when the current exam set is one of `sets`.
///
/// Use it inside exam parts, preambles or category intros. Outside
/// `render-exam` there is no current set, so the body is never shown.
///
/// ```typst
/// #solo-nei-set("bes")[Solo per la variante BES.]
/// #solo-nei-set("bes", "recupero")[Per BES e recupero.]
/// ```
#let solo-nei-set(..args) = {
  let values = args.pos()
  if values.len() < 2 {
    panic(
      "solo-nei-set: specifica almeno un set, ad esempio #solo-nei-set(\"bes\")[...]",
    )
  }

  let body = values.last()
  let sets = values.slice(0, -1)
  for set-name in sets {
    if type(set-name) != str {
      panic(
        "solo-nei-set: i set devono essere stringhe, trovato " + repr(set-name),
      )
    }
  }

  context {
    if set-corrente.get() in sets { body }
  }
}
