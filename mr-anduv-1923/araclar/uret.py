#!/usr/bin/env python3
"""Mr. Anduv! 1923 — görsel üretici.
Tüm duvar kâğıtlarını, saat kadranlarını, logoları ve simgeleri SVG olarak üretir;
ardından rsvg-convert ile PNG çıktılarını alır.
Kullanım:  python3 araclar/uret.py   (mr-anduv-1923/ klasöründen)
Gerekli yazı tipleri: Barlow Condensed, Inter, JetBrains Mono (fontlar/ klasöründe).
"""
import math, os, random, re, subprocess
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
for d in ["svg/arkaplanlar","svg/saat","svg/logolar","svg/simgeler","png/arkaplanlar","png/saat","png/logolar","png/simgeler"]:
    os.makedirs(d, exist_ok=True)
import random, math
random.seed(1923)
NAVY0="#0E1428"; NAVY="#1E2A4F"; NAVY2="#2E3F72"; AL="#E30A17"; BORDO="#A11E2F"; GOK="#27AFD9"; ALTIN="#FFCC00"

def star(cx,cy,R,r=None,rot=-90):
    r = r or R*0.382
    pts=[]
    for i in range(10):
        a=math.radians(rot+i*36); rr=R if i%2==0 else r
        pts.append(f"{cx+rr*math.cos(a):.2f},{cy+rr*math.sin(a):.2f}")
    return " ".join(pts)

def crescent(cx,cy,R,fill,idp):
    # dış çember eksi iç çember (resmî oran: iç çap 0.8R, merkez kayması 0.25R)
    return f'''<mask id="{idp}"><circle cx="{cx}" cy="{cy}" r="{R}" fill="#fff"/><circle cx="{cx+R*0.25}" cy="{cy}" r="{R*0.8}" fill="#000"/></mask>

<circle cx="{cx}" cy="{cy}" r="{R}" fill="{fill}" mask="url(#{idp})"/>'''

# Resmî Türk Bayrağı oranları (2893 sayılı Kanun ve Tüzük; G = bayrak eni, R = dış çember yarıçapı = G/4):
#   iç çember: çap 2/5 G (yarıçap 0.8R), merkezi dışarıdan uçum yönüne 1/16 G = 0.25R
#   yıldız çevrel çemberi: çap 1/4 G = R (yarıçap 0.5R); bir ucu hilale (direğe) bakar ve iç çemberin ekseni
#   direk tarafında kestiği noktadan (-0.55R) bu uca uzaklık 1/3 G = 4/3 R (Tüzük m.4/G) → yıldız merkezi +1.2833R.
#   Hilal + yıldız toplam genişlik: -R ... +1.7833R (orta nokta +0.3917R).
AY_ORTA = 0.391667
def ay_yildiz_yildiz(cx, cy, R):
    """Hilalin dış çember merkezi (cx,cy) ve yarıçapı R için resmî yıldız noktaları."""
    return star(cx + R*(-0.55 + 4/3 + 0.5), cy, R*0.5, rot=180)

def streaks(w,h,n,seed):
    rnd=random.Random(seed); out=[]
    for i in range(n):
        x=rnd.uniform(-0.3*w,1.2*w); L=rnd.uniform(0.15,0.6)*h; op=rnd.uniform(0.04,0.16); sw=rnd.uniform(0.6,2.4)*w/1000
        dx=L*0.55; out.append(f'<line x1="{x:.1f}" y1="{h+20:.1f}" x2="{x+dx:.1f}" y2="{h+20-L:.1f}" stroke="#fff" stroke-opacity="{op:.2f}" stroke-width="{max(sw,0.8):.2f}" stroke-linecap="round" transform="translate(0,{-rnd.uniform(0,h*0.9):.1f})"/>')
    return "\n".join(out)


SAHNELER={
 "gece":  {"ust":"#0E1428","orta":"#1E2A4F","alt":"#3A1B33","parilti":"#E30613","parilti2":"#A11E2F","cizgi":"#FFFFFF","nokta":.10,"rakam":.07},
 "safak": {"ust":"#1E2A4F","orta":"#5B4A7A","alt":"#E8896A","parilti":"#FFB070","parilti2":"#E30613","cizgi":"#FFFFFF","nokta":.08,"rakam":.10},
 "gun":   {"ust":"#7FB3DA","orta":"#BFD9EE","alt":"#F4F5F8","parilti":"#FFE08A","parilti2":"#FFCC00","cizgi":"#FFFFFF","nokta":.18,"rakam":.22},
 "aksam": {"ust":"#22305A","orta":"#6A2A4A","alt":"#C8102E","parilti":"#FF7A3C","parilti2":"#A11E2F","cizgi":"#FFFFFF","nokta":.08,"rakam":.09},
}
def wallpaper(w,h,name,sahne="gece",klasor="svg/arkaplanlar"):
    P=SAHNELER[sahne]
    s=min(w,h); ratio=w/h
    if ratio<0.8:   cx,cy,R,numsize,numy = w*0.5, h*0.41, w*0.21, w*0.48, h*0.89
    elif ratio>1.2: cx,cy,R,numsize,numy = w*0.70, h*0.435, h*0.176, h*0.39, h*0.93
    else:           cx,cy,R,numsize,numy = w*0.5, h*0.40, w*0.20, w*0.30, h*0.92
    svg=f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">
<defs>
<linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{P['ust']}"/><stop offset=".55" stop-color="{P['orta']}"/><stop offset="1" stop-color="{P['alt']}"/></linearGradient>
<radialGradient id="glowR" cx=".85" cy=".92" r=".75"><stop offset="0" stop-color="{P['parilti']}" stop-opacity=".75"/><stop offset=".45" stop-color="{P['parilti2']}" stop-opacity=".35"/><stop offset="1" stop-color="{P['parilti2']}" stop-opacity="0"/></radialGradient>
<radialGradient id="glowC" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="{AL}" stop-opacity=".55"/><stop offset="1" stop-color="{AL}" stop-opacity="0"/></radialGradient>
<filter id="blur" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="{s*0.012:.1f}"/></filter>
<pattern id="dots" width="{s*0.03:.1f}" height="{s*0.03:.1f}" patternUnits="userSpaceOnUse"><circle cx="{s*0.015:.1f}" cy="{s*0.015:.1f}" r="{s*0.0016:.2f}" fill="#fff" fill-opacity="{P['nokta']}"/></pattern>
</defs>
<rect width="{w}" height="{h}" fill="url(#g)"/>
<rect width="{w}" height="{h}" fill="url(#glowR)"/>
<rect width="{w}" height="{h}" fill="url(#dots)"/>
{streaks(w,h,46,name)}
<g opacity=".9">
<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{R*2.0:.1f}" fill="url(#glowC)"/>
'''
    for rr,op in [(1.55,.10),(1.85,.07),(2.2,.05)]:
        svg+=f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{R*rr:.1f}" fill="none" stroke="#fff" stroke-opacity="{op}" stroke-width="{s*0.002:.2f}"/>\n'
    svg+=f'<path d="M {cx-R*1.55:.1f} {cy:.1f} A {R*1.55:.1f} {R*1.55:.1f} 0 0 1 {cx:.1f} {cy-R*1.55:.1f}" fill="none" stroke="{GOK}" stroke-opacity=".55" stroke-width="{s*0.004:.2f}" stroke-linecap="round"/>\n'
    ax = cx - R*AY_ORTA   # hilal+yıldız birlikte ortalansın
    svg+=f'<g filter="url(#blur)" opacity=".7">{crescent(round(ax,1),round(cy,1),round(R,1),AL,"m1")}</g>\n'
    svg+=crescent(round(ax,1),round(cy,1),round(R,1),AL,"m2")+"\n"
    sx=cx+R*0.62
    svg+=f'<polygon points="{ay_yildiz_yildiz(ax,cy,R)}" fill="{AL}" filter="url(#blur)" opacity=".8"/>\n'
    svg+=f'<polygon points="{ay_yildiz_yildiz(ax,cy,R)}" fill="#fff"/>\n'
    svg+=f'<path d="M {ax-R*0.97:.1f} {cy+R*0.2:.1f} A {R:.1f} {R:.1f} 0 0 1 {ax+R*0.2:.1f} {cy-R*0.98:.1f}" fill="none" stroke="#fff" stroke-opacity=".55" stroke-width="{s*0.003:.2f}" stroke-linecap="round"/>\n'
    svg+='</g>\n'
    svg+=f'<text x="{w*0.5:.1f}" y="{numy:.1f}" text-anchor="middle" font-family="Barlow Condensed, Arial Narrow, Helvetica, sans-serif" font-weight="700" font-size="{numsize:.1f}" fill="#fff" fill-opacity="{P['rakam']}" letter-spacing="{numsize*0.02:.1f}">1923</text>\n</svg>\n'
    open(f"{klasor}/{name}.svg","w").write(svg)

BOYUTLAR={
 "gece-ufku-iphone":(1290,2796), "gece-ufku-android":(1440,3200), "gece-ufku-ipad":(2732,2732),
 "gece-ufku-masaustu-4k":(3840,2160), "gece-ufku-macbook":(2880,1800), "gece-ufku-masaustu-fhd":(1920,1080),
 "gece-ufku-apple-watch":(416,496), "gece-ufku-wear-os":(454,454),
}
for n,(w,h) in BOYUTLAR.items(): wallpaper(w,h,n)
# macOS dinamik duvar kâğıdı sahneleri (3456x2160, 16:10)
os.makedirs("svg/macos-dinamik",exist_ok=True); os.makedirs("png/macos-dinamik",exist_ok=True)
for i,sh in enumerate(["safak","gun","aksam","gece"]): wallpaper(3456,2160,f"{i}-{sh}",sh,"svg/macos-dinamik")
os.chdir("svg")
os.makedirs("Arkaplanlar",exist_ok=True)
import shutil; shutil.copy("arkaplanlar/gece-ufku-apple-watch.svg","Arkaplanlar/gece-ufku-saat.svg")
for a,b in [("Saat","saat"),("Logolar","logolar"),("Simgeler","simgeler")]: os.makedirs(a,exist_ok=True)
# ---------- round watch face (Wear OS) 450x450 ----------
W=450; c=225
s=f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {W}" width="{W}" height="{W}">
<defs>
<radialGradient id="bg" cx=".5" cy=".42" r=".62"><stop offset="0" stop-color="#22305A"/><stop offset=".7" stop-color="{NAVY}"/><stop offset="1" stop-color="{NAVY0}"/></radialGradient>
<radialGradient id="gl" cx=".78" cy=".85" r=".6"><stop offset="0" stop-color="{AL}" stop-opacity=".5"/><stop offset="1" stop-color="{AL}" stop-opacity="0"/></radialGradient>
<filter id="b"><feGaussianBlur stdDeviation="4"/></filter>
<filter id="sh" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="3" stdDeviation="3" flood-color="#000" flood-opacity=".55"/></filter>
<clipPath id="cl"><circle cx="{c}" cy="{c}" r="{c}"/></clipPath>
</defs>
<g clip-path="url(#cl)">
<rect width="{W}" height="{W}" fill="url(#bg)"/><rect width="{W}" height="{W}" fill="url(#gl)"/>
{streaks(W,W,22,"saat")}
</g>
<circle cx="{c}" cy="{c}" r="{c-3}" fill="none" stroke="{NAVY2}" stroke-width="2"/>
'''
for i in range(60):
    a=math.radians(i*6-90); big=i%5==0
    r1=c-14; r2=r1-(18 if big else 7)
    col = AL if i==0 else ("#F2F4F8" if big else "#A9B3CC")
    s+=f'<line x1="{c+r1*math.cos(a):.1f}" y1="{c+r1*math.sin(a):.1f}" x2="{c+r2*math.cos(a):.1f}" y2="{c+r2*math.sin(a):.1f}" stroke="{col}" stroke-width="{4 if big else 1.5}" stroke-linecap="round" stroke-opacity="{1 if big else .7}"/>\n'
# 19-23 arc on top? subtle crescent+star at 12 below
s+=f'<g transform="translate(0,-8)"><g filter="url(#b)" opacity=".7">{crescent(c-26*AY_ORTA,118,26,AL,"k1")}</g>{crescent(c-26*AY_ORTA,118,26,AL,"k2")}<polygon points="{ay_yildiz_yildiz(c-26*AY_ORTA,118,26)}" fill="#fff"/></g>\n'
# complications: left battery ring, right date, bottom step
def comp(x,y,label,val,col,frac):
    r=34; L=2*math.pi*r
    return f'''<g><circle cx="{x}" cy="{y}" r="{r+6}" fill="{NAVY0}" fill-opacity=".55" stroke="{NAVY2}"/>
<circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="{NAVY2}" stroke-width="5"/>
<circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="{col}" stroke-width="5" stroke-linecap="round" stroke-dasharray="{L*frac:.1f} {L:.1f}" transform="rotate(-90 {x} {y})"/>
<text x="{x}" y="{y+3}" text-anchor="middle" font-family="JetBrains Mono, Menlo, monospace" font-weight="700" font-size="17" fill="#F2F4F8">{val}</text>
<text x="{x}" y="{y+19}" text-anchor="middle" font-family="Inter, Helvetica, sans-serif" font-weight="600" font-size="9" letter-spacing=".8" fill="#A9B3CC">{label}</text></g>\n'''
s+=comp(122,c,"PİL","82",GOK,.82)
s+=comp(328,c,"ADIM","7.4K",ALTIN,.74)
s+=f'''<g><rect x="{c-62}" y="292" width="124" height="44" rx="16" fill="{NAVY0}" fill-opacity=".6" stroke="{NAVY2}"/>
<text x="{c}" y="313" text-anchor="middle" font-family="Barlow Condensed, Arial Narrow, sans-serif" font-weight="700" font-size="20" fill="#F2F4F8">KMC  2 <tspan fill="{AL}">–</tspan> 1  DST</text>
<text x="{c}" y="328" text-anchor="middle" font-family="Inter, Helvetica, sans-serif" font-weight="600" font-size="9" letter-spacing=".8" fill="{GOK}">CANLI · 67'</text></g>
<text x="{c}" y="372" text-anchor="middle" font-family="Barlow Condensed, Arial Narrow, sans-serif" font-weight="700" font-size="13" letter-spacing="3" fill="{ALTIN}" fill-opacity=".85">1923</text>
'''
# hands at 10:09:30
def hand(angle,length,width,col,tail=18,glow=False):
    a=math.radians(angle-90); x2=c+length*math.cos(a); y2=c+length*math.sin(a); x1=c-tail*math.cos(a); y1=c-tail*math.sin(a)
    g=f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{col}" stroke-width="{width+6}" stroke-linecap="round" opacity=".5" filter="url(#b)"/>' if glow else ""
    return g+f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{col}" stroke-width="{width}" stroke-linecap="round" filter="url(#sh)"/>\n'
s+=hand(10*30+9*0.5,105,9,"#F2F4F8")
s+=hand(9*6+0.5*6,165,6,"#F2F4F8")
s+=hand(30*6,180,2.5,AL,tail=30,glow=True)
s+=f'<circle cx="{c}" cy="{c}" r="9" fill="{AL}" filter="url(#sh)"/><circle cx="{c}" cy="{c}" r="3.5" fill="#fff"/>\n</svg>\n'
open("Saat/kadran-analog-wearos.svg","w").write(s)

# ---------- digital rectangular face (Apple Watch concept, 416x496) ----------
W,H=416,496
d=open("Arkaplanlar/gece-ufku-saat.svg").read()
inner=d.split(">",1)[1].rsplit("</svg>",1)[0]
inner=inner.replace('id="','id="d_').replace('url(#','url(#d_')
# drop the faint 1923 numeral of wallpaper
import re
inner=re.sub(r'<text[^>]*>1923</text>','',inner)
s=f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">
<defs><clipPath id="r"><rect width="{W}" height="{H}" rx="72"/></clipPath>
<linearGradient id="fade" x1="0" y1="0" x2="0" y2="1"><stop offset=".35" stop-color="{NAVY0}" stop-opacity="0"/><stop offset="1" stop-color="{NAVY0}" stop-opacity=".85"/></linearGradient>
<filter id="tsh"><feDropShadow dx="0" dy="4" stdDeviation="6" flood-color="#000" flood-opacity=".6"/></filter></defs>
<g clip-path="url(#r)"><rect width="416" height="496" fill="#0E1428"/><g transform="translate(-21,-50) scale(1.1)">{inner}</g><rect width="{W}" height="{H}" fill="url(#fade)"/>
<text x="34" y="62" font-family="Inter, Helvetica, sans-serif" font-weight="600" font-size="20" fill="{GOK}">PAZ 29</text>
<text x="{W-34}" y="62" text-anchor="end" font-family="Inter, Helvetica, sans-serif" font-weight="600" font-size="20" fill="{ALTIN}">★ 1923</text>
<text x="{W/2}" y="330" text-anchor="middle" font-family="Barlow Condensed, Arial Narrow, sans-serif" font-weight="700" font-size="128" fill="#fff" letter-spacing="2" filter="url(#tsh)">23:41</text>
<g><rect x="24" y="364" width="176" height="104" rx="16" fill="{NAVY0}" fill-opacity=".72" stroke="{NAVY2}"/>
<text x="40" y="392" font-family="Inter, Helvetica, sans-serif" font-weight="600" font-size="13" letter-spacing="1" fill="#A9B3CC">CANLI · 67'</text>
<text x="40" y="440" font-family="JetBrains Mono, Menlo, monospace" font-weight="700" font-size="34" fill="#F2F4F8">2<tspan fill="{AL}">–</tspan>1</text>
<circle cx="180" cy="388" r="5" fill="{AL}"/></g>
<g><rect x="216" y="364" width="176" height="104" rx="16" fill="{NAVY0}" fill-opacity=".72" stroke="{NAVY2}"/>
<text x="232" y="392" font-family="Inter, Helvetica, sans-serif" font-weight="600" font-size="13" letter-spacing="1" fill="#A9B3CC">BORSA</text>
<text x="232" y="440" font-family="JetBrains Mono, Menlo, monospace" font-weight="700" font-size="30" fill="#3CC79B">▲ 2.4%</text></g>
</g></svg>
'''
open("Saat/kadran-dijital-apple-watch.svg","w").write(s)

# ---------- logo seal ----------
# Marka mührü: ay-yıldız YOK (devlet amblemi; SMK m.5/1-g, ğ). Ufuktan doğan kırmızı ışık + 1923.
# Yarım disk ufuk çizgisinin üstünde durur, iç yayı yoktur; hilal izlenimi vermez.
# Işın çizilmez: ışınlı güneş siyasi bir amblemi çağrıştırabilir (tarafsızlık kuralı).
ISIN = "".join(
    f'<line x1="{128+60*math.cos(math.radians(a)):.1f}" y1="{132-60*math.sin(math.radians(a)):.1f}" '
    f'x2="{128+(84 if i%2==0 else 74)*math.cos(math.radians(a)):.1f}" y2="{132-(84 if i%2==0 else 74)*math.sin(math.radians(a)):.1f}" '
    f'stroke="{ALTIN}" stroke-opacity="{.9 if i%2==0 else .55}" stroke-width="{5 if i%2==0 else 3.5}" stroke-linecap="round"/>'
    for i, a in enumerate(range(18, 163, 18)))
s=f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" width="256" height="256">
<defs><radialGradient id="bg" cx=".3" cy=".25" r=".9"><stop offset="0" stop-color="#2E3F72"/><stop offset=".6" stop-color="{NAVY}"/><stop offset="1" stop-color="{NAVY0}"/></radialGradient>
<radialGradient id="gl" cx=".5" cy=".55" r=".5"><stop offset="0" stop-color="{AL}" stop-opacity=".6"/><stop offset="1" stop-color="{AL}" stop-opacity="0"/></radialGradient>
<linearGradient id="gun" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FF4A3D"/><stop offset="1" stop-color="{AL}"/></linearGradient>
<clipPath id="ufuk"><rect x="0" y="0" width="256" height="132"/></clipPath>
<filter id="b"><feGaussianBlur stdDeviation="6"/></filter></defs>
<rect width="256" height="256" rx="56" fill="url(#bg)"/>
<rect x="28" y="40" width="200" height="140" fill="url(#gl)"/>
<rect x="3" y="3" width="250" height="250" rx="53" fill="none" stroke="#fff" stroke-opacity=".12" stroke-width="2"/>
<g clip-path="url(#ufuk)"><circle cx="128" cy="132" r="58" fill="{AL}" filter="url(#b)" opacity=".75"/><circle cx="128" cy="132" r="54" fill="url(#gun)"/></g>
<line x1="44" y1="133" x2="212" y2="133" stroke="{GOK}" stroke-width="3.5" stroke-linecap="round"/>
<line x1="70" y1="146" x2="186" y2="146" stroke="{GOK}" stroke-opacity=".45" stroke-width="2.5" stroke-linecap="round"/>
<line x1="96" y1="157" x2="160" y2="157" stroke="{GOK}" stroke-opacity=".25" stroke-width="2" stroke-linecap="round"/>
<text x="128" y="214" text-anchor="middle" font-family="Barlow Condensed, Arial Narrow, Helvetica, sans-serif" font-weight="700" font-size="44" letter-spacing="7" fill="{ALTIN}">1923</text>
</svg>
'''
open("Logolar/mr-anduv-1923-muhur.svg","w").write(s)
s=f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 520 140" width="520" height="140">
<rect width="520" height="140" rx="20" fill="{NAVY0}"/>
<g transform="translate(22,18) scale(.4)">{open("Logolar/mr-anduv-1923-muhur.svg").read().split(">",1)[1].rsplit("</svg>",1)[0].replace('id="','id="w').replace('url(#','url(#w')}</g>
<text x="140" y="82" font-family="Barlow Condensed, Arial Narrow, Helvetica, sans-serif" font-weight="700" font-size="64" fill="#F2F4F8">Mr. Anduv<tspan fill="{AL}">!</tspan></text>
<text x="142" y="112" font-family="Inter, Helvetica, sans-serif" font-weight="600" font-size="15" letter-spacing="2" fill="#A9B3CC">BİR MR. ANDUV! YAPIMIDIR · <tspan fill="{ALTIN}">1923</tspan></text>
</svg>
'''
open("Logolar/mr-anduv-yatay.svg","w").write(s)

# ---------- icons 24px, gok stroke ----------
icons={
"oyna":'<circle cx="12" cy="12" r="9"/><path d="M10 8.5v7l6-3.5z" fill="#27AFD9"/>',
"futbol":'<circle cx="12" cy="12" r="9"/><path d="M12 7.5l3.4 2.5-1.3 4h-4.2l-1.3-4z"/><path d="M12 3v4.5M15.4 10l4.4-1.5M14.1 14l2.7 3.9M9.9 14l-2.7 3.9M8.6 10L4.2 8.5"/>',
"kupa":'<path d="M8 4h8v5a4 4 0 0 1-8 0z"/><path d="M8 6H5a2.5 2.5 0 0 0 3 4M16 6h3a2.5 2.5 0 0 1-3 4"/><path d="M12 13v4M8.5 20h7M10 17h4"/>',
"harita":'<path d="M3.5 6.5l5-2 7 2.5 5-2v13l-5 2-7-2.5-5 2z"/><path d="M8.5 4.5v13M15.5 7v13"/>',
"saat":'<rect x="6.5" y="5" width="11" height="14" rx="3"/><path d="M9 5l.7-2.5h4.6L15 5M9 19l.7 2.5h4.6L15 19"/><path d="M12 9v3l2 1.5"/>',
"dil":'<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.6 2.6 3.8 5.6 3.8 9s-1.2 6.4-3.8 9c-2.6-2.6-3.8-5.6-3.8-9S9.4 5.6 12 3z"/>',
"ayar":'<circle cx="12" cy="12" r="3"/><path d="M12 2.8v2.6M12 18.6v2.6M2.8 12h2.6M18.6 12h2.6M5.5 5.5l1.8 1.8M16.7 16.7l1.8 1.8M5.5 18.5l1.8-1.8M16.7 7.3l1.8-1.8"/>',
"borsa":'<path d="M3.5 19.5h17"/><path d="M5 15.5l4.5-4.5 3.5 3 6-6.5"/><path d="M15 7.5h4v4"/>',
}
for n,p in icons.items():
    open(f"Simgeler/{n}.svg","w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="#27AFD9" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">{p}</svg>\n')

for a,b in [("Saat","saat"),("Logolar","logolar"),("Simgeler","simgeler")]:
    for f in os.listdir(a): shutil.move(os.path.join(a,f), os.path.join(b,f))
    os.rmdir(a)
shutil.rmtree("Arkaplanlar")
os.chdir("..")
# macOS klasör ikonu (menü uygulamasının "Klasörü boya" özelliği)
KX=470-58*AY_ORTA
open("svg/logolar/klasor-gece-ufku.svg","w").write(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">
<defs>
<linearGradient id="arka" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#22305A"/><stop offset="1" stop-color="#121A33"/></linearGradient>
<linearGradient id="on" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#2E3F72"/><stop offset=".6" stop-color="#1E2A4F"/><stop offset="1" stop-color="#3A1B33"/></linearGradient>
<radialGradient id="pr" cx=".82" cy=".9" r=".6"><stop offset="0" stop-color="{AL}" stop-opacity=".55"/><stop offset="1" stop-color="{AL}" stop-opacity="0"/></radialGradient>
<filter id="g" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="14"/></filter>
<filter id="sh" x="-10%" y="-10%" width="120%" height="130%"><feDropShadow dx="0" dy="14" stdDeviation="16" flood-color="#000" flood-opacity=".45"/></filter>
</defs>
<path d="M96 250 q0-40 40-40 h250 q28 0 44 22 l40 52 h418 q40 0 40 40 v520 q0 40-40 40 H136 q-40 0-40-40z" fill="url(#arka)" filter="url(#sh)"/>
<rect x="96" y="340" width="832" height="544" rx="44" fill="url(#on)"/>
<rect x="96" y="340" width="832" height="544" rx="44" fill="url(#pr)"/>
<rect x="98" y="342" width="828" height="540" rx="42" fill="none" stroke="#fff" stroke-opacity=".14" stroke-width="3"/>
<g opacity=".7" filter="url(#g)">{crescent(round(KX,1),600,145,AL,"kk1")}</g>{crescent(round(KX,1),600,145,AL,"kk2")}
<polygon points="{ay_yildiz_yildiz(KX,600,145)}" fill="#fff"/>
<text x="860" y="850" text-anchor="end" font-family="Barlow Condensed" font-weight="700" font-size="64" letter-spacing="8" fill="#FFCC00" fill-opacity=".9">1923</text>
</svg>''')

# PNG çıktıları
def png(svg, out, w=None):
    cmd=["rsvg-convert", svg, "-o", out] + (["-w",str(w)] if w else [])
    subprocess.run(cmd, check=True)
for f in sorted(os.listdir("svg/arkaplanlar")): png(f"svg/arkaplanlar/{f}", f"png/arkaplanlar/{f[:-4]}.png")
for f in sorted(os.listdir("svg/macos-dinamik")): png(f"svg/macos-dinamik/{f}", f"png/macos-dinamik/{f[:-4]}.png")
for f in sorted(os.listdir("svg/saat")): png(f"svg/saat/{f}", f"png/saat/{f[:-4]}.png")
for f in sorted(os.listdir("svg/logolar")):
    png(f"svg/logolar/{f}", f"png/logolar/{f[:-4]}.png", 1024)
png("svg/logolar/mr-anduv-1923-muhur.svg","png/logolar/mr-anduv-1923-muhur-512.png",512)
shutil.copy("png/logolar/klasor-gece-ufku.png", "../platformlar/macos/Kaynaklar/klasor-gece-ufku.png")
for f in sorted(os.listdir("svg/simgeler")): png(f"svg/simgeler/{f}", f"png/simgeler/{f[:-4]}.png", 96)
print("tamam")
