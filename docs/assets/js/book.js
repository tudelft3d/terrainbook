// Book chapters in HTML (see terrainbook-html.typ and book.css):
// - margin notes: on narrow screens (and when printing) there is no margin,
//   and a note is shown after its paragraph (not in the middle of a sentence)
// - figures: click on a figure (or press Enter on it) to see it as large as
//   the window, with its caption. The left/right arrow keys (or the buttons,
//   or swiping) go to the previous/next figure of the page. Click on the
//   figure, or press Escape, to close it.
document.addEventListener("DOMContentLoaded", () => {
  marginNotes();
  lightbox();
  anchors();
  tableExpand();
});

function anchors() {
  // the anchors of the headings (see terrainbook-html.typ and book.css): a
  // click copies the deep link of the section to the clipboard, and shows it
  // in the address bar (no jump: the reader is already looking at the heading)
  for (const a of document.querySelectorAll("main .hanchor")) {
    a.addEventListener("click", (e) => {
      e.preventDefault();
      history.replaceState(null, "", a.getAttribute("href"));
      navigator.clipboard?.writeText(location.href);
      const icon = a.innerHTML; // the svg of the icon, restored after the tick
      a.textContent = "✓";
      a.classList.add("copied");
      setTimeout(() => {
        a.innerHTML = icon;
        a.classList.remove("copied");
      }, 800);
    });
  }
}

function tableExpand() {
  // tables that are wider than their column (the wide blocks of the PDF stay
  // in the text column in HTML) get a small button, top right: the table opens
  // in the lightbox at its natural width, scrollable, with its caption below.
  // The button is only there when the table really overflows (checked again on
  // resize, and when the fonts are loaded, as they change the table widths)
  const figures = [...document.querySelectorAll("main figure")].filter((f) => f.querySelector("table"));
  if (figures.length === 0) return;

  const dialog = document.createElement("dialog");
  dialog.className = "lightbox tablebox";
  dialog.tabIndex = -1;
  const wrap = document.createElement("div");
  wrap.className = "tablewrap";
  const caption = document.createElement("div");
  caption.className = "caption";
  caption.id = "tablebox-caption";
  dialog.setAttribute("aria-labelledby", caption.id);
  const close = document.createElement("button");
  close.type = "button";
  close.className = "close";
  close.setAttribute("aria-label", "Close");
  close.textContent = "×";
  dialog.append(wrap, caption, close);
  document.body.append(dialog);
  // a click outside the table (or on ×) closes; a click in the table does not
  // (the reader may be selecting its text)
  dialog.addEventListener("click", () => dialog.close());
  wrap.addEventListener("click", (e) => e.stopPropagation());
  close.addEventListener("click", (e) => {
    e.stopPropagation();
    dialog.close();
  });

  const icon =
    '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M15 3h6v6m0-6-8 8M9 21H3v-6m0 6 8-8" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>';

  const setup = (figure) => {
    const table = figure.querySelector("table");
    const src = figure.querySelector(":scope > figcaption");
    const btn = document.createElement("button");
    btn.type = "button";
    btn.className = "expand";
    btn.setAttribute("aria-label", "View the table full size");
    btn.title = "See the table full size";
    btn.innerHTML = icon;
    btn.addEventListener("click", () => {
      // the clone must not duplicate the ids of the original table
      const clone = table.cloneNode(true);
      clone.removeAttribute("id");
      for (const el of clone.querySelectorAll("[id]")) el.removeAttribute("id");
      wrap.replaceChildren(clone);
      caption.replaceChildren();
      if (src) caption.append(...[...src.childNodes].map((n) => n.cloneNode(true)));
      dialog.showModal();
      dialog.focus();
    });
    const update = () => {
      const overflows = table.scrollWidth > figure.clientWidth;
      if (overflows && !btn.isConnected) {
        figure.classList.add("expandable");
        figure.append(btn);
      } else if (!overflows && btn.isConnected) {
        btn.remove();
        figure.classList.remove("expandable");
      }
    };
    update();
    window.addEventListener("resize", update);
    document.fonts?.ready?.then(update);
  };
  for (const figure of figures) setup(figure);
}

function marginNotes() {
  // each note, with a (hidden) mark at its place in the text, and the block
  // (paragraph, list item...) it is in
  const notes = [...document.querySelectorAll("main .marginnote")].map((note) => {
    const mark = document.createElement("span");
    mark.hidden = true;
    note.before(mark);
    return { note, mark, block: note.parentElement.closest("p, li, dd, dt, figcaption, td, th") };
  });
  if (notes.length === 0) return;

  const place = (afterBlocks) => {
    let previous = { block: null, note: null }; // several notes of a block keep their order
    for (const { note, mark, block } of notes) {
      if (afterBlocks && block) {
        (previous.block === block ? previous.note : block).after(note);
        previous = { block, note };
      } else {
        mark.after(note);
      }
    }
  };
  // NB: the same width as in book.css
  const narrow = window.matchMedia("screen and (max-width: 1152px)");
  const update = () => place(narrow.matches);
  narrow.addEventListener("change", update);
  window.addEventListener("beforeprint", () => place(true));
  window.addEventListener("afterprint", update);
  update();
}

function lightbox() {
  const images = [...document.querySelectorAll("main figure img")];
  if (images.length === 0) return;

  const dialog = document.createElement("dialog");
  dialog.className = "lightbox";
  // the dialog itself takes the focus when it opens (not its first button)
  dialog.tabIndex = -1;
  const large = document.createElement("img");
  const caption = document.createElement("div");
  caption.className = "caption";
  caption.id = "lightbox-caption";
  dialog.setAttribute("aria-labelledby", caption.id);
  const button = (cls, label, text) => {
    const b = document.createElement("button");
    b.type = "button";
    b.className = cls;
    b.setAttribute("aria-label", label);
    b.textContent = text;
    return b;
  };
  const prev = button("prev", "Previous figure", "‹");
  const next = button("next", "Next figure", "›");
  dialog.append(large, caption, prev, next);
  document.body.append(dialog);

  // the caption of the figure of an image, and for an image in a grid (a
  // subfigure) also its own label, eg "(a) radius count"
  const describe = (img) => {
    const cell = img.closest(".grid > div");
    const figure = (cell || img).closest("figure");
    const main = figure && figure.querySelector(":scope > figcaption");
    const number = main && main.textContent.match(/^\s*((Figure|Table|Algorithm)\s+[A-Z0-9.]+)/);
    return {
      label: cell ? cell.textContent.trim() : "",
      main,
      name: number ? number[1] : "figure",
    };
  };
  const paragraph = (cls, nodes) => {
    const p = document.createElement("p");
    if (cls) p.className = cls;
    p.append(...nodes);
    return p;
  };

  let current = 0;
  const show = (i) => {
    current = i;
    const img = images[i];
    large.src = img.currentSrc || img.src;
    large.alt = img.alt;
    const { label, main } = describe(img);
    caption.replaceChildren();
    if (label) caption.append(paragraph("label", [label]));
    if (main) caption.append(paragraph(null, [...main.childNodes].map((n) => n.cloneNode(true))));
    prev.hidden = i === 0;
    next.hidden = i === images.length - 1;
    // a button that is hidden loses the focus: the dialog takes it back
    if (dialog.open && !dialog.contains(document.activeElement)) dialog.focus();
  };
  const step = (d) => {
    const i = current + d;
    if (i >= 0 && i < images.length) show(i);
  };

  images.forEach((img, i) => {
    // for screen readers: a button with the name of the figure
    const { label, name } = describe(img);
    const text = [name, label].filter((t) => t).join(" ");
    if (!img.alt) img.alt = text;
    img.setAttribute("role", "button");
    img.setAttribute("aria-label", "Enlarge " + text);
    img.classList.add("zoomable");
    img.tabIndex = 0;
    img.title = "Click to enlarge";
    const open = () => {
      show(i);
      dialog.showModal();
      dialog.focus();
    };
    img.addEventListener("click", open);
    img.addEventListener("keydown", (e) => {
      if (e.key === "Enter" || e.key === " ") {
        e.preventDefault();
        open();
      }
    });
  });

  prev.addEventListener("click", (e) => {
    e.stopPropagation();
    step(-1);
  });
  next.addEventListener("click", (e) => {
    e.stopPropagation();
    step(1);
  });
  // a click on the caption (eg to select text) does not close, except on a
  // link, which is then followed
  let followingLink = false;
  caption.addEventListener("click", (e) => {
    if (e.target.closest("a")) followingLink = true;
    else e.stopPropagation();
  });
  dialog.addEventListener("click", () => dialog.close());
  // the arrow keys, wherever the focus is
  document.addEventListener("keydown", (e) => {
    if (!dialog.open) return;
    if (e.key === "ArrowLeft") {
      e.preventDefault();
      step(-1);
    } else if (e.key === "ArrowRight") {
      e.preventDefault();
      step(1);
    }
  });
  // touch screens: swipe left/right for the next/previous figure (with one
  // finger, and not when zoomed in, where one finger moves the view)
  const zoomed = () => window.visualViewport && window.visualViewport.scale > 1.01;
  let touch = null;
  dialog.addEventListener(
    "touchstart",
    (e) => {
      touch = e.touches.length === 1 && !zoomed() ? { x: e.touches[0].clientX, y: e.touches[0].clientY } : null;
    },
    { passive: true },
  );
  dialog.addEventListener("touchend", (e) => {
    if (!touch || zoomed()) return;
    const dx = e.changedTouches[0].clientX - touch.x;
    const dy = e.changedTouches[0].clientY - touch.y;
    touch = null;
    if (Math.abs(dx) > 50 && Math.abs(dx) > 2 * Math.abs(dy)) {
      e.preventDefault(); // no click, which would close the figure
      step(dx < 0 ? 1 : -1);
    }
  });
  // back on the page: at the figure seen last (but not when a link of the
  // caption is followed: the page goes to its target)
  dialog.addEventListener("close", () => {
    if (!followingLink) images[current].focus();
    followingLink = false;
  });
}
