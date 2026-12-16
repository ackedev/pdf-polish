**Español** · [English](README.md)

# pdf-polish

Skill para Claude Code que **rediseña la presentación de un PDF o documento** sin tocar su contenido. Pensada para cuando el texto está bien pero Claude siempre genera el mismo diseño, color y estructura.

- 5 temas × 7 paletas, con rotación automática para no repetir el aspecto del último PDF.
- Fuente, fuente de títulos y colores personalizables.
- **Portada ilustrada a medida** del tema del documento (opcional).
- **Figuras de apoyo** (gráficos, diagramas e ilustraciones en SVG): la skill propone dónde ayudarían, tú eliges cuáles y el estilo (opcional).
- **Revisión automática de huecos en blanco** y de maquetación antes de entregar.
- Sin dependencias que instalar: renderiza con Chrome (o Brave/Chromium) en macOS.

## Requisitos
- macOS con Google Chrome, Brave o Chromium en `/Applications`.
- Herramientas de línea de comandos de Xcode (`swift`), para la revisión y la exportación a imagen.
- Claude Code.

## Instalación

```bash
git clone https://github.com/ackedev/pdf-polish.git ~/.claude/skills/pdf-polish
```

Abre una sesión nueva de Claude Code para que la cargue.

## Cómo usarla

Pasa el PDF (o el markdown/texto) y pide la skill por su nombre. Todo lo que añadas es opcional; lo que no digas lo decide la skill.

> Funciona en español y en inglés: pídela por su nombre ("Aplica la skill pdf-polish…" / "Apply the pdf-polish skill…") y Claude responde en tu idioma.

### Lo mínimo
> Aplica la skill pdf-polish a `informe.pdf`

Te hará hasta 3 preguntas (para qué es, tono, si quieres portada) y generará el PDF.

### Con todo especificado
> Aplica la skill pdf-polish a `informe.pdf`
> - Fuente del texto: Georgia
> - Fuente de títulos: Futura
> - Colores: rojo y naranja
> - Con portada

### Más ejemplos
- "Aplica pdf-polish a estas notas en markdown, estilo editorial, tonos verdes, sin portada."
- "Aplica pdf-polish, tú decide el diseño." (no hará preguntas)
- "Hazlo otra vez con otro tema" / "Mismo diseño pero en azul." (repite solo el render)

### Qué recibes
1. El PDF nuevo.
2. Tema, paleta y fuentes elegidos, con el motivo.
3. Si hay portada, qué representa la ilustración.

## Portada a medida
Si pides portada, la skill **no usa una imagen genérica**: resume de qué trata tu documento y diseña una ilustración que une el tema con su ámbito en una sola figura, sutil y con doble lectura. Por ejemplo, para un informe sobre el impacto ecológico de la tecnología: una planta cuyo tallo y ramas son pistas de circuito, con hojas orgánicas y una flor hecha de pads (ver `examples/cover-art/plant-circuit.svg`). La metodología está en [`cover-art.md`](cover-art.md).

## Figuras de apoyo (opcional)
Además de la portada, la skill puede **proponer figuras** que apoyen el texto y dibujarlas en SVG. Nunca las añade por su cuenta: tú las pides (o aceptas la oferta que hace al final), ella propone y tú eliges.

**1. Primero propone, con contexto.** Tras un primer render lee el texto, busca sitios donde una figura ayude (números comparados → gráfico; un proceso → diagrama de flujo; un ejemplo concreto → ilustración; una estructura → diagrama) y los lista para que localices cada uno:

```
1. Página 6 · sección 3.2 "Coste", párrafo 2
   Texto: «…ahorros anuales superiores a 1 M€ (menos stock inmovilizado…»
   → Gráfico de barras: inversión inicial frente a ahorro anual (solo las cifras del texto).
2. Página 9 · sección 5.4, párrafo 1
   Texto: «el comercial registra el presupuesto en el CRM; al aceptarse…»
   → Diagrama de flujo: presupuesto → pedido → almacén → compras → factura.
```
La página sale del PDF renderizado (`scripts/locate.swift`). Al insertar figuras la paginación puede moverse, así que en la propuesta la página es aproximada y se confirma al entregar.

**2. Decides tú.** Quédate con todas, algunas, ninguna, o cambia una idea ("cambia la 2 por …"). **Límite: 1 figura cada 2-3 páginas**; si hay más sitios buenos, el resto quedan como ideas de reserva.

**3. Un solo estilo para todo el documento.** Eliges una vez: **Cartoon** (líneas gruesas y redondeadas, color plano), **Detallado** (línea fina, degradados, sombras, profundidad) o **Formal** (línea geométrica, diagramas y gráficos). Todas las figuras lo comparten: ni un bosque cartoon junto a un gráfico formal. Si quieres otro estilo para una sola figura, la skill te propone cambiarlas todas.

**4. Honesta con el medio.** El SVG no es una fotografía: *Detallado* es una ilustración más rica, no fotorrealismo. Las escenas complejas salen más simples que una foto; donde brilla es en gráficos y diagramas. Si el texto compara cifras, un gráfico suele ser mejor que una escena.

**5. Apoyar, nunca añadir.** Los gráficos usan **solo números que ya están en el texto**, rotulados tal cual. Las figuras no introducen datos nuevos. Cada figura lleva un **pie numerado automático** ("Figura 1. …", en el idioma del documento) que dice qué muestra y, en los gráficos, de dónde salen los datos.

### Cómo se ve
Las mismas dos figuras (un bosque ardiendo y un gráfico con +100% / −22% / −34%) en cada estilo, en un documento de prueba de 5 páginas. La skill propuso esos dos sitios, el límite permitía 2 y una tercera idea (un diagrama de flujo) quedó de reserva.

![Figuras de apoyo en los 3 estilos: Cartoon, Detallado, Formal](docs/figure-art.png)

Colores: lo que tiene color propio (árboles, fuego, agua, tierra) usa variables naturales (`--nat-*`), así el bosque sigue verde y el fuego naranja con cualquier paleta (aquí ocean, amber y plum); trazos, énfasis y datos de gráficos siguen la paleta.

Comprobaciones obligatorias antes de entregar (`scripts/check_figures.sh`):
- elementos cortados o fuera de la imagen, textos que se pisan o muy pequeños, ids duplicados, referencias rotas, colores fijos, pies vacíos;
- cada figura en la misma página que el texto que ilustra. Si no, la skill baja párrafo y figura juntos (o reduce la figura) y te cuenta el coste. En esta prueba detectó el gráfico Formal separado de su texto; tras el arreglo la página 3 termina al 74%.

SVG de ejemplo: `examples/figure-art/`.

### Límites de la creación de imágenes
Conviene saber qué esperar:
- **Dibujadas, no fotografiadas.** Todo es SVG hecho por Claude. *Detallado* añade degradados y profundidad, pero sigue siendo una ilustración: no hay fotorrealismo, personas, caras ni objetos reales.
- **Las escenas simples funcionan, las complejas no.** Un bosque, un gráfico o un diagrama de flujo salen bien; escenas muy cargadas, mapas precisos, planos técnicos o logos de marcas reales, no.
- **Los gráficos solo reutilizan números que ya están en el texto.** No inventa ni estima datos; si el texto no tiene cifras, propone una ilustración o un diagrama.
- **Pocas figuras a propósito:** como máximo 1 cada 2-3 páginas y un único estilo por documento.
- **Efectos en la maquetación.** Una figura que no cabe bajo su texto pasa a la página siguiente. La skill baja párrafo y figura juntos o la reduce, y puede quedar un hueco; te dice cuál y te ofrece la alternativa.
- **Las comprobaciones automáticas tienen límites.** `check_figures.sh` detecta elementos cortados o solapados, texto pequeño, ids/colores rotos y figuras mal colocadas, pero no puede juzgar si el dibujo queda bonito: la skill revisa a ojo cada página con figura y la última palabra es tuya.
- **El estilo es subjetivo.** Si un dibujo no te convence, pide cambiar esa idea o el estilo de todo el documento.

También sirve para un uso ligero: pide solo una o dos figuras, o elige una única propuesta de la lista. Método y reglas: [`figure-art.md`](figure-art.md). Ejemplo: `examples/figure-art/bars-formal.svg`.

## Revisión de huecos en blanco
Antes de entregar, la skill ejecuta `scripts/check_layout.swift`, que mide por página las palabras, hasta dónde llega el contenido y el mayor hueco interno. Si detecta páginas medio vacías, saltos de página sobrantes, huecos grandes o una densidad anormalmente baja, diagnostica la causa, corrige el HTML y vuelve a renderizar.

## Colores y fuentes
- `--accent`: color principal. `--accent2`: tono **oscuro** (fondos de portada). Pide "rojo y naranja" y la skill lo traduce a hex con criterio de contraste (por ejemplo naranja vivo + rojo oscuro).
- Solo funcionan fuentes instaladas en el Mac; si no existe, la skill avisa y propone una parecida.
- Fuentes seguras: Palatino, Baskerville, Georgia, Didot, Avenir Next, Futura, Optima, Gill Sans, Helvetica Neue, Menlo.

## Uso manual (sin Claude)
```bash
S=~/.claude/skills/pdf-polish
bash $S/scripts/pick.sh                      # sugiere "tema paleta"
bash $S/scripts/render.sh --theme editorial --palette forest \
     --in cuerpo.html --out salida.pdf       # cuerpo.html = solo el contenido del <body>
swift $S/scripts/check_layout.swift salida.pdf --cover
swift $S/scripts/locate.swift salida.pdf "una frase del texto"   # página y altura de una frase
```
Opciones de `render.sh`: `--theme`, `--palette`, `--accent`, `--accent2`, `--font-body`, `--font-title`, `--in`, `--out`.

## Estructura
```
SKILL.md              instrucciones para Claude
cover-art.md          cómo diseñar la ilustración de portada
figure-art.md         cómo proponer y dibujar figuras de apoyo
base.css              impresión y componentes comunes
themes/               editorial · swiss · corporate · bold · mono
palettes/palettes.css 7 paletas
scripts/              render.sh · pick.sh · check_layout.swift · locate.swift · pdf2png.swift · pdf2text.swift · hasfont.swift
examples/             contenido de ejemplo e ilustración de portada
```

## Límites conocidos
- Solo macOS (Chrome + PDFKit).
- Partir de un PDF recupera el texto, no las imágenes ni la estructura exacta de las tablas; un PDF escaneado no sirve.
- El diseño lo escribe Claude en HTML cada vez: con contenidos muy largos o poco habituales conviene revisar el resultado.
- Fuentes limitadas a las del sistema (sin Google Fonts) para funcionar sin conexión.
- Las figuras son SVG dibujados por Claude: buenas para gráficos, diagramas e ilustraciones sencillas, no para fotografías ni escenas muy complejas.

## Añadir temas o paletas
- Tema: copia un `.css` de `themes/`, cambia el selector `[data-theme="…"]` y las variables; mantén las reglas `.cover-art`.
- Paleta: una línea nueva en `palettes/palettes.css`.

## Galería
Mismo contenido con los 5 temas (de izquierda a derecha: `editorial`, `swiss`, `corporate`, `bold`, `mono`): portada arriba, página interior abajo.

![Los 5 temas: portada y página interior](docs/themes.png)

### Con portada ilustrada
Si pides portada, la skill diseña una ilustración a medida del documento. Aquí, un informe sobre el impacto ecológico de la tecnología: una planta cuyo tallo y ramas son pistas de circuito. El dibujo se recolorea solo según el tema y la paleta.

![Portadas con ilustración a medida](docs/cover-art.png)

### Con figuras de apoyo
El mismo texto, tres estilos y dos figuras en cada uno (un bosque ardiendo y un gráfico). Fila de arriba: escenas; fila de abajo: gráficos. Los árboles siguen verdes y el fuego naranja con cualquier paleta; el gráfico sí sigue la paleta.

![Figuras de apoyo: Cartoon, Detallado y Formal](docs/figure-art.png)

| Estilo | Aspecto | Mejor para |
|---|---|---|
| **Cartoon** | líneas gruesas y redondeadas, color plano, cercano | temas ligeros, presentaciones, explicaciones |
| **Detallado** | degradados, brillos, profundidad | informes y ensayos con algo de ambiente |
| **Formal** | línea fina geométrica | documentos técnicos, académicos o de empresa |

## Licencia
MIT © 2026 Aleix Garcia Pena. Consulta [`LICENSE`](LICENSE).
