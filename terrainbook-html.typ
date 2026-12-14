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

//-- the layout of the website (docs/_layouts/default.html), with in the left
//-- column the title of the book (a link to the home page, which lists the
//-- chapters), its links, and `side` (the navigation and the ToC of the chapter)
#let site-page(title, side: none, body) = html.html(lang: "en", {
  html.head({
    html.meta(charset: "utf-8")
    html.meta(name: "viewport", content: "width=device-width, initial-scale=1")
    html.elem("title", title)
    html.link(rel: "stylesheet", href: "../assets/css/style.css")
    html.link(rel: "stylesheet", href: "../assets/css/book.css")
    //-- click on a figure to see it larger
    html.script(src: "../assets/js/book.js", defer: true)
  })
  html.body(class: "book", {
    //-- for keyboards: straight to the text (shown only when it has the focus)
    html.a(class: "skip", href: "#content")[Skip to the text]
    html.div(class: "wrapper", {
      html.header({
        html.p(class: "booktitle", html.a(href: "../")[Computational modelling of terrains])
        html.p(class: "booklinks", {
          html.a(href: repo + "/releases/latest/download/terrainbook.pdf")[PDF]
          " · "
          html.a(href: repo)[source]
          " · "
          html.a(href: "../videos")[videos]
        })
        side
      })
      html.main(id: "content", body)
      html.footer(html.p(html.small[
        #html.a(rel: "license", href: "http://creativecommons.org/licenses/by/4.0/", html.img(
          alt: "Creative Commons Licence",
          style: "border-width:0",
          src: "https://i.creativecommons.org/l/by/4.0/80x15.png",
        ))
        #linebreak()
        This book is licensed under a #html.a(rel: "license", href: "http://creativecommons.org/licenses/by/4.0/")[Creative Commons Attribution 4.0 International License].
      ]))
    })
  })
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

//-- CSS value of a Typst size (eg `80%`, `5cm`, `1fr`), none for `auto`.
//-- NB: the sizes of elements are `relative` (`80%` is stored as `80% + 0pt`)
#let css-length(l) = {
  if l.em == 0 { repr(l.abs) }
  else if l.abs == 0pt { str(l.em) + "em" }
  else { "calc(" + repr(l.abs) + " + " + str(l.em) + "em)" }
}
#let css-size(v) = {
  if type(v) == relative {
    if v.length == 0pt { repr(v.ratio) }
    else if v.ratio == 0% { css-length(v.length) }
    else { "calc(" + repr(v.ratio) + " + " + css-length(v.length) + ")" }
  } else if type(v) == length { css-length(v) }
  else if type(v) in (ratio, fraction) { repr(v) }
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
  for k in ("width", "height") {
    let v = css-size(it.at(k, default: auto))
    if v != none { style.push(k + ": " + v) }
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

//-- links to the previous/next page (labels of chapters, or content), for the
//-- left column and for the end of the page (on phones, the left column is
//-- only at the top)
#let nav-link(it) = if type(it) == label { chapter-link(it) } else { it }
#let side-nav(prev, next) = html.nav(class: "booknav", {
  //-- the home page of the website lists the chapters
  html.p(html.a(href: "../")[Contents])
  if prev != none { html.p[← #nav-link(prev)] }
  if next != none { html.p[→ #nav-link(next)] }
})
#let page-nav(prev, next) = html.nav(class: "pagenav", {
  if prev != none { html.p(class: "prev")[← #nav-link(prev)] }
  if next != none { html.p(class: "next")[#nav-link(next) →] }
})

//-- a monochrome youtube icon (no logo colours), for the video links of the
//-- sidebar: the icon is the whole link, with `Video:` dropped
#let video-icon = html.elem("svg", attrs: (viewBox: "0 0 24 24", width: "1.2em", height: "0.9em", "aria-hidden": "true"), {
  html.elem("path", attrs: (
    d: "M23.5 6.2a3 3 0 0 0-2.1-2.1C19.5 3.5 12 3.5 12 3.5s-7.5 0-9.4.6A3 3 0 0 0 .5 6.2 31 31 0 0 0 0 12a31 31 0 0 0 .5 5.8 3 3 0 0 0 2.1 2.1c1.9.6 9.4.6 9.4.6s7.5 0 9.4-.6a3 3 0 0 0 2.1-2.1A31 31 0 0 0 24 12a31 31 0 0 0-.5-5.8zM9.5 15.5v-7l6.5 3.5z",
    fill: "currentColor", "fill-rule": "evenodd",
  ))
})

//-- the ToC of the chapter with label `lbl` (its sections), and the link to its
//-- video (see `minitoc` in template.typ), for the left column. `until` is the
//-- label of the next chapter (none for the last one).
#let chapter-toc(lbl, until: none) = context {
  let in-chapter(sel) = {
    let sel = sel.after(lbl)
    if until != none { sel.before(until) } else { sel }
  }
  let sections = query(in-chapter(selector(heading.where(level: 2))))
  if sections.len() > 0 {
    html.nav(class: "toc", html.ol(for h in sections {
      //-- the short title of a `flex-heading`, as in the minitoc of the PDF
      let title = flex-minitoc-title(h.body)
      html.li(link(h.location(), {
        if h.numbering != none {
          html.span(class: "num", numbering(h.numbering, ..counter(heading).at(h.location())))
        }
        if title != none { title } else { h.body }
      }))
    }))
  }
  for m in query(in-chapter(selector(<chapter-video>))) {
    if m.value != none {
      html.p(class: "video", html.elem("a", attrs: (href: m.value), {
        video-icon
        m.value.replace("https://", "")
      }))
    }
  }
}

//-- one page of the book
#let book-page(file, src, lbl, prev: none, next: none, title: none) = {
  let title = if title != none { title } else { context plain(query(lbl).first().body) }
  document(file, site-page(
    title,
    side: {
      side-nav(prev, next)
      if lbl != none { chapter-toc(lbl, until: if type(next) == label { next }) }
    },
    {
      show image: in-html(html-image.with(src.split("/").slice(0, -1).join("/")))
      include src
      page-nav(prev, next)
    },
  ))
}

//-- numbering, as in `main-matter` of the template
#set heading(numbering: "1.1")
//-- level-4 headings are not numbered in the HTML version
#show heading.where(level: 4): set heading(numbering: none)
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
#let css-track(t) = { let s = css-size(t); if s == none { "auto" } else { s } }
#show grid: in-html(it => {
  let cols = if type(it.columns) == int { range(it.columns).map(_ => auto) } else { it.columns }
  if cols.len() == 0 { cols = (auto,) } //-- the default: one column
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
    html.div(class: "eqno", context counter(math.equation).display(it.numbering))
  })
}

//-- stable ids, for deep links: an element with a label gets that label as id,
//-- with "-" instead of ":" (eg `<sec:predicates>` -> `dtvd.html#sec-predicates`),
//-- and Typst then uses that id for its own links too. Otherwise Typst gives
//-- the ids `loc-N` (labels with ":"), which change with every edit.
//-- NB: after the rule for the equation numbers, to wrap its result
#let anchored(it) = if it.has("label") { html.div(id: str(it.label).replace(":", "-"), it) } else { it }

//-- headings: as `anchored`, but every heading also gets a stable id (a slug of
//-- its title when it has no label) and a clickable anchor, for sharing a deep
//-- link to the section (the link is revealed when the heading is hovered).
//-- NB: the heading element is kept as is (not rebuilt), so that its label
//-- survives: refs and queries (eg `query(<chap:...>)`) keep working
#let heading-slug(it) = (
  lower(plain(it.body))
    .replace(regex("[^a-z0-9]+"), "-")
    .replace(regex("-{2,}"), "-")
    .trim("-")
)
#let heading-id(it) = if it.has("label") { str(it.label).replace(":", "-") } else { heading-slug(it) }
//-- a small link icon, for the anchors of the headings (a plain SVG so that it
//-- takes the colour of the links: an emoji would ignore it)
#let anchor-icon = html.elem("svg", attrs: (viewBox: "0 0 24 24", width: "0.9em", height: "0.9em", "aria-hidden": "true"), {  html.elem("path", attrs: (
    d: "M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71",
    fill: "none", stroke: "currentColor", "stroke-width": "2",
    "stroke-linecap": "round", "stroke-linejoin": "round",
  ))
  html.elem("path", attrs: (
    d: "M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71",
    fill: "none", stroke: "currentColor", "stroke-width": "2",
    "stroke-linecap": "round", "stroke-linejoin": "round",
  ))
})

#show heading: in-html(it => context {
  let base = heading-id(it)
  let id = base
  //-- unlabelled headings with the same slug get a number (the titles can
  //-- collide, eg two sections "X of the shape" where X is math, dropped by
  //-- the slug): count the earlier headings with the same id (NB: `before()`
  //-- includes the heading itself, hence the location test)
  let same = query(selector(heading).before(it.location()))
    .filter(h => heading-id(h) == base and h.location() != it.location())
    .len()
  if same > 0 { id = base + "-" + str(same + 1) }
  html.div(id: id, class: "anchored", {
    it
    html.elem("a", attrs: (href: "#" + id, class: "hanchor", title: "Link to this section"), anchor-icon)
  })
})
#show figure: in-html(anchored)
#show math.equation.where(block: true): in-html(anchored)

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
      next: if i + 1 < appendices.len() { appendices.at(i + 1).at(2) } else { link(bib-file)[Bibliography] },
    )
  }
]

//-- bibliography
#document(bib-file, site-page("Bibliography", side: side-nav(appendices.last().at(2), none), {
  bibliography("./refs/tb.bib", style: "./refs/apa-annotated-bibliography_modified-HL.csl")
  page-nav(appendices.last().at(2), none)
}))

//-- the fonts of the book (IBM Plex, in fonts/), used by book.css
#for f in (
  "IBMPlexSerif-Regular", "IBMPlexSerif-Italic", "IBMPlexSerif-Bold", "IBMPlexSerif-BoldItalic",
  "IBMPlexSans-Regular", "IBMPlexSans-Italic", "IBMPlexSans-Bold", "IBMPlexSans-BoldItalic",
  "IBMPlexMono-Regular", "IBMPlexMono-Italic", "IBMPlexMono-Bold", "IBMPlexMono-BoldItalic",
  "IBMPlexMath-Regular",
) {
  asset("fonts/" + f + ".ttf", read("fonts/" + f + ".ttf", encoding: none))
}

//-- the files of the figures (each only once, they can be used several times)
#let max-png-width = 1600 / 192 * 1in //-- 1600 px at the `--ppi 192` of build-html.sh
#context {
  let done = ()
  for m in query(<html-image>) {
    let (src, out, page: pg) = m.value
    if out in done { continue }
    done.push(out)
    if lower(src).ends-with(".pdf") {
      //-- PNG: at most `max-png-width` wide (192 ppi of a large PDF page gives
      //-- files of several MB); SVG: at the size of the PDF
      let img = image(src, page: pg)
      let large = src in png-pdfs and measure(img).width > max-png-width
      document(out, {
        set page(width: auto, height: auto, margin: 0pt)
        if large { image(src, page: pg, width: max-png-width) } else { img }
      })
    } else {
      asset(out, read(src, encoding: none))
    }
  }
}
