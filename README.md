[Español](README.es.md) · **English**

# pdf-polish

A Claude Code skill that **redesigns the presentation of a PDF or document** without touching its content. Built for when the text is fine but Claude keeps producing the same design, colors and structure.

- 5 themes × 7 palettes, with automatic rotation so each PDF looks different from the last.
- Customizable body font, title font and colors.
- **Custom illustrated cover** based on the document's topic (optional).
- **Supporting figures** (SVG charts, diagrams, illustrations): the skill proposes where they would help, you choose which ones and a style (optional).
- **Automatic whitespace and layout check** before delivering.
- Nothing to install: it renders with Chrome (or Brave/Chromium) on macOS.

## Requirements
- macOS with Google Chrome, Brave or Chromium in `/Applications`.
- Xcode command line tools (`swift`), used for the layout check and image export.
- Claude Code.

## Installation

```bash
git clone https://github.com/ackedev/pdf-polish.git ~/.claude/skills/pdf-polish
```

Open a new Claude Code session so it loads the skill.

## How to use it

Give Claude the PDF (or the markdown/text) and ask for the skill by name. Everything you add is optional; whatever you leave out, the skill decides.

> It works in English and Spanish: ask for it by name ("Apply the pdf-polish skill…" / "Aplica la skill pdf-polish…") and Claude answers in your language.

### The minimum
> Apply the pdf-polish skill to `report.pdf`

It will ask up to 3 questions (purpose, tone, whether you want a cover) and generate the PDF.

### Everything specified
> Apply the pdf-polish skill to `report.pdf`
> - Body font: Georgia
> - Title font: Futura
> - Colors: red and orange
> - With cover

### More examples
- "Apply pdf-polish to these markdown notes, editorial style, green tones, no cover."
- "Apply pdf-polish, you decide the design." (no questions asked)
- "Do it again with another theme" / "Same design but in blue." (only re-runs the render)

### What you get
1. The new PDF.
2. The theme, palette and fonts chosen, with the reason.
3. If there is a cover, what the illustration represents.

## Custom cover
If you ask for a cover, the skill **does not use a generic image**: it summarizes what your document is about and designs an illustration that merges the topic with its field into a single figure, subtle and with a double reading. For example, for a report on the environmental impact of technology: a plant whose stem and branches are circuit traces, with organic leaves and a flower made of pads (see `examples/cover-art/plant-circuit.svg`). The method is described in [`cover-art.md`](cover-art.md).

## Supporting figures (optional)
Besides the cover, the skill can **propose figures** that support the text and draw them as SVG. It never adds them on its own: you ask for them (or accept the offer it makes at the end), it proposes, you choose.

**1. It proposes first, with context.** After a first render it reads the text, finds spots where a figure helps (numbers compared → chart; a process → flow diagram; a concrete example → illustration; a structure → diagram) and lists them so you can find each one:

```
1. Page 6 · section 3.2 "Cost", paragraph 2
   Text: «…annual savings above 1 M€ (less idle stock…»
   → Bar chart: investment vs annual savings (only the figures in the text).
2. Page 9 · section 5.4, paragraph 1
   Text: «the salesperson registers the quote in the CRM; once accepted…»
   → Flow diagram: quote → order → warehouse → purchasing → invoice.
```
The page comes from the rendered PDF (`scripts/locate.swift`). Inserting figures can shift the pagination, so the page is approximate in the proposal and confirmed at delivery.

**2. You decide.** Keep all, some, none, or change an idea ("change 2 to …"). **Limit: 1 figure per 2-3 pages**; if there are more good spots, the rest stay as reserve ideas.

**3. One style for the whole document.** You choose once: **Cartoon** (thick rounded lines, flat color), **Detailed** (thin lines, gradients, shadows, depth) or **Formal** (geometric line art, diagrams and charts). All figures share it: no cartoon forest next to a formal chart. If you want a different style for a single figure, the skill suggests changing them all instead.

**4. Honest about the medium.** SVG is not a photograph: *Detailed* is a richer illustration, not photorealism. Complex scenes come out simpler than a stock photo; charts and diagrams are where it shines. If the text compares numbers, a chart is usually better than a scene.

**5. Support, never add.** Charts use **only numbers that are already in the text**, labelled exactly. Figures do not introduce new facts. Every figure gets an **automatic numbered caption** ("Figure 1. …", in the document's language) saying what it shows and, for charts, where the data comes from.

### What it looks like
The same two figures (a burning forest and a chart with +100% / −22% / −34%) in each style, in a 5-page test document. The skill proposed these two spots, the limit allowed 2, and a third idea (a flow diagram) stayed in reserve.

![Supporting figures in the 3 styles: Cartoon, Detailed, Formal](docs/figure-art.png)

Colors: things with their own color (trees, fire, water, soil) use natural variables (`--nat-*`), so the forest stays green and the fire orange in any palette (here ocean, amber and plum); strokes, emphasis and chart data follow the palette.

Mandatory checks before delivery (`scripts/check_figures.sh`):
- elements cut off or outside the image, overlapping or too-small text, duplicate ids, broken references, fixed colors, empty captions;
- each figure on the same page as the text it illustrates. If not, the skill moves paragraph and figure down together (or shrinks the figure) and tells you the cost. In this test it caught the formal chart separated from its text; after the fix page 3 ends at 74%.

Example SVGs: `examples/figure-art/`.

### Limits of figure creation
Be realistic about what to expect:
- **Drawn, not photographed.** Everything is SVG made by Claude. *Detailed* adds gradients and depth but is still an illustration; there is no photorealism, people, faces or real objects.
- **Simple scenes work, complex ones do not.** A forest, a chart or a flow diagram come out well; crowded scenes, precise maps, technical drawings or logos of real brands do not.
- **Charts only reuse numbers already in the text.** The skill will not invent or estimate data; if the text has no numbers, it proposes an illustration or diagram instead.
- **Few figures on purpose:** at most 1 per 2-3 pages, one style per document.
- **Layout side effects.** A figure that does not fit under its text moves to the next page. The skill moves paragraph and figure down together or shrinks it, which can leave a gap; it tells you which and offers the alternative.
- **Automatic checks have limits.** `check_figures.sh` catches cut-off or overlapping elements, small text, broken ids/colors and misplaced figures, but it cannot judge whether a drawing looks good: the skill still looks at every page with a figure, and you have the final say.
- **Style is subjective.** If a drawing does not convince you, ask to change that idea or the style for the whole document.

Light use is fine: ask for just one or two figures, or pick a single proposal from the list. Method and rules: [`figure-art.md`](figure-art.md). Example: `examples/figure-art/bars-formal.svg`.

## Whitespace check
Before delivering, the skill runs `scripts/check_layout.swift`, which measures, per page, the word count, how far the content reaches and the largest internal gap. If it detects half-empty pages, stray page breaks, large gaps or an unusually low density, it diagnoses the cause, fixes the HTML and renders again.

## Colors and fonts
- `--accent`: main color. `--accent2`: **dark** tone (cover backgrounds). Ask for "red and orange" and the skill turns it into hex values with contrast in mind (for example vivid orange + dark red).
- Only fonts installed on your Mac work; if one is missing, the skill warns you and suggests a similar one.
- Safe fonts: Palatino, Baskerville, Georgia, Didot, Avenir Next, Futura, Optima, Gill Sans, Helvetica Neue, Menlo.

## Manual use (without Claude)
```bash
S=~/.claude/skills/pdf-polish
bash $S/scripts/pick.sh                      # suggests "theme palette"
bash $S/scripts/render.sh --theme editorial --palette forest \
     --in body.html --out output.pdf         # body.html = only the contents of <body>
swift $S/scripts/check_layout.swift output.pdf --cover
swift $S/scripts/locate.swift output.pdf "a phrase from the text"   # page and height of a phrase
```
`render.sh` options: `--theme`, `--palette`, `--accent`, `--accent2`, `--font-body`, `--font-title`, `--in`, `--out`.

## Structure
```
SKILL.md              instructions for Claude
cover-art.md          how to design the cover illustration
figure-art.md         how to propose and draw supporting figures
base.css              print rules and shared components
themes/               editorial · swiss · corporate · bold · mono
palettes/palettes.css 7 palettes
scripts/              render.sh · pick.sh · check_layout.swift · locate.swift · pdf2png.swift · pdf2text.swift · hasfont.swift
examples/             sample content and cover illustration
```

## Known limits
- macOS only (Chrome + PDFKit).
- Starting from a PDF recovers the text, not the images or the exact table structure; a scanned PDF will not work.
- Claude writes the design in HTML each time: with very long or unusual content, check the result.
- Fonts limited to system fonts (no Google Fonts) so it works offline.
- Figures are SVG drawn by Claude: good for charts, diagrams and simple illustrations, not for photographs or very complex scenes.

## Adding themes or palettes
- Theme: copy a `.css` from `themes/`, change the `[data-theme="…"]` selector and the variables; keep the `.cover-art` rules.
- Palette: add one line to `palettes/palettes.css`.

## Gallery
The same content with the 5 themes (left to right: `editorial`, `swiss`, `corporate`, `bold`, `mono`): cover on top, interior page below.

![The 5 themes: cover and interior page](docs/themes.png)

### With an illustrated cover
If you ask for a cover, the skill designs an illustration tailored to the document. Here, a report on the environmental impact of technology: a plant whose stem and branches are circuit traces. The drawing recolors itself to match the theme and palette.

![Covers with a custom illustration](docs/cover-art.png)

### With supporting figures
Same text, three styles, two figures each (a burning forest and a chart). Top row: scenes; bottom row: charts. Trees stay green and fire orange whatever the palette; the chart follows it.

![Supporting figures: Cartoon, Detailed and Formal](docs/figure-art.png)

| Style | Look | Best for |
|---|---|---|
| **Cartoon** | thick rounded lines, flat color, friendly | light topics, presentations, explanations |
| **Detailed** | gradients, glow, depth | reports and essays that want some atmosphere |
| **Formal** | thin geometric line art | technical, academic or business documents |

## License
MIT © 2026 Aleix Garcia Pena. See [`LICENSE`](LICENSE).
