// The printable bird card: the same look as the bird page on the website
// (a sheet with the bird's name and picture, the
// Arrives / Comes From / Distance card, About, the detail cards and Fun Facts),
// using the website's colours and fonts and following its light or dark theme.
// It is written in English first, then in Gujarati. The browser turns the page
// into a PDF ("Save as PDF"), and the "Powered by Byteosaurus" line is a
// clickable link inside that PDF.

import 'package:material_ui/material_ui.dart';

import 'birds.dart';
import 'theme.dart';

const byteosaurusUrl = 'https://www.byteosaurus.com/';

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll('\n', '<br>');

/// A theme colour as a CSS value.
String _css(Color c) {
  final r = (c.r * 255).round();
  final g = (c.g * 255).round();
  final b = (c.b * 255).round();
  return 'rgba($r,$g,$b,${c.a.toStringAsFixed(3)})';
}

/// The nest with three eggs (breeding season), which Material has no icon for:
/// the same drawing as `_NestPainter` in bird_widgets.dart.
const _nest =
    '<svg xmlns="http://www.w3.org/2000/svg" class="nest" width="22" height="22" viewBox="0 0 24 24" '
    'fill="none" stroke="currentColor" stroke-width="1.8" '
    'stroke-linecap="round" stroke-linejoin="round">'
    // The inner svg cuts the eggs off at the rim.
    '<svg width="24" height="13" overflow="hidden">'
    '<path d="M7.6 6C9.6 6 10.8 9.4 10.8 12 10.8 14.6 9.4 16 7.6 16 '
    '5.8 16 4.4 14.6 4.4 12 4.4 9.4 5.6 6 7.6 6Z"/>'
    '<path d="M16.4 6C18.4 6 19.6 9.4 19.6 12 19.6 14.6 18.2 16 16.4 16 '
    '14.6 16 13.2 14.6 13.2 12 13.2 9.4 14.4 6 16.4 6Z"/>'
    '<path d="M9.14 6.78C9.64 4.75 10.63 3.00 12 3C13.37 3.00 14.36 4.75 14.86 6.78"/></svg>'
    '<path d="M2 13L22 13C21 18.5 17.5 21.5 12 21.5 6.5 21.5 3 18.5 2 13Z"/>'
    '<path stroke-width="1.2" d="M4.5 15.5L15 20M19.5 15.5L9 20"/></svg>';

/// A null icon is the breeding card's nest.
String _icon(IconData? i) => i == null
    ? _nest
    : '<i class="mi">&#x${i.codePoint.toRadixString(16)};</i>';

/// One text block of the details card: an icon, an italic title and a value.
String _cell(IconData? icon, String title, String value, {bool wide = false}) =>
    '<div class="cell${wide ? ' wide' : ''}">'
    '<div class="ic">${_icon(icon)}</div>'
    '<div class="tx"><div class="ct">${_esc(title)}</div>'
    '<div class="cv">${_esc(value)}</div></div></div>';

String _fact(IconData icon, String title, String value) =>
    '<div class="fact"><div class="ic">${_icon(icon)}</div>'
    '<div class="tx"><div class="ct">${_esc(title)}</div>'
    '<div class="cv">${_esc(value)}</div></div></div>';

String _section(
  Bird b,
  bool gu, {
  required String photoUrl,
  required String comesFrom,
  required bool first,
}) {
  String t(String en, String g) => gu ? g : en;

  final items = <(IconData?, String, String)>[
    (
      Icons.flight_takeoff,
      t('Starts migrating', 'સ્થળાંતર શરૂ'),
      '${b.startMonth.of(gu)} · ${b.startLocation.of(gu)}',
    ),
    (Icons.restaurant_outlined, t('Eating habit', 'ખોરાક'), b.dietText.of(gu)),
    (
      Icons.shield_outlined,
      t('Extinction risk', 'લુપ્ત થવાનું જોખમ'),
      b.conservationText.of(gu),
    ),
    (Icons.trending_up, t('Population trend', 'વસ્તીનું વલણ'), b.trend.of(gu)),
    (Icons.public, t('World population', 'વિશ્વની વસ્તી'), b.population.of(gu)),
    (Icons.straighten, t('Size', 'કદ'), b.size.of(gu)),
    (Icons.monitor_weight_outlined, t('Weight', 'વજન'), b.weight.of(gu)),
    (null, t('Breeding season', 'પ્રજનન ઋતુ'), b.breeding.of(gu)),
    (Icons.favorite_border, t('Mating season', 'સમાગમ ઋતુ'), b.mating.of(gu)),
    (
      Icons.park_outlined,
      t('Preferred habitat', 'પસંદગીનું રહેઠાણ'),
      b.habitat.of(gu),
    ),
    (Icons.air, t('Flying speed', 'ઉડવાની ઝડપ'), b.flyingRange.of(gu)),
    (Icons.wb_twilight, t('Activity pattern', 'સક્રિય સમય'), b.activity.of(gu)),
    (
      Icons.set_meal_outlined,
      t('Hunting method', 'શિકારની રીત'),
      b.foraging.of(gu),
    ),
    (
      Icons.groups_outlined,
      t('Social behavior', 'સામાજિક વર્તન'),
      b.social.of(gu),
    ),
    (Icons.home_outlined, t('Nest and eggs', 'માળો અને ઈંડાં'), b.nest.of(gu)),
    (
      Icons.schedule,
      t('Best time to spot', 'જોવાનો શ્રેષ્ઠ સમય'),
      b.bestTime.of(gu),
    ),
    (
      Icons.eco_outlined,
      t('Ecological role', 'પર્યાવરણીય ભૂમિકા'),
      b.role.of(gu),
    ),
  ];

  final cells = items.map((i) => _cell(i.$1, i.$2, i.$3)).join();
  final status = b.status.label.of(gu);
  final statusIcon = b.status == Status.migratory
      ? Icons.flight
      : Icons.home_outlined;

  return '''
<section class="${first ? 'first' : 'next'} ${gu ? 'gu' : 'en'}">
  <div class="sheet">
    <div class="top">
      <div class="pill">${_icon(statusIcon)} ${_esc(status)}</div>
      <div class="hero">
        <div class="names">
          <h1>${_esc(b.name.of(gu))}</h1>
          <div class="sci">${_esc(b.scientificOf(gu))}</div>
        </div>
        <img class="bird" src="$photoUrl" alt="${_esc(b.name.en)}">
      </div>
    </div>
    <div class="facts">
      ${_fact(Icons.calendar_month_outlined, t('Arrives', 'આવે છે'), b.arrives.of(gu))}
      ${_fact(Icons.location_on_outlined, t('Comes From', 'ક્યાંથી આવે'), comesFrom)}
      ${_fact(Icons.straighten, t('Distance', 'અંતર'), b.distance.of(gu).split('(').first.trim())}
    </div>
    <div class="h2"><span>${t('About', 'વિશે')}</span><b></b></div>
    <p class="about">${_esc(b.about.of(gu))}</p>
    <div class="details">
      ${_cell(Icons.water_outlined, t('Likely reason for coming to Nal Sarovar', 'નળ સરોવર આવવાનું સંભવિત કારણ'), b.reason.of(gu), wide: true)}
      $cells
    </div>
    <div class="fun">
      <div class="ic">${_icon(Icons.lightbulb_outline)}</div>
      <div class="tx"><div class="ft">${t('Fun Facts', 'રસપ્રદ વાત')}</div>
      <div class="cv">${_esc(b.funFact.of(gu))}</div></div>
      <img src="$photoUrl" alt="">
    </div>
  </div>
</section>''';
}

const _pdfScript = r"""
var LINK_URL='https://www.byteosaurus.com/';
var pdfBlob=null, cache={};
function setStatus(t){document.getElementById('status').textContent=t;}
function toDataUri(b){return new Promise(function(res,rej){var f=new FileReader();f.onload=function(){res(f.result)};f.onerror=rej;f.readAsDataURL(b);});}
function dataUri(url){
  if(!cache[url]) cache[url]=fetch(url).then(function(r){return r.blob();}).then(toDataUri);
  return cache[url];
}
async function inlineCss(css){
  var urls=[];
  css.replace(/url\('([^']+)'\)/g,function(m,u){urls.push(u);return m;});
  for(var i=0;i<urls.length;i++){
    var d=await dataUri(urls[i]);
    css=css.split("url('"+urls[i]+"')").join("url('"+d+"')");
  }
  return css;
}
function sleep(ms){return new Promise(function(r){setTimeout(r,ms);});}
async function renderPage(el, css, scale){
  el.style.height='auto';
  var rect=el.getBoundingClientRect();
  var w=794, h=Math.ceil(rect.height);
  var a=el.querySelector('.foot a'), ar=a.getBoundingClientRect();
  var link={x:ar.left-rect.left,y:ar.top-rect.top,w:ar.width,h:ar.height};
  var clone=el.cloneNode(true);
  var imgs=clone.querySelectorAll('img');
  for(var i=0;i<imgs.length;i++){
    imgs[i].setAttribute('src', await dataUri(imgs[i].getAttribute('src')));
  }
  clone.removeAttribute('id');
  clone.style.margin='0'; clone.style.width=w+'px'; clone.style.height=h+'px';
  var wrap=document.createElement('div');
  wrap.setAttribute('xmlns','http://www.w3.org/1999/xhtml');
  var st=document.createElement('style'); st.textContent=css;
  wrap.appendChild(st); wrap.appendChild(clone);
  var xml=new XMLSerializer().serializeToString(wrap);
  var svg='<svg xmlns="http://www.w3.org/2000/svg" width="'+w+'" height="'+h+'"><foreignObject x="0" y="0" width="'+w+'" height="'+h+'">'+xml+'</foreignObject></svg>';
  var url=await toDataUri(new Blob([svg],{type:'image/svg+xml;charset=utf-8'}));
  var img=new Image();
  await new Promise(function(res,rej){img.onload=res;img.onerror=function(){rej(new Error('Could not draw the card'));};img.src=url;});
  var cv=document.createElement('canvas');
  cv.width=Math.round(w*scale); cv.height=Math.round(h*scale);
  var cx=cv.getContext('2d');
  function paint(){cx.setTransform(scale,0,0,scale,0,0);cx.fillStyle=BG;cx.fillRect(0,0,w,h);cx.drawImage(img,0,0,w,h);}
  paint(); await sleep(700); paint(); await sleep(300); paint();
  var jb=await new Promise(function(res){cv.toBlob(res,'image/jpeg',0.92);});
  var bytes=new Uint8Array(await jb.arrayBuffer());
  return {w:w,h:h,pw:cv.width,ph:cv.height,jpg:bytes,link:link,canvas:cv};
}
function buildPdf(pages){
  var enc=new TextEncoder(), chunks=[], len=0, offs=[];
  function push(x){var b=typeof x==='string'?enc.encode(x):x;chunks.push(b);len+=b.length;}
  function begin(n){offs[n]=len;push(n+' 0 obj\n');}
  function end(){push('\nendobj\n');}
  push('%PDF-1.4\n');
  var kids=[];
  for(var i=0;i<pages.length;i++) kids.push((3+4*i)+' 0 R');
  begin(1); push('<< /Type /Catalog /Pages 2 0 R >>'); end();
  begin(2); push('<< /Type /Pages /Kids ['+kids.join(' ')+'] /Count '+pages.length+' >>'); end();
  for(var i=0;i<pages.length;i++){
    var p=pages[i], W=(p.w*0.75).toFixed(2), H=(p.h*0.75).toFixed(2);
    var pg=3+4*i, ct=4+4*i, im=5+4*i, an=6+4*i;
    begin(pg); push('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 '+W+' '+H+'] /Resources << /XObject << /Im0 '+im+' 0 R >> >> /Contents '+ct+' 0 R /Annots ['+an+' 0 R] >>'); end();
    var cs='q '+W+' 0 0 '+H+' 0 0 cm /Im0 Do Q';
    begin(ct); push('<< /Length '+cs.length+' >>\nstream\n'+cs+'\nendstream'); end();
    begin(im); push('<< /Type /XObject /Subtype /Image /Width '+p.pw+' /Height '+p.ph+' /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode /Length '+p.jpg.length+' >>\nstream\n'); push(p.jpg); push('\nendstream'); end();
    var L=p.link, x1=(L.x*0.75).toFixed(2), x2=((L.x+L.w)*0.75).toFixed(2);
    var y1=((p.h-(L.y+L.h))*0.75).toFixed(2), y2=((p.h-L.y)*0.75).toFixed(2);
    begin(an); push('<< /Type /Annot /Subtype /Link /Rect ['+x1+' '+y1+' '+x2+' '+y2+'] /Border [0 0 0] /A << /S /URI /URI ('+LINK_URL+') >> >>'); end();
  }
  var n=3+4*pages.length, xref=len;
  push('xref\n0 '+n+'\n0000000000 65535 f \n');
  for(var k=1;k<n;k++) push(('0000000000'+offs[k]).slice(-10)+' 00000 n \n');
  push('trailer\n<< /Size '+n+' /Root 1 0 R >>\nstartxref\n'+xref+'\n%%EOF');
  return new Blob(chunks,{type:'application/pdf'});
}
function fileName(){return document.title.replace(/[\\\/:*?"<>|]+/g,' ')+'.pdf';}
function downloadPdf(){
  if(!pdfBlob) return;
  var u=URL.createObjectURL(pdfBlob), a=document.createElement('a');
  a.href=u; a.download=fileName(); document.body.appendChild(a); a.click();
  setTimeout(function(){a.remove();},1000);
}
async function makePdf(){
  var btn=document.getElementById('dl');
  try{
    setStatus('Preparing your PDF, please wait...');
    if(document.fonts&&document.fonts.ready) await document.fonts.ready;
    var css=await inlineCss(document.getElementById('cardcss').textContent);
    var pages=[];
    var ids=['p-en','p-gu'];
    for(var i=0;i<ids.length;i++){
      setStatus('Preparing your PDF... page '+(i+1)+' of '+ids.length);
      pages.push(await renderPage(document.getElementById(ids[i]),css,2));
    }
    window.__pages=pages;
    pdfBlob=buildPdf(pages);
    btn.disabled=false;
    setStatus('Your PDF is ready ('+(pdfBlob.size/1048576).toFixed(1)+' MB).');
    downloadPdf();
  }catch(e){
    setStatus('Could not make the PDF here. Use Print instead.');
    console.error(e);
  }
}
window.addEventListener('load',function(){setTimeout(makePdf,400);});
""";

/// The whole page for [bird]. The addresses must be full ones, because the page
/// is opened from a temporary address.
String birdCardHtml(
  Bird bird, {
  required String assetBase,
  required String comesFromEn,
  required String comesFromGu,
}) {
  String a(String path) => '$assetBase$path';
  final photoUrl = a(bird.photo);
  final bg = _css(Kiosk.background);
  final sheet = _css(Kiosk.sheet);
  final cream = _css(Kiosk.cream);
  final sub = _css(Kiosk.brandSubtitle);
  final hero = _css(Kiosk.heroSubtitle);
  final line = _css(Kiosk.edge(0.18));
  final soft = _css(Kiosk.edge(0.08));
  final softer = _css(Kiosk.edge(0.12));
  final sageText = _css(Kiosk.cream.withValues(alpha: 0.6));
  final linkText = _css(Kiosk.cream.withValues(alpha: 0.85));
  final sheetHex =
      '#${(Kiosk.sheet.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  final foot =
      '<div class="foot"><a href="$byteosaurusUrl">POWERED BY BYTEOSAURUS</a>  |  © 2026</div>';

  return '''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=794">
<title>${_esc(bird.name.en)} - Bird Information Card</title>
<style id="cardcss">
@font-face{font-family:'Lora';src:url('${a('assets/fonts/Lora.ttf')}');font-weight:400 700;font-style:normal}
@font-face{font-family:'Lora';src:url('${a('assets/fonts/Lora-Italic.ttf')}');font-weight:400 700;font-style:italic}
@font-face{font-family:'Inter';src:url('${a('assets/fonts/Inter.ttf')}');font-weight:100 900;font-style:normal}
@font-face{font-family:'NSG';src:url('${a('assets/fonts/NotoSansGujarati.ttf')}');font-weight:100 900}
@font-face{font-family:'MI';src:url('${a('fonts/MaterialIcons-Regular.otf')}')}
*{box-sizing:border-box}
html,body{margin:0;background:$bg;-webkit-print-color-adjust:exact;print-color-adjust:exact}
body{font-family:Inter,'Segoe UI',Arial,sans-serif;color:$cream}
.gu{font-family:'NSG','Noto Sans Gujarati',Inter,sans-serif}
.mi{font-family:'MI';font-style:normal;font-weight:400;font-size:22px;line-height:1;display:inline-block;vertical-align:middle;letter-spacing:0}
.bar{position:sticky;top:0;z-index:5;background:#202020;color:#fff;padding:12px 20px;display:flex;gap:16px;align-items:center;font-size:15px;font-family:Inter,Arial,sans-serif}
.bar button{background:#2c8a5f;color:#fff;border:0;border-radius:8px;padding:10px 18px;font-size:15px;font-weight:600;cursor:pointer}
.bar span{opacity:.8}
section{width:794px}
html,body{min-width:794px}
.sheet{position:relative;background:$sheet;border-radius:0;margin-top:0;padding:34px 34px 26px;z-index:2}
.pill{display:inline-block;background:$softer;border:1px solid $line;border-radius:999px;padding:7px 16px;font-size:15px;font-weight:500}
.hero{display:flex;gap:10px;align-items:center;justify-content:space-between;margin-top:14px}
.names{flex:1}
h1{font-family:Lora,Georgia,serif;font-weight:600;font-size:46px;line-height:1.08;margin:0 0 8px;color:$cream}
.gu h1{font-family:'NSG',sans-serif;font-size:38px}
.sci{font-family:Lora,Georgia,serif;font-style:italic;font-size:22px;color:$sub}
.gu .sci{font-family:'NSG',sans-serif;font-style:normal}
img.bird{width:300px;height:270px;object-fit:contain}
.facts{display:flex;margin-top:16px;background:$soft;border:1px solid $line;border-radius:30px;padding:18px 8px}
.fact{flex:1;display:flex;gap:10px;padding:0 16px;border-left:1px solid $line}
.fact:first-child{border-left:0}
.ic{width:30px;flex:none;color:$cream}
.nest{display:block}
.ct{font-family:Lora,Georgia,serif;font-style:italic;font-weight:700;font-size:15px;color:$sub}
.gu .ct{font-family:'NSG',sans-serif;font-style:normal;font-weight:700}
.cv{font-size:16px;line-height:1.4;margin-top:3px;color:$cream}
.h2{display:flex;align-items:center;gap:14px;margin:26px 0 10px}
.h2 span{font-family:Lora,Georgia,serif;font-style:italic;font-weight:700;font-size:34px}
.gu .h2 span{font-family:'NSG',sans-serif;font-style:normal;font-size:28px}
.h2 b{display:block;width:70px;height:2px;background:$cream;opacity:.4}
.about{font-size:18px;line-height:1.55;color:$hero;margin:0 0 18px}
.details{display:flex;flex-wrap:wrap;gap:12px;background:$soft;border:1px solid $line;border-radius:30px;padding:16px}
.cell{width:calc(50% - 6px);display:flex;gap:10px;background:$soft;border:1px solid $line;border-radius:22px;padding:14px 16px;break-inside:avoid}
.cell.wide{width:100%}
.fun{display:flex;gap:14px;align-items:center;margin-top:18px;background:$soft;border:1px solid $line;border-radius:30px;padding:20px 22px;break-inside:avoid}
.fun .ft{font-family:Lora,Georgia,serif;font-weight:700;font-size:24px;margin-bottom:4px}
.gu .fun .ft{font-family:'NSG',sans-serif}
.fun .tx{flex:1}
.fun img{width:96px;height:80px;object-fit:contain}
.foot{width:794px;margin:0 auto;padding:26px 34px 34px;text-align:center;font-family:Inter,'Segoe UI',Arial,sans-serif;font-size:15px;font-weight:400;letter-spacing:2.4px;white-space:pre;color:$sageText;background:$sheet}
.foot a{color:$linkText;font-weight:400;text-decoration:underline;text-decoration-color:$sageText}
@page{margin:0}
.page{width:794px;margin:0 auto;overflow:hidden;background:$sheet;font-family:Inter,'Segoe UI',Arial,sans-serif;color:$cream}
#p-gu .bar button:disabled{opacity:.5}
#p-en{page:en}
#p-gu{page:gu}
@media print{.bar{display:none}.page{margin:0;break-after:page}#p-gu{break-after:auto}}
</style></head><body>
<div class="bar"><button id="dl" onclick="downloadPdf()" disabled>Download PDF</button>
<span id="status">Preparing your PDF...</span>
<button onclick="printCard()" style="background:#444">Print</button></div>
<div class="page" id="p-en">
${_section(bird, false, photoUrl: photoUrl, comesFrom: comesFromEn, first: true)}
$foot
</div>
<div class="page" id="p-gu">
${_section(bird, true, photoUrl: photoUrl, comesFrom: comesFromGu, first: false)}
$foot
</div>
<script>
// Each language becomes ONE page as tall as its content, so no card is cut
// between pages and the PDF is the same on every phone and printer.
function fitPages(){
  var css='';
  ['en','gu'].forEach(function(n){
    var el=document.getElementById('p-'+n);
    el.style.height='auto';
    var h=Math.ceil(el.getBoundingClientRect().height)+2;
    el.style.height=h+'px';
    css+='@page '+n+'{size:794px '+h+'px;margin:0}';
  });
  var st=document.getElementById('pagesize');
  if(!st){st=document.createElement('style');st.id='pagesize';document.head.appendChild(st);}
  st.textContent=css;
}
function printCard(){fitPages();window.print();}
window.addEventListener('beforeprint',fitPages);
</script>
<script>
var BG='$sheetHex';
$_pdfScript
</script>
</body></html>''';
}
