//-- HTML version of the book, for the website: one HTML page per chapter.
//-- Typst >= 0.15 (bundle export). Build it with `./build-html.sh`, which
//-- writes the pages (and their figures) in `docs/book/`.
//--
//-- `--input html=true` switches the helpers of `template.typ` (margin notes,
//-- notefigures, wideblocks, boxes, minitoc) to plain HTML elements.
//-- The pages use the layout and the CSS of the website (`docs/`), plus
//-- `docs/assets/css/book.css` for the book-specific elements.

#import "template.typ": *

#assert(html-export, message: "compile with `--input html=true`")

#let repo = "https://github.com/tudelft3d/terrainbook"

//-- (output file, source file, label of its level-1 heading)
#let front = (
  ("preface.html", "front-back/preface.typ", none),
)
#let chapters = (
  ("whatisterrain.html", "whatisterrain/whatisterrain.typ", <chap:whatisterrain>),
  ("acquisition.html", "acquisition/acquisition.typ", <chap:acquisition>),
  ("gdem.html", "gdem/gdem.typ", <chap:gdem>),
  ("dtvd.html", "dtvd/dtvd.typ", <chap:dtvd>),
  ("interpol.html", "interpol/interpol.typ", <chap:interpol>),
  ("kriging.html", "kriging/kriging.typ", <chap:kriging>),
  ("conversion.html", "conversion/conversion.typ", <chap:conversion>),
  ("topofeatures.html", "topofeatures/topofeatures.typ", <chap:topofeatures>),
  ("visualisation.html", "visualisation/visualisation.typ", <chap:vis>),
  ("visibility.html", "visibility/visibility.typ", <chap:visibility>),
  ("runoff.html", "runoff/runoff.typ", <chap:runoff>),
  ("pcprocessing.html", "pcprocessing/pcprocessing.typ", <chap:pcprocessing>),
  ("massive.html", "massive/massive.typ", <chap:massive>),
  ("spatialextent.html", "spatialextent/spatialextent.typ", <chap:spatialextent>),
  ("bathymetry.html", "bathymetry/bathymetry.typ", <chap:bathymetry>),
)
#let appendices = (
  ("pcformats.html", "appendices/pcformats/pcformats.typ", <app:pcformats>),
  ("ahn.html", "appendices/ahn/ahn.typ", <app:ahn>),
  ("normalplane.html", "appendices/normalplane/normalplane.typ", <app:normalplane>),
  ("equations.html", "appendices/equations/equations.typ", <app:equations>),
)
#let bib-file = "references.html"

//-- plain text of some content (for the <title> of the pages)
#let plain(it) = {
  if type(it) == str { it }
  else if it.has("text") { it.text }
  else if it.has("children") { it.children.map(plain).join() }
  else if it.has("body") { plain(it.body) }
  else if it == [ ] { " " }
  else { "" }
}

//-- a show rule that only applies in HTML, not inside `html.frame` (which is
//-- laid out as in the PDF)
#let in-html(f) = it => context if target() == "html" { f(it) } else { it }

//-- the layout of the website (docs/_layouts/default.html)
#let site-page(title, nav: none, body) = html.html(lang: "en", {
  html.head({
    html.meta(charset: "utf-8")
    html.meta(name: "viewport", content: "width=device-width, initial-scale=1")
    html.elem("title", title)
    html.link(rel: "stylesheet", href: "../assets/css/style.css")
    html.link(rel: "stylesheet", href: "../assets/css/book.css")
  })
  html.body(class: "book", html.div(class: "wrapper", {
    html.header({
      html.a(href: "../", html.img(src: "../assets/img/cover.png", alt: "Logo"))
      html.ul(class: "downloads", {
        html.li(html.a(href: repo + "/releases/latest/download/terrainbook.pdf")[download #html.strong[latest PDF]])
        html.li(html.a(href: repo)[Typst #html.strong[source]])
        html.li(html.a(href: "../videos")[YouTube #html.strong[videos]])
      })
      if nav != none { html.nav(class: "booknav", nav) }
    })
    html.section(body)
    html.footer(html.p(html.small[
      #html.a(rel: "license", href: "http://creativecommons.org/licenses/by/4.0/", html.img(
        alt: "Creative Commons Licence",
        style: "border-width:0",
        src: "https://i.creativecommons.org/l/by/4.0/80x15.png",
      ))
      #linebreak()
      This book is licensed under a #html.a(rel: "license", href: "http://creativecommons.org/licenses/by/4.0/")[Creative Commons Attribution 4.0 International License].
    ]))
  }))
})

//-- figures: written as separate files in `img/` (inlined, they would make pages
//-- of tens of MB). PNG/JPG/SVG files are copied; PDF figures are rendered by
//-- Typst to SVG, or to PNG for those listed in `--input png-pdfs=a.pdf,b.pdf`
//-- (the PDFs that embed raster images, which are huge as SVG, see build-html.sh)
#let png-pdfs = sys.inputs.at("png-pdfs", default: "").split(",").filter(p => p != "")

//-- "a/./b/../c.pdf" -> "a/c.pdf"
#let normalize(path) = {
  let parts = ()
  for p in path.split("/") {
    if p in (".", "") { continue }
    if p == ".." and parts.len() > 0 {
      let _ = parts.pop()
      continue
    }
    parts.push(p)
  }
  parts.join("/")
}

//-- show rule for the images of a chapter whose source file is in `dir`
#let html-image(dir, it) = {
  if type(it.source) != str { return it } //-- eg icons: kept inline
  let src = normalize(dir + "/" + it.source)
  let pg = it.at("page", default: 1)
  let out = "img/" + if lower(src).ends-with(".pdf") {
    src.slice(0, -4) + (if pg != 1 { "-" + str(pg) }) + (if src in png-pdfs { ".png" } else { ".svg" })
  } else { src }
  let style = ("display: block",)
  for (k, v) in (("width", it.at("width", default: auto)), ("height", it.at("height", default: auto))) {
    if type(v) in (ratio, length) { style.push(k + ": " + repr(v)) }
  }
  [#metadata((src: src, out: out, page: pg))<html-image>]
  let alt = it.at("alt", default: none)
  html.img(src: out, alt: if alt == none { "" } else { alt }, loading: "lazy", style: style.join("; "))
}

//-- link to a chapter with its title, eg "2 Acquisition of elevation measurements"
#let chapter-link(lbl) = context {
  let h = query(lbl).first()
  link(lbl, {
    if h.numbering != none { numbering(h.numbering, ..counter(heading).at(h.location())) + " " }
    h.body
  })
}

//-- one page of the book
#let book-page(file, src, lbl, prev: none, next: none, title: none) = {
  let title = if title != none { title } else { context plain(query(lbl).first().body) }
  document(file, site-page(
    title,
    nav: {
      //-- the home page of the website lists the chapters
      html.p(html.a(href: "../")[Contents])
      let nav-link(it) = if type(it) == label { chapter-link(it) } else { it }
      if prev != none { html.p[← #nav-link(prev)] }
      if next != none { html.p[→ #nav-link(next)] }
    },
    {
      show image: in-html(html-image.with(src.split("/").slice(0, -1).join("/")))
      include src
    },
  ))
}

//-- numbering, as in `main-matter` of the template
#set heading(numbering: "1.1")
#show heading.where(level: 1): set heading(supplement: [Chapter])
#set figure(numbering: dependent-numbering("1.1"))
#set math.equation(numbering: dependent-numbering("(1.1)"))
#show heading: reset-counter(counter(figure.where(kind: image)))
#show heading: reset-counter(counter(figure.where(kind: table)))
#show heading: reset-counter(counter(math.equation))
#show ref: equation-ref

//-- elements that HTML export does not support (it drops them with their
//-- content): keep the content only. Not inside `html.frame` (pseudo-code),
//-- which is laid out as in the PDF (see `in-html`).
#show place: in-html(it => it.body)
#show align: in-html(it => it.body)
#show pad: in-html(it => it.body)
#show columns: in-html(it => it.body)

//-- grids (subfigures) become CSS grids
#let css-track(t) = if type(t) in (fraction, ratio, length) { repr(t) } else { "auto" }
#show grid: in-html(it => {
  let cols = if type(it.columns) == int { range(it.columns).map(_ => auto) } else { it.columns }
  let cell(c) = if c.func() == grid.cell {
    let span = c.at("colspan", default: 1)
    html.div(..if span > 1 { (style: "grid-column: span " + str(span)) }, c.body)
  } else if c.func() in (grid.header, grid.footer) {
    c.children.map(cell).join()
  } else if c.func() in (grid.hline, grid.vline) {
    none
  } else {
    html.div(c)
  }
  html.div(
    class: "grid",
    style: "grid-template-columns: " + cols.map(css-track).join(" "),
    it.children.map(cell).join(),
  )
})

//-- MathML has no equation numbers: add them
#show math.equation.where(block: true): it => {
  if it.numbering == none { return it }
  html.div(class: "equation", {
    it
    html.span(class: "eqno", context counter(math.equation).display(it.numbering))
  })
}

//-- the pages ----------------------------------------------------------------

//-- front matter (unnumbered)
#[
  #set heading(numbering: none)
  #for (file, src, _) in front {
    book-page(file, src, none, title: "Preface", next: chapters.first().at(2))
  }
]

//-- chapters
#counter(heading).update(0)
#for (i, (file, src, lbl)) in chapters.enumerate() {
  book-page(
    file, src, lbl,
    prev: if i > 0 { chapters.at(i - 1).at(2) } else { link(front.first().first())[Preface] },
    next: chapters.at(i + 1, default: appendices.first()).at(2),
  )
}

//-- appendices
#[
  #set heading(numbering: "A.1")
  #set figure(numbering: dependent-numbering("A.1"))
  #set math.equation(numbering: dependent-numbering("(A.1)"))
  #counter(heading).update(0)
  #for (i, (file, src, lbl)) in appendices.enumerate() {
    book-page(
      file, src, lbl,
      prev: if i > 0 { appendices.at(i - 1).at(2) } else { chapters.last().at(2) },
      next: appendices.at(i + 1, default: (none, none, none)).at(2),
    )
  }
]

//-- bibliography
#document(bib-file, site-page("Bibliography", nav: html.p(html.a(href: "../")[Contents]), {
  bibliography("./refs/tb.bib", style: "./refs/apa-annotated-bibliography_modified-HL.csl")
}))

//-- the files of the figures (each only once, they can be used several times)
#context {
  let done = ()
  for m in query(<html-image>) {
    let (src, out, page: pg) = m.value
    if out in done { continue }
    done.push(out)
    if lower(src).ends-with(".pdf") {
      document(out, {
        set page(width: auto, height: auto, margin: 0pt)
        image(src, page: pg)
      })
    } else {
      asset(out, read(src, encoding: none))
    }
  }
}
