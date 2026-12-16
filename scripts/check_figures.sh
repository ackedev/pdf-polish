#!/usr/bin/env bash
# Arnés de seguridad de las figuras (feature figure-art). Revisa las <figure class="art"> de un cuerpo HTML:
#   · elementos que se salen del viewBox (cortados o fuera de la imagen) y texto cortado
#   · textos que se pisan entre sí, o demasiado pequeños al tamaño impreso (< 7 pt)
#   · ids duplicados entre figuras (los degradados chocan) y referencias url(#...)/<use> rotas
#   · colores fijos (hex, rgb, nombres) en vez de var(--art-*) / var(--nat-*)
#   · pie de figura vacío o sin data-label
#   · con --pdf: si la figura quedó en una página distinta a la del texto que ilustra (data-anchor)
# Uso: check_figures.sh --in cuerpo.html --theme swiss [--pdf salida.pdf]
# Termina con "RESULT: OK" o "RESULT: REVIEW" (como check_layout.swift).
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"
THEME=""; IN=""; PDF=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --theme) THEME="$2"; shift 2;;
    --in) IN="$2"; shift 2;;
    --pdf) PDF="$2"; shift 2;;
    *) echo "Argumento desconocido: $1" >&2; exit 1;;
  esac
done
[[ -f "$IN" ]] || { echo "No existe el fichero de entrada: $IN" >&2; exit 1; }
[[ -f "$DIR/themes/$THEME.css" ]] || { echo "Tema no válido: '$THEME'" >&2; exit 1; }
[[ -z "$PDF" || -f "$PDF" ]] || { echo "No existe el PDF: $PDF" >&2; exit 1; }

CHROME=""
for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
         "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" \
         "/Applications/Chromium.app/Contents/MacOS/Chromium"; do
  [[ -x "$c" ]] && CHROME="$c" && break
done
[[ -n "$CHROME" ]] || { echo "No encuentro Chrome, Brave ni Chromium." >&2; exit 1; }

WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
{
  echo "<!doctype html><html lang=\"es\" data-theme=\"$THEME\" data-palette=\"forest\"><head><meta charset=\"utf-8\"><style>"
  cat "$DIR/base.css" "$DIR/themes/$THEME.css" "$DIR/palettes/palettes.css"
  echo "body{margin:0 20mm;}</style></head><body>"
  cat "$IN"
  cat <<'JS'
<script>
(function(){
const out=[]; const add=(l,m)=>out.push(l+'|'+m);
const figs=[...document.querySelectorAll('figure.art')];
if(!figs.length) add('INFO','no <figure class="art"> found');
const ids={};
const hexRe=/^(none|currentColor|inherit|transparent|url\(|var\()/i;
figs.forEach((fig,fi)=>{
  const n=fi+1, tag='Figure '+n;
  const svg=fig.querySelector('svg'); const cap=fig.querySelector('figcaption');
  if(!cap||!cap.textContent.trim()) add('WARN',tag+': missing or empty <figcaption> (every figure needs a caption saying what it shows)');
  else { const lab=cap.getAttribute('data-label'); if(!lab) add('WARN',tag+': <figcaption> without data-label (the label word in the document language)'); out.push('CAP|'+n+'|'+(lab||'Figure')+' '+n+'.'); }
  const anc=fig.getAttribute('data-anchor');
  if(anc) out.push('ANCHOR|'+n+'|'+anc); else add('INFO',tag+': no data-anchor, placement next to its text is not checked');
  if(!svg){add('ERROR',tag+': no <svg> inside the figure');return;}
  const vb=svg.viewBox.baseVal;
  if(!vb||!vb.width||!vb.height){add('ERROR',tag+': <svg> without viewBox');return;}
  svg.querySelectorAll('[id]').forEach(e=>{(ids[e.id]=ids[e.id]||[]).push(n);});
  // referencias rotas
  const html=svg.outerHTML, missing=new Set();
  for(const m of html.matchAll(/url\(#([^)\s]+)\)/g)) if(!document.getElementById(m[1])) missing.add('#'+m[1]);
  svg.querySelectorAll('use').forEach(u=>{const h=(u.getAttribute('href')||u.getAttribute('xlink:href')||'').replace('#',''); if(!h||!document.getElementById(h)) missing.add('<use '+h+'>');});
  if(missing.size) add('ERROR',tag+': broken references: '+[...missing].join(', '));
  // colores fijos
  const bad=new Set();
  svg.querySelectorAll('*').forEach(e=>{
    ['fill','stroke','stop-color','flood-color','color'].forEach(a=>{const v=e.getAttribute(a); if(v&&!hexRe.test(v.trim())) bad.add(a+'="'+v+'"');});
    const st=e.getAttribute('style'); if(st&&/#[0-9a-f]{3,8}\b|rgb\(/i.test(st)) bad.add('style="'+st.slice(0,30)+'"');
  });
  if(bad.size) add('WARN',tag+': fixed colors, use var(--art-1/2) or var(--nat-*): '+[...bad].slice(0,4).join(', '));
  // geometría en unidades del viewBox
  const sc=svg.getScreenCTM(); if(!sc){add('ERROR',tag+': svg not rendered');return;}
  const inv=sc.inverse(), k=sc.a; // k = px CSS por unidad de usuario (incluye el ajuste por max-height)
  const out_=[], small=[], texts=[];
  svg.querySelectorAll('path,rect,circle,ellipse,line,polyline,polygon,text,use,image').forEach(el=>{
    if(el.closest('defs,clipPath,mask,filter,symbol,marker,pattern')) return;
    if(el.closest('[clip-path]')) return; // recorte explícito e intencionado
    let bb; try{bb=el.getBBox();}catch(e){return;}
    if(!bb.width&&!bb.height) return;
    const m=inv.multiply(el.getScreenCTM());
    const P=[[bb.x,bb.y],[bb.x+bb.width,bb.y],[bb.x,bb.y+bb.height],[bb.x+bb.width,bb.y+bb.height]].map(([x,y])=>[m.a*x+m.c*y+m.e,m.b*x+m.d*y+m.f]);
    let x0=Math.min(...P.map(p=>p[0])),x1=Math.max(...P.map(p=>p[0])),y0=Math.min(...P.map(p=>p[1])),y1=Math.max(...P.map(p=>p[1]));
    const cs=getComputedStyle(el), isT=el.tagName.toLowerCase()==='text';
    const sw=(!isT&&cs.stroke!=='none')?(parseFloat(cs.strokeWidth)||0)*Math.hypot(m.a,m.b)/2:0;
    x0-=sw;x1+=sw;y0-=sw;y1+=sw;
    const tol=0.6, d=[];
    if(x0<vb.x-tol) d.push('left by '+(vb.x-x0).toFixed(1)); if(y0<vb.y-tol) d.push('top by '+(vb.y-y0).toFixed(1));
    if(x1>vb.x+vb.width+tol) d.push('right by '+(x1-vb.x-vb.width).toFixed(1)); if(y1>vb.y+vb.height+tol) d.push('bottom by '+(y1-vb.y-vb.height).toFixed(1));
    if(d.length) out_.push('<'+el.tagName.toLowerCase()+'> '+(isT?'"'+el.textContent.trim().slice(0,18)+'" ':'')+'around ('+Math.round(x0)+','+Math.round(y0)+') sticks out: '+d.join(', '));
    if(isT){
      const pt=parseFloat(cs.fontSize)*Math.hypot(m.a,m.b)*k*0.75;
      if(pt<7) small.push('"'+el.textContent.trim().slice(0,14)+'" '+pt.toFixed(1)+'pt');
      texts.push({t:el.textContent.trim(),x0,x1,y0,y1});
    }
  });
  if(out_.length) add('WARN',tag+': '+out_.length+' element(s) go outside the image (cut off): '+out_.slice(0,4).join(' · '));
  if(small.length) add('WARN',tag+': text too small when printed (<7 pt): '+small.slice(0,4).join(', '));
  const ov=[];
  for(let i=0;i<texts.length;i++)for(let j=i+1;j<texts.length;j++){const a=texts[i],b=texts[j];
    if(a.x0<b.x1-1&&b.x0<a.x1-1&&a.y0<b.y1-1&&b.y0<a.y1-1) ov.push('"'+a.t.slice(0,14)+'" / "'+b.t.slice(0,14)+'"');}
  if(ov.length) add('WARN',tag+': overlapping texts: '+ov.slice(0,4).join(', '));
});
for(const id in ids) if(ids[id].length>1) add('ERROR','duplicate id "'+id+'" in figure(s) '+[...new Set(ids[id])].join(', ')+' (gradients/filters/uses will clash; give each figure its own id prefix)');
const pre=document.createElement('pre'); pre.id='figcheck'; pre.textContent=out.join('\n'); document.body.appendChild(pre);
})();
</script></body></html>
JS
} > "$WORK/doc.html"

# Chrome en segundo plano con límite de tiempo (a veces no termina solo)
"$CHROME" --headless=new --disable-gpu --no-sandbox --user-data-dir="$WORK/profile" --window-size=794,1123 \
  --virtual-time-budget=4000 --dump-dom "file://$WORK/doc.html" > "$WORK/dom.html" 2>/dev/null &
CPID=$!
for _ in $(seq 1 60); do sleep 0.5; kill -0 "$CPID" 2>/dev/null || break; done
kill "$CPID" 2>/dev/null || true; pkill -f "user-data-dir=$WORK/profile" 2>/dev/null || true; wait "$CPID" 2>/dev/null || true

RES="$(perl -0ne 'print $1 if /<pre id="figcheck">(.*?)<\/pre>/s' "$WORK/dom.html" | sed 's/&lt;/</g; s/&gt;/>/g; s/&quot;/"/g; s/&amp;/\&/g')"
[[ -n "$RES" ]] || { echo "RESULT: REVIEW (el comprobador no devolvió resultados; revisa que el HTML sea válido)"; exit 2; }

BAD=0; CAPS=(); ANCH=()
while IFS= read -r line; do
  kind="${line%%|*}"; rest="${line#*|}"
  case "$kind" in
    CAP) CAPS[${rest%%|*}]="${rest#*|}";;
    ANCHOR) ANCH[${rest%%|*}]="${rest#*|}";;
    ERROR|WARN) echo "$kind: $rest"; BAD=1;;
    INFO) echo "INFO: $rest";;
  esac
done <<< "$RES"

# Colocación: la figura debe estar en la misma página que el texto al que apoya
if [[ -n "$PDF" ]]; then
  for n in "${!CAPS[@]}"; do
    [[ -n "${ANCH[$n]:-}" ]] || continue
    loc="$(swift "$DIR/scripts/locate.swift" "$PDF" "${CAPS[$n]}" "${ANCH[$n]}" 2>/dev/null || true)"
    cp_="$(printf '%s\n' "$loc" | sed -n '1p' | sed -n 's/^PAGE \([0-9]*\).*/\1/p')"
    ap_="$(printf '%s\n' "$loc" | sed -n '2p' | sed -n 's/^PAGE \([0-9]*\).*/\1/p')"
    if [[ -z "$cp_" ]]; then echo "WARN: Figure $n: caption '${CAPS[$n]}' not found in the PDF"; BAD=1
    elif [[ -z "$ap_" ]]; then echo "WARN: Figure $n: its data-anchor text was not found in the PDF (it may be split across two pages): check by hand"; BAD=1
    elif [[ "$cp_" != "$ap_" ]]; then
      echo "WARN: Figure $n is on page $cp_ but the text it illustrates is on page $ap_ (SEPARATED). Fix: wrap that paragraph and the figure in <div class=\"avoid-break\"> so both move together; if that leaves a big gap, shrink the figure. Tell the user what you chose."; BAD=1
    else echo "OK: Figure $n and its text are both on page $cp_"; fi
  done
fi
if [[ $BAD -eq 0 ]]; then echo "RESULT: OK"; else echo "RESULT: REVIEW"; fi
