/* @ds-bundle: {"format":4,"namespace":"Anduv","components":[{"name":"Buton"},{"name":"Panel"},{"name":"Rozet"},{"name":"SkorKarti"},{"name":"SekmeCubugu"},{"name":"DilSecimi"},{"name":"Imza"}]} */
(function(){
var R=window.React, h=R.createElement;
function cx(){return Array.prototype.filter.call(arguments,Boolean).join(" ");}
function Buton(p){var tur=p.tur||"sessiz";var rest=Object.assign({},p);delete rest.tur;delete rest.children;delete rest.className;
 return h("button",Object.assign({},rest,{className:cx("an-btn","an-btn-"+tur,p.className)}),p.children);}
function Panel(p){return h("section",{className:cx("an-panel",p.className)},
 p.baslik?h("header",{className:cx("an-panel-bas",p.bant==="bordo"&&"an-panel-bas-bordo")},h("span",null,p.baslik),p.sag?h("span",{className:"an-panel-sag"},p.sag):null):null,
 h("div",{className:"an-panel-ic"},p.children));}
function Rozet(p){return h("span",{className:"an-rozet an-rozet-"+(p.ton||"notr")},p.children);}
function SkorKarti(p){return h("div",{className:cx("an-skor",p.canli&&"an-skor-canli")},
 h("div",{className:"an-skor-ust"},p.canli?h("span",{className:"an-canli"},h("i",null),"CANLI"):h("span",null,"MAÇ SONU"),h("span",{className:"an-rakam"},p.dakika?p.dakika+"'":"")),
 h("div",{className:"an-skor-satir"},h("span",{className:"an-takim"},p.ev),h("span",{className:"an-skor-sayi"},p.evGol,h("b",null,"–"),p.depGol),h("span",{className:"an-takim an-takim-sag"},p.dep)));}
function SekmeCubugu(p){
 var ref=R.useRef(null), anahtar=p.anahtar||"an-sekme";
 R.useLayoutEffect(function(){try{var x=sessionStorage.getItem(anahtar);if(ref.current&&x)ref.current.scrollLeft=+x;}catch(e){}},[]);
 function kaydir(){try{sessionStorage.setItem(anahtar,ref.current.scrollLeft);}catch(e){}}
 var st=R.useState(p.secili||0), sec=st[0], setSec=st[1];
 return h("nav",{className:"an-sekme",ref:ref,onScroll:kaydir,role:"tablist"},(p.sekmeler||[]).map(function(s,i){
  return h("button",{key:i,role:"tab","aria-selected":i===sec,className:cx("an-sekme-b",i===sec&&"an-sekme-secili"),onClick:function(){setSec(i);p.onSec&&p.onSec(i);}},s);}));}
function DilSecimi(p){var diller=p.diller||[["tr","Türkçe"],["en","English"],["az","Azərbaycanca"],["kk","Қазақша"],["uz","Oʻzbekcha"],["de","Deutsch"]];
 var st=R.useState(p.secili||"tr"),s=st[0],set=st[1];
 return h("div",{className:"an-dil"},h("div",{className:"an-dil-bas"},"Dil / Language"),
  h("div",{className:"an-dil-liste"},diller.map(function(d){return h("button",{key:d[0],className:cx("an-dil-b",s===d[0]&&"an-dil-secili"),onClick:function(){set(d[0]);p.onSec&&p.onSec(d[0]);}},h("span",{className:"an-dil-kod"},d[0].toUpperCase()),d[1]);})));}
function Imza(p){return h("div",{className:cx("an-imza",p.className)},h("span",null,"Bir Mr. Anduv",h("b",null,"!")," yapımıdır."),h("span",{className:"an-imza-yil"},"1923"));}
window.Anduv=Object.assign(window.Anduv||{},{Buton:Buton,Panel:Panel,Rozet:Rozet,SkorKarti:SkorKarti,SekmeCubugu:SekmeCubugu,DilSecimi:DilSecimi,Imza:Imza});
})();
