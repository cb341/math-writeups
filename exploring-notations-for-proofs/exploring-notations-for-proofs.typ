#let abstract = "An elementary distributivity law in set theory provides a common example for several proof presentations. These exploratory notes examine how different notations express the same argument, with particular attention to assumptions, case distinctions, and inference steps."
#set document(title: "Exploring notations for proofs", author: ("Dani Bengl", "Codex GPT-6.1 Sol"), description: abstract)
#let body-size = 11pt
#let small-size = 9pt
#let doc-title = [Exploring notations for proofs]

// One text block for the whole document: 156 mm x 239 mm.
#set page(
  paper: "a4",
  margin: (x: 27mm, top: 30mm, bottom: 28mm),
  header-ascent: 9mm,
  footer-descent: 11mm,
  header: context {
    let page = here().page()
    if page == 1 { return }
    let current = query(heading.where(level: 1)).filter(h => h.location().page() <= page)
    set text(size: small-size)
    block(width: 100%, stroke: (bottom: 0.4pt), inset: (bottom: 4pt))[
      #emph(doc-title) #h(1fr) #if current.len() > 0 { current.last().body }
    ]
  },
  footer: context align(center, text(size: 10pt, counter(page).display("1"))),
)
#set text(font: "New Computer Modern", size: body-size, lang: "en")
#set par(leading: 0.62em, spacing: 1.05em, justify: true)
#set block(spacing: 1.05em)
#set footnote.entry(gap: 0.6em)
#show footnote.entry: set text(size: small-size)
#show link: set text(fill: black)
// Keep short inline formulas in one piece.
#show math.equation.where(block: false): it => box(it)
#show heading: it => block(above: 0pt, below: 14pt, sticky: true,
  text(size: 15pt, weight: "bold", it.body))
#show heading.where(level: 2): it => block(above: 26pt, below: 12pt, sticky: true,
  text(size: 12pt, weight: "bold", it.body))
#show raw.where(block: true): it => block(
  width: 100%, stroke: (y: 0.5pt), inset: (x: 4pt, y: 9pt),
  { set par(justify: false); it })

#let nav-heading(title, prefix: none, level: 1) = heading(
  level: level, numbering: none, outlined: true, bookmarked: true,
  if prefix == none { title } else { [#prefix #h(4pt)#title] })
#show regex("\\b(?:D[1-9][0-9]*|R[1-9][0-9]*[ab]?)\\b"): it => link(label(it.text), it)
#show regex("\\bAS\\b"): it => link(<D14>, it)

#let definition(id, body) = block(above: 9pt, below: 9pt)[
  #metadata(id) #label(id)
  #grid(columns: (9mm, 1fr), column-gutter: 3mm, strong(id), body)
]
// Block-level math reserves the full height of a fraction.
#let inference(formula) = math.equation(block: true, formula.body)
// Formula left, justification right, both on one baseline; proof marks get their own column.
#let state(formula, reason, mark: none) = block(width: 100%, breakable: false)[
  #math.equation(block: false, formula.body)#h(1fr)#box(text(size: small-size, reason))#box(width: 5mm, align(right, mark))
]
#let branch(mark, body) = block(width: 100%, inset: (left: 4mm),
  grid(columns: (5mm, 1fr), column-gutter: 2mm, mark, body))
#let case-label(body) = block(above: 16pt, below: 9pt, sticky: true, body)

#let proof-title(name, prefix: none) = [
  #nav-heading(name, prefix: prefix)
  #block(width: 100%, above: 14pt, below: 18pt,
    align(center, $⊢ A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)$))
]

#metadata("Cover") <cover-page>
#v(12mm)
#align(center)[
  #text(size: 22pt, weight: "bold", doc-title)
  #v(2mm)
  #text(size: 13pt)[An elementary proof in set theory]
  #v(4mm)
  #text(size: 12pt)[Dani Bengl#footnote[Codex (GPT-6.1 Sol) assisted with drafting and revising the text, formatting the proof presentations and their comparison, creating the diagrams, and typesetting the document in Typst. It also supplied the Lean definitions of sets, intersection and union, together with the infix notation. Dani Bengl developed and compared the proof presentations with assistance from Codex, wrote the Lean proof, checked the proofs, and made the final editorial decisions.]]
  #v(3mm, weak: true)
  December 2026
]
#v(11mm, weak: true)
#pad(x: 12mm)[
  #align(center, strong[Abstract])
  #abstract

  Inspired by Philip Ording’s #emph[99 Variations on a Proof]~#link(<inspiration-reference>)[\[4\]].

  *Keywords:* Sequent calculus, formal proof systems, natural deduction, elementary set theory, Lean.
]
#v(10mm, weak: true)
#align(center, text(size: 15pt)[$A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)$])
#v(10mm, weak: true)
#let toc-entry(number, target, title) = (
  number,
  link(target)[#title #box(width: 1fr, inset: (left: 3pt), repeat(gap: 3pt)[.])],
  link(target, context counter(page).at(target).first()),
)
#pad(x: 12mm)[
  #align(center, strong[Proof presentations])
  #v(4mm, weak: true)
  #grid(
    columns: (9mm, 1fr, 7mm), column-gutter: (2mm, 1mm), row-gutter: 8pt,
    align: (right, left, right),
    ..toc-entry([I.], <sketch-page>, [Proof sketch]),
    ..toc-entry([II.], <prose-page>, [Compact and supercompact prose]),
    ..toc-entry([III.], <venn-page>, [Venn diagram]),
    ..toc-entry([IV.], <hybrid-page>, [Venn / formula hybrid]),
    ..toc-entry([V.], <term-page>, [Equivalence chain]),
    ..toc-entry([VI.], <sequent-page>, [Sequent proof states]),
    ..toc-entry([VII.], <gentzen-formula-page>, [Gentzen proof trees]),
    ..toc-entry([VIII.], <fitch-page>, [Fitch notation and prose]),
    ..toc-entry([IX.], <tactic-page>, [Tactic mode]),
    ..toc-entry([X.], <lean-page>, [Lean proof (core library)]),
  )
]
#pagebreak()

#metadata("Definitions and rules") <definitions-page>
#proof-title([Definitions and rules], prefix: [1.])

#definition("D1", [The turnstile $⊢$ reads “proves”: $Γ ⊢ φ$ says that $φ$ is derivable from context $Γ$. In fully displayed sequents, $⊢ φ$ has no undischarged assumptions. In the rule table, further context is implicit, shared by premises, and may be unused.])
#definition("D2", [$□$ marks a completed subgoal. $■$ marks the completed full goal.])
#definition("D3", [$S ⊆ T ⇔ ∀ x (x ∈ S → x ∈ T)$])
#definition("D4", [$S ⊇ T ⇔ T ⊆ S$])
#definition("D5", [$x ∈ S ∩ T ⇔ (x ∈ S ∧ x ∈ T)$])
#definition("D6", [$x ∈ S ∪ T ⇔ (x ∈ S ∨ x ∈ T)$])
#definition("D7", [$φ → ψ$ is implication; $φ ↔ ψ$ abbreviates $(φ → ψ) ∧ (ψ → φ)$. The metanotation $φ ⇔ ψ$ says that the formulas are interchangeable. Definitions D3–D6 may be unfolded or folded anywhere in a formula.])

#pagebreak()
#[
#block[
#set text(size: 9.5pt)
#set par(justify: false, leading: 0.5em)
#table(
  columns: (53mm, 1fr, 47mm),
  inset: (x: 3pt, y: 4.5pt),
  align: (left + horizon, center + horizon, left + horizon),
  stroke: none,
  table.hline(stroke: 0.9pt),
  table.header([*Rule*], [*Inference*], [*Condition or choice*]),
  table.hline(stroke: 0.5pt),
  [#metadata("R1") <R1>*R1. Identity*], inference($frac("", ⊢ φ)$), [$φ$ is available in the context.],
  [#metadata("R2") <R2>*R2. Set equality*], inference($frac(⊢ S ⊆ T quad ⊢ S ⊇ T, ⊢ S = T)$), [Derived from R9; see below.],
  [#metadata("R3") <R3>*R3. Subset introduction*], inference($frac(x ∈ S ⊢ x ∈ T, ⊢ S ⊆ T)$), [Derived: R11, R10, D3. $x$ is fresh for the context, $S$, $T$.],
  [#metadata("R4") <R4>*R4. Conjunction in context*], inference($frac(φ\, ψ ⊢ χ, φ ∧ ψ ⊢ χ)$), [Replace the conjunction assumption by both components.],
  [#metadata("R5") <R5>*R5. Conjunction in goal*], inference($frac(⊢ φ quad ⊢ ψ, ⊢ φ ∧ ψ)$), [Prove both components.],
  [#metadata("R6") <R6>*R6. Disjunction in context*], inference($frac(φ ⊢ χ quad ψ ⊢ χ, φ ∨ ψ ⊢ χ)$), [①#h(0.2em) assumes $φ$, #h(0.2em)②#h(0.2em) assumes $ψ$. Both prove $χ$.],
  [#metadata("R7a") <R7a>*R7a. Disjunction in goal*], inference($frac(⊢ φ, ⊢ φ ∨ ψ)$), [Prove the left disjunct $φ$.],
  [#metadata("R7b") <R7b>*R7b. Disjunction in goal*], inference($frac(⊢ ψ, ⊢ φ ∨ ψ)$), [Prove the right disjunct $ψ$.],
  [#metadata("R8") <R8>*R8. Propositional distributivity*], inference($φ ∧ (ψ ∨ χ) ⇔ (φ ∧ ψ) ∨ (φ ∧ χ)$), [Derived from R5–R7b, R11, R13 by cases.],
  [#metadata("R9") <R9>*R9. Set extensionality*], inference($frac(⊢ ∀ x (x ∈ S ↔ x ∈ T), ⊢ S = T)$), [Primitive set-extensionality rule; the set-theoretic axiom used here.],
  [#metadata("R10") <R10>*R10. Universal introduction*], inference($frac(⊢ φ(x), ⊢ ∀ x φ(x))$), [$x$ is free in no undischarged assumption.],
  [#metadata("R11") <R11>*R11. Implication introduction*], inference($frac(φ ⊢ ψ, ⊢ φ → ψ)$), [Discharge the indicated $φ$ assumptions.],
  [#metadata("R12") <R12>*R12. Universal elimination*], inference($frac(⊢ ∀ x φ(x), ⊢ φ(t))$), [$t$ is free for $x$ in $φ$.],
  [#metadata("R13") <R13>*R13. Conjunction elimination*], inference($frac(⊢ φ ∧ ψ, ⊢ φ) quad frac(⊢ φ ∧ ψ, ⊢ ψ)$), [Select the first or second conjunct.],
  [#metadata("R14") <R14>*R14. Implication elimination*], inference($frac(⊢ φ → ψ quad ⊢ φ, ⊢ ψ)$), [Apply the implication.],
  table.hline(stroke: 0.9pt),
)
]

#v(4pt)
For R2, unfold both inclusions (D3, D4). Instantiate at arbitrary $x$ (R12), apply each implication (R14), discharge its membership assumption (R11), combine the implications (D7, R5), generalize $x$ (R10), and apply R9.

This is a rule toolkit for these proofs, with both sequent and natural-deduction presentations. R9 assumes set extensionality; R2, R3 and R8 are derived. Read inferences upward for proof search. Background: #link(<lit-1>)[\[1\]], #link(<lit-2>)[\[2\]].
]

#pagebreak()
#[
#metadata("Proof sketch") <sketch-page>
#proof-title([Proof sketch], prefix: [I.])
The givens/goals strategy follows Velleman’s #emph[How to Prove It] (HTPI)~#link(<lit-7>)[\[7\]].
#definition("D8", [Indented branches #h(0.2em)①#h(0.2em) and #h(0.2em)②#h(0.2em) use the first and second disjuncts of R6. Each branch has its own context and pending goals. Likewise, $(⊆)$ and $(⊇)$ display separate R2 branches; an unfinished sibling remains pending.])
#set block(spacing: 8pt)
#let givens-goals(givens, goals) = table(
  columns: (2fr, 3fr),
  inset: (x: 0pt, y: 5pt),
  stroke: none,
  table.header([*Givens*], [*Goals*]),
  table.hline(stroke: 0.4pt),
  givens, goals,
)
#givens-goals(
  [$A$, $B$, $C$ sets; $x$ arbitrary.],
  [$∀ x (x ∈ A ∩ (B ∪ C) ↔ x ∈ (A ∩ B) ∪ (A ∩ C))$],
)

#case-label[$(⊆)$]
#givens-goals(
  [$x ∈ A ∩ (B ∪ C)$],
  [$x ∈ (A ∩ B) ∪ (A ∩ C)$],
)
#state($x ∈ A ∧ (x ∈ B ∨ x ∈ C)$, [(D5, D6)])
#branch([①])[
  #state($x ∈ B$, [(Assume)])
  #state($x ∈ A ∧ x ∈ B$, [(R13, R5)])
  #state($x ∈ A ∩ B$, [(D5)])
  #state($x ∈ (A ∩ B) ∪ (A ∩ C)$, [(D6, R7a)])
]
#branch([②])[
  #state($x ∈ C$, [(Assume)])
  #state($x ∈ A ∧ x ∈ C$, [(R13, R5)])
  #state($x ∈ A ∩ C$, [(D5)])
  #state($x ∈ (A ∩ B) ∪ (A ∩ C)$, [(D6, R7b)])
]
#state($∀ x (x ∈ A ∩ (B ∪ C) → x ∈ (A ∩ B) ∪ (A ∩ C))$, [(R6, R11, R10)], mark: $□$)

#case-label[$(⊇)$]
#givens-goals(
  [$x ∈ (A ∩ B) ∪ (A ∩ C)$],
  [$x ∈ A ∩ (B ∪ C)$],
)
#state($x ∈ A ∩ B ∨ x ∈ A ∩ C$, [(D6)])
#branch([①])[
  #state($x ∈ A ∩ B$, [(Assume)])
  #state($x ∈ A ∧ x ∈ B$, [(D5)])
  #state($x ∈ A ∧ (x ∈ B ∨ x ∈ C)$, [(R13, R7a, R5)])
  #state($x ∈ A ∩ (B ∪ C)$, [(D5, D6)])
]
#branch([②])[
  #state($x ∈ A ∩ C$, [(Assume)])
  #state($x ∈ A ∧ x ∈ C$, [(D5)])
  #state($x ∈ A ∧ (x ∈ B ∨ x ∈ C)$, [(R13, R7b, R5)])
  #state($x ∈ A ∩ (B ∪ C)$, [(D5, D6)])
]
#state($∀ x (x ∈ (A ∩ B) ∪ (A ∩ C) → x ∈ A ∩ (B ∪ C))$, [(R6, R11, R10)], mark: $□$)

#v(4pt)
#state($A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)$, [(D3, D4, R2)], mark: $■$)
]

#pagebreak()

#metadata("Compact prose") <prose-page>
#proof-title([Compact and supercompact prose], prefix: [II.])
Let $x$ be arbitrary. If $x ∈ A ∩ (B ∪ C)$, then $x ∈ A$ and either $x ∈ B$ or $x ∈ C$ (D5, D6). In the first case, $x ∈ A ∩ B$; in the second, $x ∈ A ∩ C$. Thus $x ∈ (A ∩ B) ∪ (A ∩ C)$ (R6, R7a, R7b), proving $⊆$ by R3. $□$

Conversely, if $x ∈ (A ∩ B) ∪ (A ∩ C)$, then $x$ lies in $A ∩ B$ or $A ∩ C$ (D6). Either case gives $x ∈ A$ and $x ∈ B ∪ C$, hence $x ∈ A ∩ (B ∪ C)$ (D5, D6, R6). This proves $⊇$ by R3 and D4. $□$

The two inclusions give equality (R2). $■$

#nav-heading([Supercompact prose], level: 2)

$(⊆)$ If $x ∈ A ∩ (B ∪ C)$, then $x ∈ A$ and either $x ∈ B$ or $x ∈ C$, so $x ∈ A ∩ B$ or $x ∈ A ∩ C$.
$(⊇)$ Either latter alternative gives $x ∈ A$ and $x ∈ B ∪ C$, hence $x ∈ A ∩ (B ∪ C)$. $■$

#pagebreak()

// Trim the empty border around the circles.
#let crop(drawing) = drawing.replace(
  "width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"",
  "width=\"226\" height=\"207\" viewBox=\"37 22 226 207\"")
#let venn-panel(formula, drawing) = align(center)[
  #formula
  #v(6pt, weak: true)
  #image(bytes(crop(drawing)), width: 50mm)
]
#metadata("Venn diagram") <venn-page>
#proof-title([Venn diagram], prefix: [III.])
#definition("D9", [Venn-diagram shading marks exactly the members of the labelled set.])
Blue means membership; white lies outside the displayed set. Overlaps use the same blue. Circle outlines identify $A$, $B$, and $C$.

#set block(spacing: 16pt)
#align(center, block(width: 90mm, venn-panel($B ∪ C$, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><g font-family=\"serif\" font-size=\"20\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"62\">A</text><text x=\"77\" y=\"184\">B</text><text x=\"223\" y=\"184\">C</text></g></svg>")))
#grid(columns: (1fr, 1fr), column-gutter: 8mm,
venn-panel($A ∩ B$, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><g clip-path=\"url(#a)\"><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><g font-family=\"serif\" font-size=\"20\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"62\">A</text><text x=\"77\" y=\"184\">B</text><text x=\"223\" y=\"184\">C</text></g></svg>"),
venn-panel($A ∩ C$, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><g clip-path=\"url(#a)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><g font-family=\"serif\" font-size=\"20\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"62\">A</text><text x=\"77\" y=\"184\">B</text><text x=\"223\" y=\"184\">C</text></g></svg>"))
#grid(columns: (1fr, 1fr), column-gutter: 8mm,
venn-panel($A ∩ (B ∪ C)$, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><g clip-path=\"url(#a)\"><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><g font-family=\"serif\" font-size=\"20\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"62\">A</text><text x=\"77\" y=\"184\">B</text><text x=\"223\" y=\"184\">C</text></g></svg>"),
venn-panel($(A ∩ B) ∪ (A ∩ C)$, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><g clip-path=\"url(#a)\"><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#242424\" stroke-width=\"1.4\"/><g font-family=\"serif\" font-size=\"20\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"62\">A</text><text x=\"77\" y=\"184\">B</text><text x=\"223\" y=\"184\">C</text></g></svg>"))

The eight regions exhaust the membership patterns $(a,b,c) ∈ {0,1}^3$, where $a,b,c$ record membership in $A,B,C$. In both bottom diagrams exactly $(1,1,0)$, $(1,0,1)$ and $(1,1,1)$ are blue. All other patterns are white. Thus every element belongs to both displayed sets or to neither, giving equality by R9.#h(1fr)$■$

#pagebreak()
#[
#metadata("Venn / formula hybrid") <hybrid-page>
#proof-title([Venn / formula hybrid], prefix: [IV.])
#definition("D10", [A Venn diagram inside a formula denotes its shaded set and can be used as a set-valued term.])
#let venn-term(drawing) = box(baseline: 42%, inset: (x: 1pt, y: 1.5pt), image(bytes(crop(drawing)), width: 12.3mm))
#let v-a = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"#8abde0\"/><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><g font-family=\"serif\" font-size=\"38\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"72\">A</text><text x=\"77\" y=\"187\">B</text><text x=\"223\" y=\"187\">C</text></g></svg>"
#let v-b = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><g font-family=\"serif\" font-size=\"38\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"72\">A</text><text x=\"77\" y=\"187\">B</text><text x=\"223\" y=\"187\">C</text></g></svg>"
#let v-c = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><g font-family=\"serif\" font-size=\"38\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"72\">A</text><text x=\"77\" y=\"187\">B</text><text x=\"223\" y=\"187\">C</text></g></svg>"
#let v-bc = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><g font-family=\"serif\" font-size=\"38\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"72\">A</text><text x=\"77\" y=\"187\">B</text><text x=\"223\" y=\"187\">C</text></g></svg>"
#let v-ab = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><g clip-path=\"url(#a)\"><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><g font-family=\"serif\" font-size=\"38\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"72\">A</text><text x=\"77\" y=\"187\">B</text><text x=\"223\" y=\"187\">C</text></g></svg>"
#let v-ac = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"245\" viewBox=\"0 0 300 245\"><defs><clipPath id=\"a\"><circle cx=\"150\" cy=\"94\" r=\"69\"/></clipPath><clipPath id=\"b\"><circle cx=\"109\" cy=\"157\" r=\"69\"/></clipPath><clipPath id=\"c\"><circle cx=\"191\" cy=\"157\" r=\"69\"/></clipPath></defs><g clip-path=\"url(#a)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/><g clip-path=\"url(#b)\"><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"#8abde0\"/></g></g><circle cx=\"150\" cy=\"94\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"109\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><circle cx=\"191\" cy=\"157\" r=\"69\" fill=\"none\" stroke=\"#222222\" stroke-width=\"1.8\"/><g font-family=\"serif\" font-size=\"38\" fill=\"#171717\" text-anchor=\"middle\"><text x=\"150\" y=\"72\">A</text><text x=\"77\" y=\"187\">B</text><text x=\"223\" y=\"187\">C</text></g></svg>"

#let diagram-rule(formula, rules) = block(width: 100%, breakable: false)[
  #inference(formula)
  #v(5pt, weak: true)
  #align(center, text(size: small-size, rules))
]
#set block(spacing: 6pt)
This presentation#footnote[Inspired by #link("https://www.wolfram.com/mathematica/")[Wolfram Mathematica] and its combination of visuals with formulas.] uses blue for membership. Superscripts mark temporary assumptions.

#case-label[$(⊆)$]
#state($⊢ A ∩ (B ∪ C) ⊆ (A ∩ B) ∪ (A ∩ C)$, [(Initial goal)])
#state($x ∈ A ∩ (B ∪ C) ⊢ x ∈ (A ∩ B) ∪ (A ∩ C)$, [(R3, $x$ arbitrary)])
#diagram-rule(
  $frac(x ∈ (#venn-term(v-a) ∩ #venn-term(v-bc)),
    x ∈ #venn-term(v-a) ∧ (x ∈ #venn-term(v-b) ∨ x ∈ #venn-term(v-c)))$,
  [(D5, D6)],
)
#grid(columns: (1fr, 1fr), column-gutter: 8mm,
  [
    #align(center)[①]
    #diagram-rule(
      $frac(x ∈ #venn-term(v-a) quad [x ∈ #venn-term(v-b)]^1,
        x ∈ (#venn-term(v-ab) ∪ #venn-term(v-ac)))$,
      [(R13; D5, R5; D6, R7a)],
    )
  ],
  [
    #align(center)[②]
    #diagram-rule(
      $frac(x ∈ #venn-term(v-a) quad [x ∈ #venn-term(v-c)]^2,
        x ∈ (#venn-term(v-ab) ∪ #venn-term(v-ac)))$,
      [(R13; D5, R5; D6, R7b)],
    )
  ],
)
#state($$, [(R6, discharge 1 and 2; R3)], mark: $□$)

#case-label[$(⊇)$]
#state($⊢ A ∩ (B ∪ C) ⊇ (A ∩ B) ∪ (A ∩ C)$, [(Initial goal)])
#state($x ∈ (A ∩ B) ∪ (A ∩ C) ⊢ x ∈ A ∩ (B ∪ C)$, [(R3, D4, $x$ arbitrary)])
#diagram-rule(
  $frac(x ∈ (#venn-term(v-ab) ∪ #venn-term(v-ac)),
    x ∈ #venn-term(v-ab) ∨ x ∈ #venn-term(v-ac))$,
  [(D6, Union)],
)
#grid(columns: (1fr, 1fr), column-gutter: 8mm,
  [
    #align(center)[①]
    #diagram-rule(
      $frac([x ∈ #venn-term(v-ab)]^1,
        x ∈ (#venn-term(v-a) ∩ #venn-term(v-bc)))$,
      [(D5, R13; D6, R7a, R5, D5)],
    )
  ],
  [
    #align(center)[②]
    #diagram-rule(
      $frac([x ∈ #venn-term(v-ac)]^2,
        x ∈ (#venn-term(v-a) ∩ #venn-term(v-bc)))$,
      [(D5, R13; D6, R7b, R5, D5)],
    )
  ],
)
#state($$, [(R6, discharge 1 and 2; R3, D4)], mark: $□$)

#state($⊢ A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)$, [(R2, Set equality)], mark: $■$)
]

// Proof trees. A node records where its conclusion sits, so each bar spans the
// conclusions above it, and rule labels count towards the width of the tree.
#let g-leaf(body) = {
  let size = measure(body)
  (body: body, width: size.width, height: size.height, left: 0pt, right: size.width)
}
#let g-node(premises, conclusion, rule) = {
  let premises = premises.map(p => if type(p) == dictionary { p } else { g-leaf(p) })
  let (gap, above, below) = (4mm, 4pt, 5pt)
  let top = calc.max(..premises.map(p => p.height))
  let xs = ()
  let x = 0pt
  for p in premises { xs.push(x); x += p.width + gap }
  let total = x - gap
  let label = text(size: 8pt, rule)
  let ls = measure(label)
  let cs = measure(conclusion)
  let first = xs.first() + premises.first().left
  let last = xs.last() + premises.last().right
  let mid = (first + last) / 2
  let from = calc.min(first, mid - cs.width / 2)
  let to = calc.max(last, mid + cs.width / 2)
  let shift = calc.max(0pt, -from)
  let width = shift + calc.max(total, to + 2pt + ls.width)
  let height = top + above + below + cs.height
  let body = box(width: width, height: height, {
    for (p, x) in premises.zip(xs) { place(std.top + left, dx: shift + x, dy: top - p.height, p.body) }
    place(std.top + left, dx: shift + from, dy: top + above, line(length: to - from, stroke: 0.45pt))
    place(std.top + left, dx: shift + to + 2pt, dy: top + above - ls.height / 2, label)
    place(std.top + left, dx: shift + mid - cs.width / 2, dy: top + above + below, conclusion)
  })
  (body: body, width: width, height: height,
    left: shift + mid - cs.width / 2, right: shift + mid + cs.width / 2)
}
// Set operators inside rule names, without binary or relation spacing.
#let op(symbol) = math.class("normal", symbol)
#let g-tree(node) = align(center, node.body)

#pagebreak()
#[
#metadata("Equivalence chain") <term-page>
#proof-title([Equivalence chain], prefix: [V.])

#set block(spacing: 11pt)
#let step(relation, formula, reason) = state($#box(width: 9mm, relation) formula$, reason)
#step([], $x ∈ A ∩ (B ∪ C)$, [(Initial formula)])
#step($⇔$, $x ∈ A ∧ x ∈ (B ∪ C)$, [(D5, Intersection)])
#step($⇔$, $x ∈ A ∧ (x ∈ B ∨ x ∈ C)$, [(D6, Union)])
#step($⇔$, $(x ∈ A ∧ x ∈ B) ∨ (x ∈ A ∧ x ∈ C)$, [(R8, Distributivity)])
#step($⇔$, $x ∈ (A ∩ B) ∨ x ∈ (A ∩ C)$, [(D5, Intersection)])
#step($⇔$, $x ∈ ((A ∩ B) ∪ (A ∩ C))$, [(D6, Union)])
#v(8pt)

#state($∀ x (x ∈ A ∩ (B ∪ C) ↔ x ∈ ((A ∩ B) ∪ (A ∩ C)))$, [(R11, R5, D7, R10)])
#state($⊢ A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)$, [(R9, Extensionality)], mark: $■$)
]

#pagebreak()
#[
#metadata("Sequent proof states") <sequent-page>
#nav-heading([Sequent proof states], prefix: [VI.])
#definition("D11", [$[g_1; …; g_n]$ lists all pending goals in the displayed branch. $[ ]$ means that branch has no pending goals.])

#set text(size: 10pt)
#set block(spacing: 6.5pt)
#let case-label(body) = block(above: 9pt, below: 6pt, sticky: true, body)
#state($ [ ⊢ A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C) ] $, [(Initial equality goal)])
#case-label[$(⊆)$]
#state($ [ ⊢ A ∩ (B ∪ C) ⊆ (A ∩ B) ∪ (A ∩ C) ] $, [(R2, Set equality)])
#state($ [ x ∈ (A ∩ (B ∪ C)) ⊢ x ∈ ((A ∩ B) ∪ (A ∩ C)) ] $, [(R3, Subset intro)])
#state($ [ x ∈ A ∧ x ∈ (B ∪ C) ⊢ x ∈ ((A ∩ B) ∪ (A ∩ C)) ] $, [(D5, Intersection)])
#state($ [ x ∈ A, x ∈ (B ∪ C) ⊢ x ∈ ((A ∩ B) ∪ (A ∩ C)) ] $, [(R4, $∧$ in context)])
#state($ [ x ∈ A, x ∈ B ∨ x ∈ C ⊢ x ∈ ((A ∩ B) ∪ (A ∩ C)) ] $, [(D6, Union)])
#branch([①])[
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ ((A ∩ B) ∪ (A ∩ C)) ] $, [(R6, $∨$ in context)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ (A ∩ B) ∨ x ∈ (A ∩ C) ] $, [(D6, Union)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ (A ∩ B) ] $, [(R7a, $∨$ goal, left)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ A ∧ x ∈ B ] $, [(D5, Intersection)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ A; quad x ∈ A, x ∈ B ⊢ x ∈ B ] $, [(R5, $∧$ in goal)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ B ] $, [(R1, Identity)])
#state($ [ ] $, [(R1, Identity)])
]
#branch([②])[
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ ((A ∩ B) ∪ (A ∩ C)) ] $, [(R6, $∨$ in context)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ (A ∩ B) ∨ x ∈ (A ∩ C) ] $, [(D6, Union)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ (A ∩ C) ] $, [(R7b, $∨$ goal, right)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ A ∧ x ∈ C ] $, [(D5, Intersection)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ A; quad x ∈ A, x ∈ C ⊢ x ∈ C ] $, [(R5, $∧$ in goal)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ C ] $, [(R1, Identity)])
#state($ [ ] $, [(R1, Identity)], mark: $□$)
]
#case-label[$(⊇)$]
#state($ [ ⊢ A ∩ (B ∪ C) ⊇ (A ∩ B) ∪ (A ∩ C) ] $, [(R2, Set equality)])
#state($ [ ⊢ (A ∩ B) ∪ (A ∩ C) ⊆ A ∩ (B ∪ C) ] $, [(D4, Superset)])
#state($ [ x ∈ ((A ∩ B) ∪ (A ∩ C)) ⊢ x ∈ (A ∩ (B ∪ C)) ] $, [(R3, Subset intro)])
#state($ [ x ∈ (A ∩ B) ∨ x ∈ (A ∩ C) ⊢ x ∈ (A ∩ (B ∪ C)) ] $, [(D6, Union)])
#branch([①])[
#state($ [ x ∈ (A ∩ B) ⊢ x ∈ (A ∩ (B ∪ C)) ] $, [(R6, $∨$ in context)])
#state($ [ x ∈ A ∧ x ∈ B ⊢ x ∈ (A ∩ (B ∪ C)) ] $, [(D5, Intersection)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ (A ∩ (B ∪ C)) ] $, [(R4, $∧$ in context)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ A ∧ x ∈ (B ∪ C) ] $, [(D5, Intersection)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ A; quad x ∈ A, x ∈ B ⊢ x ∈ (B ∪ C) ] $, [(R5, $∧$ in goal)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ (B ∪ C) ] $, [(R1, Identity)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ B ∨ x ∈ C ] $, [(D6, Union)])
#state($ [ x ∈ A, x ∈ B ⊢ x ∈ B ] $, [(R7a, $∨$ goal, left)])
#state($ [ ] $, [(R1, Identity)])
]
#branch([②])[
#state($ [ x ∈ (A ∩ C) ⊢ x ∈ (A ∩ (B ∪ C)) ] $, [(R6, $∨$ in context)])
#state($ [ x ∈ A ∧ x ∈ C ⊢ x ∈ (A ∩ (B ∪ C)) ] $, [(D5, Intersection)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ (A ∩ (B ∪ C)) ] $, [(R4, $∧$ in context)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ A ∧ x ∈ (B ∪ C) ] $, [(D5, Intersection)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ A; quad x ∈ A, x ∈ C ⊢ x ∈ (B ∪ C) ] $, [(R5, $∧$ in goal)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ (B ∪ C) ] $, [(R1, Identity)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ B ∨ x ∈ C ] $, [(D6, Union)])
#state($ [ x ∈ A, x ∈ C ⊢ x ∈ C ] $, [(R7b, $∨$ goal, right)])
#state($ [ ] $, [(R1, Identity)], mark: $□$)
]
#state($ [ ] $, [(R2, Set equality)], mark: $■$)
]

#pagebreak()
#[
#metadata("Gentzen proof tree") <gentzen-formula-page>
#proof-title([Gentzen proof trees], prefix: [VII.])
Both inclusions are expanded below. The element $x$ is arbitrary and fresh for $A,B,C$.
#definition("D12", [Superscripts label assumptions discharged below. Repeated leaves with the same label use the same assumption.])
#definition("D13", [Derived set rules: $op(∩)E_1$, $op(∩)E_2$ use D5 and R13; $op(∩)I$ uses D5 and R5; $op(∪)I_1$, $op(∪)I_2$ use D6 and R7a, R7b; $op(∪)E$ uses D6 and R6; $op(⊆)I$ uses R3; $op(⊇)I$ uses R3 and D4; $op(=)I$ uses R2.])

#case-label[$(⊆)$]
// Set the size outside `context`, so that measuring sees it.
#set text(size: 10pt)
#context {
  let h = $[x ∈ A ∩ (B ∪ C)]^1$
  let ha = g-node((h,), $x ∈ A$, [$op(∩)E_1$])
  let hbc = g-node((h,), $x ∈ B ∪ C$, [$op(∩)E_2$])
  let ab = g-node((ha, $[x ∈ B]^2$), $x ∈ A ∩ B$, [$op(∩)I$])
  let ac = g-node((ha, $[x ∈ C]^3$), $x ∈ A ∩ C$, [$op(∩)I$])
  let lcase = g-node((ab,), $x ∈ (A ∩ B) ∪ (A ∩ C)$, [$op(∪)I_1$])
  let rcase = g-node((ac,), $x ∈ (A ∩ B) ∪ (A ∩ C)$, [$op(∪)I_2$])
  let cases = g-node((hbc, lcase, rcase), $x ∈ (A ∩ B) ∪ (A ∩ C)$, [$op(∪)E^(2,3)$])
  g-tree(g-node((cases,), $A ∩ (B ∪ C) ⊆ (A ∩ B) ∪ (A ∩ C)$, [$op(⊆)I^1$]))
}
#align(right, $□$)

#case-label[$(⊇)$]
#context {
  let h4 = $[x ∈ (A ∩ B) ∪ (A ∩ C)]^4$
  let h5 = $[x ∈ A ∩ B]^5$
  let h6 = $[x ∈ A ∩ C]^6$
  let a5 = g-node((h5,), $x ∈ A$, [$op(∩)E_1$])
  let b5 = g-node((h5,), $x ∈ B$, [$op(∩)E_2$])
  let bc5 = g-node((b5,), $x ∈ B ∪ C$, [$op(∪)I_1$])
  let lcase = g-node((a5, bc5), $x ∈ A ∩ (B ∪ C)$, [$op(∩)I$])
  let a6 = g-node((h6,), $x ∈ A$, [$op(∩)E_1$])
  let c6 = g-node((h6,), $x ∈ C$, [$op(∩)E_2$])
  let bc6 = g-node((c6,), $x ∈ B ∪ C$, [$op(∪)I_2$])
  let rcase = g-node((a6, bc6), $x ∈ A ∩ (B ∪ C)$, [$op(∩)I$])
  let cases = g-node((h4, lcase, rcase), $x ∈ A ∩ (B ∪ C)$, [$op(∪)E^(5,6)$])
  g-tree(g-node((cases,), $A ∩ (B ∪ C) ⊇ (A ∩ B) ∪ (A ∩ C)$, [$op(⊇)I^4$]))
}
#align(right, $□$)

#context {
  g-tree(g-node(
  ($A ∩ (B ∪ C) ⊆ (A ∩ B) ∪ (A ∩ C)$,
   $A ∩ (B ∪ C) ⊇ (A ∩ B) ∪ (A ∩ C)$),
  $A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)$,
  [$op(=)I$],
))
}
#align(right, $■$)

#set text(size: body-size)
*Discharge.* In $(⊆)$, $op(∪)E^(2,3)$ closes both cases and $op(⊆)I^1$ closes the initial assumption. In $(⊇)$, $op(∪)E^(5,6)$ closes both cases and $op(⊇)I^4$ closes the initial assumption. All assumptions are discharged before the equality step.

Brackets mark assumptions; superscripts identify their discharge; subscripts select a factor or disjunct. Convention: Open Logic~#link(<lit-6>)[\[6\]].
]

#pagebreak()
#[
#metadata("Fitch style") <fitch-page>
#proof-title([Fitch notation and prose], prefix: [VIII.])
#definition("D14", [AS opens a Fitch assumption scope. The outer bar keeps $x$ arbitrary throughout both inclusions. Inner bars delimit temporary assumptions.])

*JavaScript analogy: lexical scope.* An inner subproof inherits outer assumptions. Sibling subproofs cannot use each other’s local assumptions. Outside its bar, a local assumption is unavailable; a discharge rule can establish a conclusion there~#link(<lit-3>)[\[3\]].
#set text(size: 9.5pt)
#set par(justify: false, leading: 0.4em)
#let fitch-rows = (
  (n: 1, depth: 0, formula: $ x " arbitrary throughout" $, reason: [R3], prose: [Keep $x$ arbitrary for both inclusions.]),
  (n: 2, depth: 1, formula: $ x ∈ A ∩ (B ∪ C) $, reason: [AS], prose: [Assume $x$ belongs to the left side.]),
  (n: 3, depth: 1, formula: $ x ∈ A ∧ (x ∈ B ∨ x ∈ C) $, reason: [2, D5, D6], prose: [Then $x$ is in $A$ and in $B$ or $C$.]),
  (n: 4, depth: 1, formula: $ x ∈ A $, reason: [3, R13], prose: [Keep membership in $A$.]),
  (n: 5, depth: 1, formula: $ x ∈ B ∨ x ∈ C $, reason: [3, R13], prose: [Split the remaining disjunction.]),
  (n: 6, depth: 2, formula: $ x ∈ B $, reason: [AS], prose: [First assume $x$ is in $B$.]),
  (n: 7, depth: 2, formula: $ x ∈ A ∧ x ∈ B $, reason: [4, 6, R5], prose: [Combine membership in $A$ and $B$.]),
  (n: 8, depth: 2, formula: $ x ∈ ((A ∩ B) ∪ (A ∩ C)) $, reason: [7, D5, D6, R7a], prose: [Use the left disjunct of the goal.]),
  (n: 9, depth: 2, formula: $ x ∈ C $, reason: [AS], prose: [Now assume $x$ is in $C$.]),
  (n: 10, depth: 2, formula: $ x ∈ A ∧ x ∈ C $, reason: [4, 9, R5], prose: [Combine membership in $A$ and $C$.]),
  (n: 11, depth: 2, formula: $ x ∈ ((A ∩ B) ∪ (A ∩ C)) $, reason: [10, D5, D6, R7b], prose: [Use the right disjunct of the goal.]),
  (n: 12, depth: 1, formula: $ x ∈ ((A ∩ B) ∪ (A ∩ C)) $, reason: [5, 6–8, 9–11, R6], prose: [The same conclusion holds in both cases.]),
  (n: 13, depth: 0, formula: $ A ∩ (B ∪ C) ⊆ (A ∩ B) ∪ (A ∩ C) $, reason: [2–12, R3; □], prose: [Discharge the assumption and generalize $x$.]),
  (n: 14, depth: 1, formula: $ x ∈ ((A ∩ B) ∪ (A ∩ C)) $, reason: [AS], prose: [For the reverse direction, assume the right side.]),
  (n: 15, depth: 1, formula: $ x ∈ (A ∩ B) ∨ x ∈ (A ∩ C) $, reason: [14, D6], prose: [Split its two alternatives.]),
  (n: 16, depth: 2, formula: $ x ∈ A ∩ B $, reason: [AS], prose: [First assume membership in $A ∩ B$.]),
  (n: 17, depth: 2, formula: $ x ∈ A ∧ x ∈ B $, reason: [16, D5], prose: [Obtain membership in $A$ and $B$.]),
  (n: 18, depth: 2, formula: $ x ∈ A ∧ (x ∈ B ∨ x ∈ C) $, reason: [17, R13, R7a, R5], prose: [Choose $B$ in $B ∪ C$, retaining $A$.]),
  (n: 19, depth: 2, formula: $ x ∈ A ∩ (B ∪ C) $, reason: [18, D5, D6], prose: [Thus $x$ belongs to the left side.]),
  (n: 20, depth: 2, formula: $ x ∈ A ∩ C $, reason: [AS], prose: [Now assume membership in $A ∩ C$.]),
  (n: 21, depth: 2, formula: $ x ∈ A ∧ x ∈ C $, reason: [20, D5], prose: [Obtain membership in $A$ and $C$.]),
  (n: 22, depth: 2, formula: $ x ∈ A ∧ (x ∈ B ∨ x ∈ C) $, reason: [21, R13, R7b, R5], prose: [Choose $C$ in $B ∪ C$, retaining $A$.]),
  (n: 23, depth: 2, formula: $ x ∈ A ∩ (B ∪ C) $, reason: [22, D5, D6], prose: [Again $x$ belongs to the left side.]),
  (n: 24, depth: 1, formula: $ x ∈ A ∩ (B ∪ C) $, reason: [15, 16–19, 20–23, R6], prose: [Conclude by the two cases.]),
  (n: 25, depth: 0, formula: $ A ∩ (B ∪ C) ⊇ (A ∩ B) ∪ (A ∩ C) $, reason: [14–24, R3, D4; □], prose: [Discharge the assumption and generalize $x$.]),
  (n: 26, depth: 0, formula: $ A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C) $, reason: [13, 25, R2; ■], prose: [Both inclusions give equality.]),
)
#v(4pt)
#grid(columns: (95mm, 1fr), [*Fitch notation*], [*Prose*])

#let fitch-proof(rows) = context {
  let row-height = 6.9mm
  let proof-height = rows.len() * row-height
  box(width: 100%, height: proof-height)[
    #for row in rows {
      let y = (row.n - 1) * row-height
      place(top + left, dx: 0mm, dy: y,
        box(width: 5mm, height: row-height)[#align(right + horizon)[#row.n.]])
      place(top + left, dx: 9mm + row.depth * 4mm, dy: y,
        box(height: row-height)[#align(left + horizon, math.equation(block: false, row.formula.body))])
      place(top + left, dx: 66mm, dy: y,
        box(width: 32mm, height: row-height)[#align(left + horizon, text(size: 8pt, row.reason))])
      place(top + left, dx: 95mm, dy: y,
        box(width: 61mm, height: row-height)[#align(left + horizon, text(size: 9pt, row.prose))])
    }
    #place(top + left, dx: 7mm, dy: 0mm,
      line(start: (0pt, 0pt), end: (0pt, proof-height), stroke: 0.55pt))
    #for (first, last, depth) in ((2, 12, 1), (6, 8, 2), (9, 11, 2), (14, 24, 1), (16, 19, 2), (20, 23, 2)) {
      let x = 7mm + depth * 4mm
      let y = (first - 1) * row-height + 0.8mm
      let height = (last - first + 1) * row-height - 1.6mm
      place(top + left, dx: x, dy: y,
        line(start: (0pt, 0pt), end: (0pt, height), stroke: 0.55pt))
      place(top + left, dx: x, dy: first * row-height - 0.5mm,
        line(length: 64mm - x, stroke: 0.55pt))
    }
  ]
}
#fitch-proof(fitch-rows)
]

#pagebreak()
#[
#metadata("Tactic mode") <tactic-page>
#proof-title([Tactic mode], prefix: [IX.])
Tactics below describe proof construction. Bracketed identifiers refer to the definitions and rules. The next page turns this pseudocode into checked Lean code.

#show raw: set text(size: 9.5pt)
#raw("goal A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)\napply R2                                    -- set equality\n\n(⊆)\n  intro x hx                                [R3]\n  obtain hA, hBC from hx                    [D5, R13]\n  cases hBC with                            [D6, R6]\n    ① hB\n      choose left                           [D6, R7a]\n      split                                 [D5, R5]\n      exact hA                              [R1]\n      exact hB                              [R1]\n    ② hC\n      choose right                          [D6, R7b]\n      split                                 [D5, R5]\n      exact hA                              [R1]\n      exact hC                              [R1]\n  □\n\n(⊇)\n  rewrite as reverse subset                 [D4]\n  intro x hx                                [R3]\n  cases hx with                             [D6, R6]\n    ① hAB\n      obtain hA, hB from hAB                [D5, R13]\n      split                                 [D5, R5]\n      exact hA                              [R1]\n      choose left                           [D6, R7a]\n      exact hB                              [R1]\n    ② hAC\n      obtain hA, hC from hAC                [D5, R13]\n      split                                 [D5, R5]\n      exact hA                              [R1]\n      choose right                          [D6, R7b]\n      exact hC                              [R1]\n  □\n■", block: true)
]

#pagebreak()
#[
#metadata("Lean proof") <lean-page>
#proof-title([Lean proof (core library)], prefix: [X.])
#definition("D15", [In the core-only Lean proof, `Set α` is defined as the predicates $α → "Prop"$. The expression `A x` represents $x ∈ A$.])
#definition("D16", [$α$ names the element type. For example, `Set Nat` contains sets of natural numbers. The universe parameter `u` permits arbitrary element types.])
Lean’s core `Init` library supplies logic. This proof uses the explicit set representation in D15 and the definitions of intersection and union below. #link(<standard-set-reference>)[Mathlib’s standard sets] provide an alternative~#link(<lit-5>)[\[5\]].

`funext` and `propext` implement extensionality (R9).

#show raw: set text(size: 8pt)
#show raw: set par(leading: 0.42em)
#raw(read("SetDistributivity.lean").trim(), block: true)

Locally checked with Lean 4.35.0. Compilation returned exit code 0. #linebreak()
#raw("lean +leanprover/lean4:v4.35.0 SetDistributivity.lean")

#link("https://live.lean-lang.org/#codez=JYWwDg9gTgLgBASQHbBgKDQVxQNwKZQDOecmaSAhiHoWBQMYkAKUEEAZgHIQwUzAQkhDBQBGoqHhxwAynngAKQI3AcAFxwAKgE8wJTAEo1AXjgrASYRwWEMGgAmednGBIYBOAG8V67btIBfOAUAQTgAITVZeVNDdTl4LyM0ODh2bDgADzgjAD44EMzAciIwjLsHUhRBDy9NHT0A4OLYqKUYyPjjJJS0zJy8jLhACiJi9IwAGwh6ClGnJHZgdNHVAHYABjgAIjhASiINrNznVyg0ccnp5zmF1QA2AFZdwCoiXd7sASQMGAALPGg8EBnDgD6L0EANswEIMCgwFEVQiPjqgRC4QAwhE4tE1J1kiEdgpwo9kYYTA0dqFDI8SXBCcY4KItJ0KGAwKMtF0kHh0uhkgdWCVkozmaywKxdJzOvRBBCoJh6DBoJ0AO3%2FXkfEbJZL0D4UJAAcxI%2BTgRTx%2FSGqPShj4cFVWLgmu1esR%2FSK4XNg0dhSpGX0NsmxEIVsyAHdUB8bQAfZUQK0hD6hVE5G0aih%2Bq1xuDBz6JuAR5zTWN7LPJDkMeAAeSgADpc4ikLYqy4VTGyVmc0goFb49lC3Bi7K4OX6%2B3grX65Cox8Y4TFZGAz6tbqSA0PS7DEMl4bPa7Ldb1bb5w6DUaXW6zd7d76aAH0yHwzM80Fwgnd0mUxPwhnQ8%2FszOJ6mC1%2Bi3SEs8hHHlxxCBQB2rWMz3VVt2wnTsswvf1EOvTMv1bMdow7f8AN7eAglAhtwMCKC2w7b00DwWtLFYDhuF4fhJSAA")[Open in Lean Playground]#h(1fr)$■$
]

#pagebreak()
#metadata("Observations") <observations-page>
#nav-heading([Observations], prefix: [2.])

What each presentation makes explicit, and what the reader supplies. These are working impressions from this example, not general rankings.

#let observation(title, body) = block(width: 100%, above: 12pt, below: 12pt)[*#title* #body]
#observation([I. Proof sketch.], [The givens/goals approach taught in HTPI makes assumptions, targets and case splits explicit~#link(<lit-7>)[\[7\]]. It is a familiar proof-planning method, quick to write under pressure, and straightforward to expand into prose. Routine justifications can remain abbreviated.])
#observation([II. Prose.], [The sketch translates naturally into recurring phrases: “Let $x$ be arbitrary”; “Suppose”; “In the first case”; “In either case”; “Conversely”; “Hence.” This repetition exposes the argument but leaves scope to the reader. Supercompact prose omits routine transitions.])
#observation([III. Venn diagram.], [For a small number of sets, regions can illuminate a proof and support an exhaustive membership check. The method has limited reach: many sets, quantifiers or richer mathematical structure are difficult to display.])
#observation([IV. Venn / formula hybrid.], [A playful way to make a formula’s denotation visible. It may help with larger expressions, but small diagrams and visual bookkeeping can become harder to read than symbols.])
#observation([V. Equivalence chain.], [A traditional calculation with formulas. It makes successive rewrites explicit and keeps the argument short, while the current context and the reason for choosing each rewrite remain mostly implicit.])
#observation([VI. Sequent proof states.], [A sequence of snapshots records both context and goal. It resembles interactive proof development, but the reader can inspect each state directly. Repeated context makes long derivations bulky.])
#observation([VII. Gentzen tree.], [Dependencies and branching are spatially explicit. Discharge labels show where temporary assumptions stop being available. Repeated leaves and wide case branches can still make the reading order difficult to follow.])
#observation([VIII. Fitch style.], [A familiar notation in logic. Numbered lines support local references; vertical bars expose assumption scope, analogous to JavaScript lexical scope. Inner subproofs inherit outer assumptions; sibling subproofs keep their local assumptions separate. Dependencies are followed through line references.])
#observation([IX. Tactic mode.], [Lean-like pseudocode records the operations used to construct a proof. It exposes the strategy, while intermediate states must be reconstructed unless they are printed separately.])
#observation([X. Lean.], [The proof is machine checked against explicit definitions. The code records each logical construction; an interactive environment supplies contexts, goals and error messages that the printed listing leaves implicit.])

#pagebreak()
#metadata("Observations comparison") <comparison-page>
#nav-heading([Comparison], prefix: [3.])

A compact comparison of the printed presentations in these notes.

#let yes = text(font: "DejaVu Sans Mono", [✓])
#let partly = text(font: "DejaVu Sans Mono", [◐])
#let implicit = text(font: "DejaVu Sans Mono", [○])
#let no = text(font: "DejaVu Sans Mono", [✗])
#yes explicit #h(8pt) #partly partial #h(8pt) #implicit implicit #h(8pt) #no absent

#table(
  columns: (44mm, 1fr, 1fr, 1fr, 1fr, 1fr),
  inset: (x: 4pt, y: 8pt),
  align: (left + horizon, center + horizon, center + horizon, center + horizon, center + horizon, center + horizon),
  stroke: none,
  table.hline(stroke: 0.9pt),
  table.header([*Presentation*], [*Context*], [*Goals*], [*Scope*], [*Cases*], [*Checked*]),
  table.hline(stroke: 0.5pt),
  [#link(<sketch-page>)[Proof sketch]], yes, yes, partly, yes, no,
  [#link(<prose-page>)[Compact prose]], implicit, partly, implicit, yes, no,
  [#link(<prose-page>)[Supercompact prose]], implicit, partly, implicit, partly, no,
  [#link(<venn-page>)[Venn diagram]], no, partly, no, partly, no,
  [#link(<hybrid-page>)[Venn / formula hybrid]], implicit, partly, partly, yes, no,
  [#link(<term-page>)[Equivalence chain]], implicit, partly, no, no, no,
  [#link(<sequent-page>)[Sequent proof states]], yes, yes, yes, yes, no,
  [#link(<gentzen-formula-page>)[Gentzen tree]], implicit, partly, yes, yes, no,
  [#link(<fitch-page>)[Fitch style]], implicit, partly, yes, yes, no,
  [#link(<tactic-page>)[Tactic pseudocode]], implicit, partly, partly, yes, no,
  [#link(<lean-page>)[Lean listing]], implicit, partly, yes, yes, yes,
  table.hline(stroke: 0.9pt),
)

Comparison of the printed examples; Lean’s interactive view also shows context and goals.

#pagebreak()
#[
#metadata("References") <literature-page>
#nav-heading([References], prefix: [4.])

#set text(size: 10pt)
#set par(justify: false, leading: 0.55em)
#let reference(number, body) = block(above: 14pt, below: 0pt, breakable: false)[
  #metadata("Reference " + str(number)) #label("lit-" + str(number))
  #grid(columns: (8mm, 1fr), column-gutter: 2mm, [\[#number\]], body)
]
#let reading(target, locator, note) = block(above: 6pt, below: 0pt)[#link(target, locator): #note]
Page references use printed numbering; links open the corresponding PDF page.

#reference(1, [#emph[Sequenzenkalkül]. Logik, WS 2023/24. Humboldt-Universität zu Berlin.
  #reading("https://www2.informatik.hu-berlin.de/~wwwlif/lehre/WS23-24/Logik/downloads/sequenzenkalkuel.pdf#page=1", [Rule sheet, p. 1], [contexts, weakening, conjunction, disjunction and fresh variables.])
])
#reference(2, [Lorenz Halbeisen. #emph[Grundstrukturen]. ETH Zürich, 2022.
  #reading("https://metaphor.ethz.ch/x/2025/fs/401-1032-00L/Halbeisen_Grundstrukturen_2022.pdf#page=7", [Ch. 0, pp. 3–6], [logical equivalence and formal proofs.])
  #reading("https://metaphor.ethz.ch/x/2025/fs/401-1032-00L/Halbeisen_Grundstrukturen_2022.pdf#page=13", [Ch. 1, p. 9], [semiformal proofs and implicit routine steps.])
  #reading("https://metaphor.ethz.ch/x/2025/fs/401-1032-00L/Halbeisen_Grundstrukturen_2022.pdf#page=18", [Ch. 2, p. 14], [ordinary mathematical arguments.])
  #reading("https://metaphor.ethz.ch/x/2025/fs/401-1032-00L/Halbeisen_Grundstrukturen_2022.pdf#page=19", [Ch. 3, p. 15], [extensionality and subset inclusion.])
])
#reference(3, [P. D. Magnus, Tim Button, Robert Trueman and Richard Zach. #emph[forall x: Calgary]. Fall 2025, revision bb86fe9 (2026-10-22).
  #reading("https://forallx.openlogicproject.org/forallxyyc.pdf#page=126", [§17.3, pp. 116–119], [conjunction rules.])
  #reading("https://forallx.openlogicproject.org/forallxyyc.pdf#page=134", [§17.5, pp. 124–129], [subproof scope and assumption discharge.])
  #reading("https://forallx.openlogicproject.org/forallxyyc.pdf#page=142", [§17.7, pp. 132–134], [disjunction and case analysis.])
  #reading("https://forallx.openlogicproject.org/forallxyyc.pdf#page=158", [§18.3, pp. 148–151], [Fitch proof of the propositional form of our $(⊇)$.])
])
#metadata("99 Variations on a Proof") <inspiration-reference>
#reference(4, [Philip Ording. #link("https://press.princeton.edu/books/paperback/9780691218977/99-variations-on-a-proof")[#emph[99 Variations on a Proof]]. Princeton University Press, 2019.
  #block(above: 6pt, below: 0pt)[Inspiration: several presentations of one elementary result.]
])
#metadata("Standard Lean sets") <standard-set-reference>
#reference(5, [#emph[Mathlib reference documentation].
  #reading("https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Set/Defs.html", [Mathlib.Data.Set.Defs], [standard sets, predicates and membership.])
  #reading("https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Set/Operations.html", [Mathlib.Data.Set.Operations], [union and intersection.])
])
#reference(6, [Open Logic Project. #emph[Natural Deduction], revision 17052d6 (2026-11-30).
  #reading("https://builds.openlogicproject.org/content/first-order-logic/natural-deduction/natural-deduction.pdf#page=1", [§§1–4, pp. 1–5], [Gentzen/Prawitz trees, assumption labels, discharge and fresh variables.])
])
#reference(7, [Daniel J. Velleman. #link("https://www.cambridge.org/highereducation/books/how-to-prove-it/6D2965D625C6836CD4A785A2C843B3DA")[#emph[How to Prove It: A Structured Approach]], 3rd ed. Cambridge University Press, 2019.
  #reading("https://assets.cambridge.org/97811084/39534/toc/9781108439534_toc.pdf#page=1", [§3.1, pp. 89–99; §3.3, pp. 113–129; §3.5, pp. 142–152], [proof strategies, quantifiers and cases (link to contents).])
  #reading("https://djvelleman.github.io/HTPIwL/How-To-Prove-It-With-Lean.pdf#page=25", [How To Prove It With Lean, §§3.1–3.2], [givens and goals.])
])
]

