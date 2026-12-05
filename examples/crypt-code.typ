// Copy-resistant code blocks. Compile from the package root:
//
//   typst compile --root . examples/crypt-code.typ /tmp/crypt-code.pdf
//
// Copy some code from the generated PDF into a text editor: the visible
// characters are intact, but invisible zero-width characters have been
// inserted, so the pasted text is no longer valid source.

#import "../src/lib.typ": theme, crypt-code

#show: doc => theme(doc, footer-text: "Esempio: crypt-code")

= Codice non eseguibile

Il codice qui sotto è identico a un normale blocco `raw`, ma copiarlo dal PDF
produce testo non eseguibile. La pagina stampata non cambia.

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

== Forma compatta

`crypt-code` accetta anche una stringa: in quel caso la lingua predefinita è
Python.

#crypt-code("print('ciao')")

== Altre lingue

Passando un blocco `raw` la lingua viene rilevata dal blocco stesso.

#crypt-code(
```rust
fn main() {
    println!("ciao");
}
```
)

== Codice inline

#crypt-code("print('ciao')", block: false) resta sulla stessa riga.
