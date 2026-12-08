
//-- engine for the page setup and margins
#import "@preview/marginalia:0.3.1" as marginalia: note, notefigure, wideblock
//-- for the mini-toc of each chapter
#import "@preview/suboutline:0.3.0": suboutline
//-- for the information boxes
#import "@preview/showybox:2.0.4": showybox
//-- headers to get context (page and chapter/section titles)
#import "@preview/hydra:0.6.2": hydra
//-- helper for numbering of figures and tables
#import "@preview/headcount:0.1.1": dependent-numbering, reset-counter
//-- subfigure
#import "@preview/subpar:0.2.2"
//-- pseudo-code
#import "@preview/lovelace:0.3.0": *
//-- siunitx replacement
#import "@preview/unify:0.8.1": num, numrange, qty, qtyrange, unit
//-- index at the end
#import "@preview/in-dexter:0.7.2": *
//-- icons
#import "@preview/heroic:0.1.2": hi

//-- fonts, defined once at module level so the box helpers below can use them too
//-- if bundling, see fonts/README.md and compile with --font-path fonts
#let serif-font = ("IBM Plex Serif",) //-- body text
#let sans-font = ("IBM Plex Sans",) //-- headings
#let math-font = ("IBM Plex Math",) //-- math
#let mono-font = ("IBM Plex Mono",) //-- code, links, version

//-- HTML export (website version, see `terrainbook-html.typ`), enabled with
//-- `--input html=true`. It is a `sys.inputs` flag and not `target()` because
//-- some helpers must decide outside of `context`: a label attached to a
//-- `notefigure(..)` call must land on a plain figure to be referenceable.
#let html-export = sys.inputs.at("html", default: "false") == "true"

//-- natbib
#let citet = cite.with(form: "prose")
#let citep = cite

//-- for wideblocks (to detect captions of wide figures)
#let in-wideblock = state("in-wideblock", false)
#let wideblock(side: auto, body) = if html-export {
  html.div(class: "wideblock", body)
} else {
  in-wideblock.update(true)
  marginalia.wideblock(side: side, body)
  in-wideblock.update(false)
}

//-- for outlines
#let in-outline = state("in-outline", false)
// #set outline.entry(fill: none)
#show outline: it => {
  in-outline.update(true)
  it
  in-outline.update(false)
}
#let flex-caption(long, short) = context {
  if in-outline.at(here()) { long } else { short }
}
//-- Two titles for a heading (a level-2 `==` one in the book):
//-- the first is shown in the margin minitoc, the second is printed in the body
//-- (and is also what the running header, the TOC and the PDF bookmark use).
//-- The heading body must remain *plain text*: if it holds a `context` block,
//-- the PDF outline entry gets a number but no title (typst#1889, typst#3424).
//-- The minitoc title is therefore carried out-of-band in a metadata element,
//-- and read back with `flex-minitoc-title` by the minitoc show rule below.
#let flex-heading(margintoc-title, body-title) = {
  body-title
  metadata((flex-margintoc-title: margintoc-title))
}
#let flex-minitoc-title(body) = {
  if body == none or not body.has("children") {
    return none
  }
  //-- the metadata is the last child of the heading body (the minitoc title may
  //-- be nested one level deeper, hence the second attempt)
  let last = body.children.at(-1, default: none)
  for candidate in (last, if last != none and last.has("children") {
    last.children.at(-1, default: none)
  }) {
    if candidate != none and type(candidate) == content and candidate.func() == metadata {
      let title = candidate.value.at("flex-margintoc-title", default: none)
      if title != none {
        return title
      }
    }
  }
  none
}

//-- subfigure numbering
//-- https://github.com/tingerrr/subpar/issues/16
#let sub-figure-numbering = (super, sub) => numbering("1.1a", counter(heading).get().first(), super, sub)
#let figure-numbering = super => numbering("1.1", counter(heading).get().first(), super)
#let subfigure = subpar.grid.with(
  numbering: figure-numbering,
  numbering-sub-ref: sub-figure-numbering,
  show-sub-caption: (number, caption) => {
    text(size: 8pt, style: "normal", weight: "regular")[#caption]
  },
)

//-- default for pseudo-code/lovelace
#let my-lovelace-defaults = (
  booktabs: true,
  booktabs-stroke: 0.4pt + black,
  hooks: .5em, 
  line-gap: 0.6em,
)
#let pseudocode-list = pseudocode-list.with(..my-lovelace-defaults)
//-- in HTML: rendered as an SVG image (its layout is a grid that HTML cannot do)
#let pseudocode-list = if html-export {
  //-- laid out as in the PDF, as an SVG image (labelled for screen readers)
  (..args) => html.elem("div", attrs: (role: "img", "aria-label": "Pseudo-code of the algorithm"), html.frame(block(width: 12cm, {
    set text(font: serif-font, size: 10pt)
    show math.equation: set text(font: math-font)
    pseudocode-list(..args)
  })))
} else { pseudocode-list }

//-- margin notes (in HTML: a sidenote span, and a plain figure)
#let note = if html-export {
  (..args) => html.span(class: "marginnote", args.pos().first())
} else {
  note.with(counter: none, text-style: (size: 8pt, style: "normal", weight: "regular"))
}

#let notefigure = if html-export {
  (content, ..args) => figure(
    html.div(class: "notefigure", content),
    ..args.named().pairs().filter(((k, _)) => k in ("caption", "kind", "supplement", "numbering")).to-dict(),
  )
} else { notefigure.with(
  // dy: 20pt,
  show-caption: (number, caption) => {
    text(size: 8pt, style: "normal", weight: "regular")[
      #number
      *#caption.supplement #caption.counter.display(caption.numbering)*:
      #caption.body
    ]
  },
) }

//-- minitoc for each chapter (with optional YouTube link)
#let minitoc(toc, youtube: none) = note(dy:17pt)[
  #showybox(
    frame: (
      // body-color: rgb("#3c7e43").lighten(80%),
      body-color: olive.lighten(80%),
      inset: 5pt,
      thickness: 0pt,
      // shadow: (
      //   offset: 3pt,
      // ),
    ),
    {
      //-- the margin minitoc shows the "margintoc" title of a `flex-heading`
      //-- section (the heading body itself holds the printed title instead, so
      //-- that the PDF bookmarks work: see `flex-heading` above)
      show outline.entry: it => {
        let title = flex-minitoc-title(it.element.body)
        if title == none {
          it
        } else {
          link(
            it.element.location(),
            //-- `tbtemplate` sets the mono font on all links (`show link`);
            //-- outline entries must keep the body font, otherwise they are too
            //-- wide and wrap. The built-in outline show rule escapes that rule,
            //-- so it must be undone explicitly here.
            text(
              font: serif-font,
              it.indented(
                it.prefix(),
                title
                  + " "
                  + box(width: 1fr, it.fill)
                  + " "
                  + "\u{2060}"
                  + it.page(),
              ),
            ),
          )
        }
      }
      toc
    },
  )
  #if youtube != none {
    showybox(
      frame: (
        body-color: olive.lighten(20%),
        inset: 12pt,
        thickness: 0pt,
      ),
      body-style: (
        align: center,
        color: white,
      ),
     [#show link: set text(fill: white)
      #box(baseline: 0.25em, image("misc/youtube.svg", height: 8pt))
      #h(5pt)
      #link(youtube, youtube.replace("https://", ""))]
    )
  }
]

//-- the custom boxes in the text
//-- NB: they are figures (placement: auto) so that they float, but with their
//-- own kind and numbering: none, so that they do not consume a number in the
//-- sequence of the figures of the chapter (hence no gaps in the numbering).
#let box-practice(title, body) = figure(
  kind: "practicebox",
  numbering: none,
  placement: auto,
)[
  #showybox(
    frame: (
      border-color: orange.darken(50%),
      title-color: orange.lighten(20%),
      body-color: orange.lighten(85%),
    ),
    title-style: (
      color: white,
      weight: "bold",
    ),
    shadow: (
      offset: 1pt,
    ),
    title: hi("cog", solid: false) + " " + text(font: sans-font)[#title],
    body,
  )
]
#let box-toread(title, body) = figure(
  kind: "toreadbox",
  numbering: none,
  placement: auto,
)[
  #showybox(
    frame: (
      border-color: blue.darken(50%),
      title-color: blue.lighten(20%),
      body-color: blue.lighten(95%),
    ),
    title-style: (
      color: white,
      weight: "bold",
    ),
    shadow: (
      offset: 1pt,
    ),
    title:  hi("arrow-top-right-on-square") + " " + text(font: sans-font)[#title],
    body,
  )
]
#let box-info(title, body) = figure(
  kind: "infobox",
  numbering: none,
  // placement: auto,
)[
  #showybox(
    frame: (
      border-color: olive.darken(50%),
      title-color: olive.lighten(20%),
      body-color: olive.lighten(95%),
    ),
    title-style: (
      color: white,
      weight: "bold",
    ),
    shadow: (
      offset: 1pt,
    ),
    title: hi("information-circle", solid: false) + " " + title,
    body,
  )
]

//-- HTML versions of the minitoc and of the boxes: plain elements, styled by
//-- the CSS of the website (docs/assets/css/book.css)
#let minitoc = if html-export {
  //-- the HTML pages show the ToC of the chapter in their left column (see
  //-- `chapter-toc` in terrainbook-html.typ), with the link to the video
  (toc, youtube: none) => [#metadata(youtube)<chapter-video>]
} else { minitoc }
#let html-box(class, title, body) = html.div(class: "box " + class, {
  html.div(class: "box-title", title)
  body
})
#let box-practice = if html-export { html-box.with("box-practice") } else { box-practice }
#let box-toread = if html-export { html-box.with("box-toread") } else { box-toread }
#let box-info = if html-export { html-box.with("box-info") } else { box-info }

//-- vertical space around lists: applied to top-level lists only
//-- (a plain `show list: v(1.5em) + it + v(1.5em)` would also space out nested lists)
#let list-depth = state("list-depth", 0)
#let spaced-list(it) = context {
  let d = list-depth.get()
  if d == 0 {
    list-depth.update(d + 1)
    v(1.5em, weak: true) + it + v(1.5em, weak: true) + context {
      list-depth.update(d)
      none
    }
  } else {
    it
  }
}


//-- vertical bar used in the running header (as in the kaobook class).
//-- It is 18mm tall and sits on the text baseline (1mm below it), so its top
//-- is level with the top of the page. It is zero-width, so it does not affect
//-- the layout of the header.
#let header-bar(
  height: 18mm,
  depth: 1mm,
  stroke: 0.6pt,
) = box(
  height: height,
  baseline: depth,
  line(stroke: stroke, length: height, angle: 90deg),
)

//-- references to equations render as "Equation 9.1" (the number displayed on
//-- the equation itself keeps its parentheses); the chapter prefix is the
//-- numbering of the nearest chapter heading, so it is "D.1" in the appendices
//-- and stays correct in cross-chapter references
#let equation-ref(it) = {
  let el = it.element
  if el != none and el.func() == math.equation {
    context {
      let loc = el.location()
      let eq = counter(math.equation).at(loc).first()
      let chap = counter(heading).at(loc).first()
      let heads = query(heading.where(level: 1).before(loc))
      let style = if heads.len() > 0 { heads.last().numbering } else { none }
      let pat = if type(style) == str { style.split(".").first() } else { "1" }
      link(it.target, [Equation~#numbering(pat, chap).#eq])
    }
  } else {
    it
  }
}

#let tbtemplate(
  title: "Computational modelling of terrains",
  version: "",
  cover: false, 
  body,
) = {

  if cover == true {
    page(
      width: 210mm,
      height: 297mm,
      margin: 0pt,
    )[
      #image(
        "./cover/cover_front.pdf",
        page: 1,
        width: 100%,
        height: 100%,
        fit: "contain",
      )
    ]
    pagebreak()
    pagebreak()
  }
  
  set page(
    numbering: "i",
  )

  set text(
    font: serif-font,
    size: 10pt,
  )
  set par(
    justify: true,
    leading: 0.60em,
  )

  show heading: set text(font: sans-font, number-type: "lining", weight: "bold")
  show heading.where(level: 1): it => counter(figure.where(kind: image)).update(0) + it
  show heading.where(level: 1): it => counter(figure.where(kind: table)).update(0) + it
  //-- generic level-1 headings (front matter: Preface, Contents). Chapters override
  //-- this in `main-matter` with the chapter-opening grid.
  show heading.where(level: 1): it => {
    set par(justify: false)
    pagebreak(weak: true, to: "odd")
    align(left, text(font: sans-font, number-type: "lining", hyphenate: false, weight: "bold", size: 18pt, it))
    v(2em)
  }
  show heading.where(level: 2): it => {
    v(3em, weak: true)
    text(font: sans-font, number-type: "lining", size: 14pt, weight: "bold", it)
    v(2em, weak: true)
  }
  show heading.where(level: 3): it => {
    v(3em, weak: true)
    text(font: sans-font, number-type: "lining", size: 12pt, it)
    v(1.5em, weak: true)
  }
  show heading.where(level: 4): it => {
    let title = it.body
    v(1em)
    text(font: sans-font, number-type: "lining", weight: "bold")[#title.] + h(0.8em)
  }

  //-- figures
  // show figure.where(kind: image): set figure(numbering: figure-numbering)
  show figure.caption.where(position: bottom): note.with(
     counter: none, shift: "avoid", keep-order: true
  )
  
  //-- tables
  set table(
    inset: 3pt,
    stroke: none,
  )
  set table.hline(stroke: 0.5pt)
  set table.vline(stroke: 0.5pt)
 
  
  // show heading.where(level: 1): it => pagebreak(weak: true, to: "odd") + it.body
  // show heading.where(level: 1): it => align(right, text(font: sans-font, hyphenate: false, weight: "bold", size: 18pt, it)) + v(2em)
  
  //-- math
  show math.equation: set text(font: math-font)
  show ref: equation-ref

  //-- raw font
  show raw: set text(font: mono-font)
  show raw.where(block: false): set text(size: 1em / 0.8)

  // Set link style
  // TODO: remove colour for links
  // show link: it => highlight(fill: olive.lighten(90%), text(font: mono-font, it))
  // show link: it => text(fill: rgb("#3087b3"), font: mono-font, it)
  // show link: it => text(font: mono-font, it)
  // show ref: set text(blue)


  set list(indent: 1em, tight: true)
  set enum(indent: 1em, tight: true)
  set terms(indent: 1em)
  show list: spaced-list
  show enum: spaced-list
  show terms: spaced-list

  show quote: it => v(1.5em, weak: true) + pad(left: 2em, right: 2em, it) + v(1.5em, weak: true)

  //-- figure caption in the margin + Figure 1.2: in bold
  set figure(gap: 0.55em) // neccessary in both cases
  set figure.caption(position: bottom)
  //-- captions of wide figures (inside #wideblock) are placed under the figure (in flow),
  //-- because the figure occupies the margin where the note would be placed
  show figure.caption: it => context {
    if in-wideblock.get() {
      align(left, text(size: 8pt, style: "normal", weight: "regular")[
        *#it.supplement #it.counter.display(it.numbering)*: #it.body 
      ])
    } else {
      note(
        alignment: "bottom",
        counter: none,
        shift: "avoid",
        keep-order: true,
      )[*#it.supplement #it.counter.display(it.numbering)*: #it.body]
    }
  }

  // Title page: unnumbered, and reset counter so next page is I
  if title != none {
    [
      #set page(numbering: none)
      #counter(page).update(0)
      #align(center)[
        #v(5cm)
        #text(font: sans-font, size: 20pt, weight: "bold", title)
        // #title \
        #grid(
          columns: (5cm, 5cm),
          inset: 5pt,
          text(font: sans-font, size: 1.2em, "Hugo Ledoux"),
          text(font: sans-font, size: 1.2em, "Ken Arroyo Ohori"),
          text(font: sans-font, size: 1.2em, "Ravi Peters"),
          text(font: sans-font, size: 1.2em, "Maarten Pronk"),
        )
        #v(5mm)
        #text(font: mono-font, size: 10pt, [v#version])
      ]
      // #pagebreak()
    ]
  }
  body

  if cover == true {
    //-- make sure the back cover ends up on a left (even) page
    set page(numbering: none)
    pagebreak(to: "even")
    page(
      width: 210mm,
      height: 297mm,
      margin: 0pt,
    )[
      #image(
        "./cover/cover_back.pdf",
        page: 1,
        width: 100%,
        height: 100%,
        fit: "contain",
      )
    ]
  }
}

// Front matter: Roman numerals, remember last page via metadata
#let front-matter(body) = {
  set page(numbering: "i")
  counter(page).update(1)
  body
  // // store the last front-matter page number
  // context [#metadata(counter(page).get()) <front-matter>]
}

// Main matter: Arabic numerals from 1
#let main-matter(body) = {
  //-- header
  //-- the header is built by hand (instead of with marginalia.header()) so that the
  //-- padding into the margins and the content are computed in the same context:
  //-- otherwise the padding can be computed with the other page parity, shifting the
  //-- whole header line inwards by one margin (this happened on p.18 of ch.3).
  //-- NB: the margin geometry must match the marginalia.setup below.
  set page(header: context {
    let inner = (far: 10mm, width: 5mm, sep: 5mm)
    let outer = (far: 15mm, width: 50mm, sep: 5mm)
    let is-odd = calc.odd(here().page())
    let (leftm, rightm) = if is-odd { (inner, outer) } else { (outer, inner) }
    let title = if is-odd { hydra(1) } else { hydra(2) }
    if not (is-odd and title == none) {
      set text(size: 10pt, style: "italic")
      let number = box(
        width: 7mm,
        align(if is-odd { left } else { right }, counter(page).display()),
      )
      //-- the page number and the title are both 3mm away from the vertical bar
      let group = if is-odd {
        title + h(3mm) + header-bar() + h(3mm) + number
      } else {
        number + h(3mm) + header-bar() + h(3mm) + title
      }
      pad(
        left: -(leftm.width + leftm.sep),
        right: -(rightm.width + rightm.sep),
        align(if is-odd { right } else { left }, group),
      )
    }
  })
  set page(numbering: "1", number-align: center + top)
  
  counter(page).update(1)
  set heading(numbering: "1.1")
  set figure(numbering: dependent-numbering("1.1"))
  set math.equation(numbering: dependent-numbering("(1.1)"))
  show heading: reset-counter(
    counter(figure.where(kind: image)),
  )
  show heading: reset-counter(
    counter(figure.where(kind: table)),
  )
  show heading: reset-counter(
    counter(math.equation),
  )
  counter(heading).update(0)

  show heading.where(level: 1): set heading(supplement: [Chapter])
  
  show: marginalia.setup.with(
    // A4: 210mm x 297mm
    inner: (far: 10mm, width: 5mm, sep: 5mm),
    outer: (far: 15mm, width: 50mm, sep: 5mm),
    // main text is 120mm
    // inner: (far: 15mm, width: 0mm, sep: 5mm),
    // outer: (far: 15mm, width: 50mm, sep: 5mm),
    top: 2.5cm,
    bottom: 2.5cm,
    book: true,
    clearance: 12pt,
  )
  show heading.where(level: 1): it => {
    set par(justify: false)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    pagebreak(weak: true, to: "odd")
    block(
      width: 100%,
      below: 2em,
      grid(
        columns: (120mm, 5mm, 1fr),
        align: (right, center, left),
        place(
          bottom+right,
  			  text(
            font: sans-font,
            size: 2.0em,
  					it.body
  			  )
        ),
        move(dy:3mm, line(stroke: 0.9pt, start: (0mm, 20mm), end: (0mm, -50mm))), 
        place(
          bottom+left,
          text(
    				size: 6em,
    				// weight: "semibold",
    				// style: "italic",
    				fill: luma(20%),
    				counter(heading).display(),
    			)
        )
      )
    )
  }  
  // --
  // show: marginalia.show-frame
  //--
  body
}

// Back matter: Roman numerals continuing from front matter
#let back-matter(body) = {
  set page(numbering: "1", number-align: center + top)
  // set heading(numbering: none)
  // counter(heading).update(0)
  set page(
    header: none
  )
  body
}
