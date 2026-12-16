# How to add supporting figures (optional feature)

Goal: help the document with a few well-chosen figures (SVG) **without changing what the text says**.
Never run this unless the user asked for it or accepted the offer. Default is **no figures**.

Reference examples: `examples/figure-art/bars-formal.svg` (chart from the text's own numbers).

## 0. Principles
1. **Support, never add.** A figure illustrates something the text already says. It does not introduce facts, numbers, names or claims.
2. **The user decides.** First propose, then draw only what they accept.
3. **One style per document.** Chosen once, applied to every figure (see §4).
4. **Few figures.** At most **1 per 2-3 pages** of the rendered document (`floor(pages / 2.5)`, minimum 1 if the document has 3+ pages). If there are more good spots than the limit, keep the best and mention the rest as "reserve" ideas.
5. Be honest about the medium: SVG makes diagrams, charts and illustrations, **not photographs**.

## 1. Find candidate spots
Do a **first render without figures** (step 6 of SKILL.md) so the real pages exist, then read the text looking for these signals:

| Signal in the text | Figure type | Style fit |
|---|---|---|
| Numbers compared (growth, drops, shares, prices) | **Chart** (bars, line, proportion) using only those numbers | all |
| A process, steps, a flow, a lifecycle | **Diagram** (boxes and arrows, timeline) | all |
| A concrete example, scene or story (a school, a fire, a factory) | **Illustration** of the scene | Cartoon / Detailed best |
| A structure, hierarchy or relationship between concepts | **Diagram** (tree, layers, concentric rings, cube) | all |
| An abstract definition with no example | **Visual metaphor** (as in `cover-art.md`) | all |

Skip: pages that already have a table/callout/stat block next to the spot, the cover and the index page, lists of plain facts with nothing visual, and anything where the drawing would only be decoration.
Space them out: no two figures on the same or consecutive pages unless the document is long.

## 2. Proposal format (what you show the user)
Give each proposal **enough context for the user to find the spot and understand why**: page, section, paragraph number, a short quote from the text and the idea.

```
1. Page 6 · section 3.2 "Cost", paragraph 2
   Text: «…annual savings above 1 M€ (less idle stock, automated processes…»
   → Bar chart: initial investment vs annual savings (only the figures in the text).

2. Page 9 · section 5.4, paragraph 1
   Text: «the salesperson registers the quote in the CRM; once accepted, the order is generated…»
   → Flow diagram: quote → order → warehouse → purchasing → invoice.
```

Rules for the proposal:
- **Page:** get it from the render: `swift $S/scripts/locate.swift output.pdf "phrase from the text"` → `PAGE 6  ~55% from top`. Say "page ≈ N": inserting figures can shift the pagination; the final page numbers are confirmed at delivery.
- **Paragraph:** count it from the source HTML/text within its section (1st, 2nd…). A short verbatim quote (max ~12 words) makes the spot unambiguous even if the numbering is off.
- **Type + idea** in one line, in the document's language, with the figure's *type* (chart / diagram / illustration / metaphor).
- If an idea would need data the text does not contain, **do not propose it as a chart**: propose a diagram or drop it.

Then ask (one message):
1. Which ones: all, some (by number), none, or "change idea N to …".
2. **Style** (one for the whole document): **Cartoon**, **Detailed** or **Formal**. Default: Formal for class assignments, reports and technical documents; Cartoon for informal or didactic ones. Say that the style applies to all figures.

If the user changes an idea, update that proposal and confirm only if the change is unclear. If they pick fewer than the limit, do not add more.

## 3. Draw (inline SVG)
- Wide aspect, e.g. `viewBox="0 0 600 330"` (the CSS limits height to ~78 mm and width to 78% of the text).
- **Colors only through variables, never hex.** Two families:
  - **Palette** (follow the theme): `var(--art-1)` main stroke/ink, `var(--art-2)` accent for emphasis and data. Charts, highlights and diagram boxes use these, so a blue palette gives a blue chart.
  - **Natural** (the same in every palette): `--nat-leaf`, `--nat-leaf-dark`, `--nat-fire`, `--nat-fire-hot`, `--nat-water`, `--nat-sky`, `--nat-earth`, `--nat-sun`, `--nat-smoke`, `--nat-stone`. Use them for anything that has a color of its own: trees and grass are green, fire is orange, water is blue, trunks and soil are brown. A forest must stay green and a fire orange whatever the palette is.
  - Rule of thumb: *if a person would name the color of the thing* ("green tree", "red apple"), use a natural color; if the color is just emphasis or data, use `--art-2`. Gradients and fills also go through variables (`stop-color="var(--nat-fire)"`, `fill-opacity`).
- **Text inside the figure** only for charts and diagrams (values, axis, step names), `font-family="inherit"`, `fill="var(--art-1)"`, never below ~12 units at the displayed size. Illustrations carry **no text**.
- Shape count: Formal / Cartoon 10-30, Detailed up to ~45. Few elements, clear axis, air around.
- Charts: scale proportionally to the real numbers, include the zero line, label each value **exactly as written in the text**. No decorative 3D, no invented ticks.
- Check at the end that every number in the figure appears in the text.

## 4. Styles (pick one per document; apply to every figure)

| | **Cartoon** | **Detailed** | **Formal** |
|---|---|---|---|
| Line | thick, 3-4 | thin, 1-1.5 plus hatching for texture | medium, 1.5-2 |
| Shapes | rounded, simplified, exaggerated proportions | layered, perspective, more parts | geometric, orthogonal, strict alignment |
| Fill | flat color blocks (`fill-opacity` .25-.5) | gradients (`linearGradient` with the two variables), soft shadows, overlap for depth | none or very light (`fill-opacity` .08-.2) |
| Details | few, friendly (simple faces or gestures when people appear) | many small, believable details | none, only what carries information |
| Chart look | chunky rounded bars | refined bars with gradient and subtle shadow | thin outlined bars, light axes |
| Not a photo | — | **still an illustration**; say so if the user expects photorealism | — |

**Homogeneity is mandatory.** The same line weight family, corner treatment, level of detail and palette across *all* figures. Do not mix (no cartoon forest + formal chart + detailed cliff). If the user asks to change the style of a single figure, explain it would break consistency and offer to change them all, or to keep the style and change the idea.

## 5. Insert in the HTML
After the paragraph the figure supports (never inside a list or a table):

```html
<figure class="art" data-anchor="last words of the paragraph it illustrates">
  <svg viewBox="0 0 600 330" …>…</svg>
  <figcaption data-label="Figure">What it shows, in one sentence. Source: data from section 3.2 of this document.</figcaption>
</figure>
```
- `data-anchor` is a **verbatim** phrase (≈5 words) from the end of the paragraph the figure illustrates (the one just above it). `check_figures.sh --pdf` uses it to verify figure and text end up on the same page. Give each figure its **own id prefix** for gradients/filters/`<use>` (`fire-grad`, `bars-grad`…): ids are global in the document.
- `data-label` is the word for "Figure" **in the document's language** ("Figura", "Figure", "Abbildung"…). The CSS numbers them automatically (Figure 1., Figure 2.…).
- **Caption is mandatory** and must say what the figure shows. For charts, add where the data comes from (the document itself, or the source the document already cites). For illustrations, state what it represents ("Illustration of …"). The caption never adds facts.
- If the document already cites a source URL for the data, keep it in the caption; do not invent sources.

## 6. Verify (mandatory before delivering)
1. **Safety harness.** Run it after the figures are in the body and the PDF is rendered:
   ```bash
   bash $S/scripts/check_figures.sh --in body.html --theme <theme> --pdf output.pdf
   ```
   It ends in `RESULT: OK` or `RESULT: REVIEW`. It catches elements cut off or outside the image (stroke included), overlapping or too-small text (<7 pt printed), duplicate ids, broken `url(#…)`/`<use>` references, fixed colors instead of variables, empty captions, and figures separated from their text. **Do not deliver with `REVIEW`**: fix the SVG (move/resize the offender, make the font larger, rename the id, replace the hex with a variable) and run it again. Max 3 iterations; if something persists, say so.
2. **Placement: keep each figure with its text.** If the harness says `SEPARATED` (figure on one page, the text it illustrates on the previous one), **decide**, do not leave it:
   1. **Default: move them down together.** Wrap the paragraph and its figure in `<div class="avoid-break">…</div>`. Both go to the next page. Re-render and run `check_layout.swift`.
   2. If that leaves a big gap at the bottom of the previous page (largest gap ≥ ~30% of the page), shrink the figure (`class="art sm"`) so it fits under its paragraph; if it still does not fit, accept the gap or drop the figure.
   3. Leave it separated only when the caption and the text still make sense on their own (rare); say so.
   Always **tell the user** what you decided and its cost (see §7).
3. **Visual check.** Look at every page with a figure (`pdf2png.swift`): legible labels, nothing cut, not overlapping text, same style and consistent natural colors in all figures.
4. Re-run `check_layout.swift` after any change (figures can leave a page half-empty).

## 7. What to tell the user at delivery
For each figure: final page, style, and what it shows. Plus every decision taken: figures moved down together with their paragraph, the gap that left (e.g. "page 3 now ends at 62%"), figures shrunk or dropped, and the alternative ("if you prefer no gap, I can leave figure 2 on the next page apart from its text"). Page numbers are the final ones from the last render (`locate.swift`).
