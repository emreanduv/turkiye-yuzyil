#!/usr/bin/env python3
"""Wear OS saat yüzü için PNG kaynaklarını üretir (arka plan, ibreler, ambiyans çerçevesi, önizleme)."""
import math, os, random, subprocess, tempfile
HERE=os.path.dirname(os.path.abspath(__file__)); RES=os.path.join(HERE,"..","watchface","src","main","res","drawable-nodpi")
NAVY0="#0E1428"; NAVY="#1E2A4F"; NAVY2="#2E3F72"; AL="#E30A17"; GOK="#27AFD9"; ALTIN="#FFCC00"
W=450; c=225
def star(cx,cy,R,rot=-18):
    r=R*0.382; return " ".join(f"{cx+(R if i%2==0 else r)*math.cos(math.radians(rot+i*36)):.2f},{cy+(R if i%2==0 else r)*math.sin(math.radians(rot+i*36)):.2f}" for i in range(10))
def crescent(cx,cy,R,fill,idp):
    return f'<mask id="{idp}"><circle cx="{cx}" cy="{cy}" r="{R}" fill="#fff"/><circle cx="{cx+R*0.25}" cy="{cy}" r="{R*0.8}" fill="#000"/></mask><circle cx="{cx}" cy="{cy}" r="{R}" fill="{fill}" mask="url(#{idp})"/>'

# Resmî Türk Bayrağı oranları (2893 sayılı Kanun ve Tüzük; G = bayrak eni, R = dış çember yarıçapı = G/4):
#   iç çember: çap 2/5 G (yarıçap 0.8R), merkezi dışarıdan uçum yönüne 1/16 G = 0.25R
#   yıldız çevrel çemberi: çap 1/4 G = R (yarıçap 0.5R); bir ucu hilale (direğe) bakar ve iç çemberin ekseni
#   direk tarafında kestiği noktadan (-0.55R) bu uca uzaklık 1/3 G = 4/3 R (Tüzük m.4/G) → yıldız merkezi +1.2833R.
#   Hilal + yıldız toplam genişlik: -R ... +1.7833R (orta nokta +0.3917R).
AY_ORTA = 0.391667
def ay_yildiz_yildiz(cx, cy, R):
    """Hilalin dış çember merkezi (cx,cy) ve yarıçapı R için resmî yıldız noktaları."""
    return star(cx + R*(-0.55 + 4/3 + 0.5), cy, R*0.5, rot=180)
def streaks(n,seed):
    rnd=random.Random(seed); o=[]
    for i in range(n):
        x=rnd.uniform(-135,540); L=rnd.uniform(.15,.6)*W; op=rnd.uniform(.04,.16)
        o.append(f'<line x1="{x:.1f}" y1="{W+20}" x2="{x+L*.55:.1f}" y2="{W+20-L:.1f}" stroke="#fff" stroke-opacity="{op:.2f}" stroke-width="1" stroke-linecap="round" transform="translate(0,{-rnd.uniform(0,W*.9):.1f})"/>')
    return "".join(o)
def ticks(amb=False):
    o=""
    for i in range(60):
        a=math.radians(i*6-90); big=i%5==0
        if amb and not big: continue
        r1=c-14; r2=r1-(18 if big else 7)
        col = AL if (i==0 and not amb) else ("#F2F4F8" if big else "#A9B3CC")
        o+=f'<line x1="{c+r1*math.cos(a):.1f}" y1="{c+r1*math.sin(a):.1f}" x2="{c+r2*math.cos(a):.1f}" y2="{c+r2*math.sin(a):.1f}" stroke="{col}" stroke-width="{(2.5 if amb else 4) if big else 1.5}" stroke-linecap="round" stroke-opacity="{1 if big else .7}"/>'
    return o
def svg(body,defs=""):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {W}" width="{W}" height="{W}"><defs><filter id="b" filterUnits="userSpaceOnUse" x="0" y="0" width="450" height="450"><feGaussianBlur stdDeviation="4"/></filter><filter id="sh" filterUnits="userSpaceOnUse" x="0" y="0" width="450" height="450"><feDropShadow dx="0" dy="3" stdDeviation="3" flood-color="#000" flood-opacity=".55"/></filter>{defs}</defs>{body}</svg>'
def plate(x,y,r): return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{NAVY0}" fill-opacity=".55" stroke="{NAVY2}"/>'
bg_defs=f'<radialGradient id="bg" cx=".5" cy=".42" r=".62"><stop offset="0" stop-color="#22305A"/><stop offset=".7" stop-color="{NAVY}"/><stop offset="1" stop-color="{NAVY0}"/></radialGradient><radialGradient id="gl" cx=".78" cy=".85" r=".6"><stop offset="0" stop-color="{AL}" stop-opacity=".5"/><stop offset="1" stop-color="{AL}" stop-opacity="0"/></radialGradient><clipPath id="cl"><circle cx="{c}" cy="{c}" r="{c}"/></clipPath>'
bg=(f'<g clip-path="url(#cl)"><rect width="{W}" height="{W}" fill="url(#bg)"/><rect width="{W}" height="{W}" fill="url(#gl)"/>{streaks(22,"saat")}</g>'
    f'<circle cx="{c}" cy="{c}" r="{c-3}" fill="none" stroke="{NAVY2}" stroke-width="2"/>{ticks()}'
    f'<g transform="translate(0,-8)"><g filter="url(#b)" opacity=".7">{crescent(c-26*AY_ORTA,118,26,AL,"k1")}</g>{crescent(c-26*AY_ORTA,118,26,AL,"k2")}<polygon points="{ay_yildiz_yildiz(c-26*AY_ORTA,118,26)}" fill="#fff"/></g>'
    f'{plate(122,c,40)}{plate(328,c,40)}<rect x="{c-62}" y="292" width="124" height="44" rx="16" fill="{NAVY0}" fill-opacity=".6" stroke="{NAVY2}"/>'
    f'<text x="{c}" y="372" text-anchor="middle" font-family="Barlow Condensed" font-weight="700" font-size="13" letter-spacing="3" fill="{ALTIN}" fill-opacity=".85">1923</text>')
amb=f'{ticks(True)}<text x="{c}" y="372" text-anchor="middle" font-family="Barlow Condensed" font-weight="700" font-size="13" letter-spacing="3" fill="#A9B3CC">1923</text>'
def hand(length,width,col,tail,glow=False):
    g=f'<line x1="{c}" y1="{c+tail}" x2="{c}" y2="{c-length}" stroke="{col}" stroke-width="{width+6}" stroke-linecap="round" opacity=".5" filter="url(#b)"/>' if glow else ""
    return g+f'<line x1="{c}" y1="{c+tail}" x2="{c}" y2="{c-length}" stroke="{col}" stroke-width="{width}" stroke-linecap="round" filter="url(#sh)"/>'
files={
 "arkaplan": svg(bg,bg_defs),
 "ambiyans_cerceve": svg(amb),
 "akrep": svg(hand(105,9,"#F2F4F8",18)),
 "yelkovan": svg(hand(165,6,"#F2F4F8",18)),
 "saniye": svg(hand(180,2.5,AL,30,True)+f'<circle cx="{c}" cy="{c}" r="9" fill="{AL}" filter="url(#sh)"/><circle cx="{c}" cy="{c}" r="3.5" fill="#fff"/>'),
}
with tempfile.TemporaryDirectory() as t:
    for n,s in files.items():
        p=os.path.join(t,n+".svg"); open(p,"w").write(s)
        subprocess.run(["rsvg-convert",p,"-o",os.path.join(RES,n+".png")],check=True)
    # önizleme: tasarım sistemindeki tam kadran
    src=os.path.join(HERE,"..","..","..","mr-anduv-1923","svg","saat","kadran-analog-wearos.svg")
    subprocess.run(["rsvg-convert",src,"-w","450","-o",os.path.join(RES,"onizleme.png")],check=True)
    subprocess.run(["rsvg-convert",os.path.join(HERE,"..","..","..","mr-anduv-1923","svg","logolar","mr-anduv-1923-muhur.svg"),"-w","192","-o",os.path.join(RES,"simge.png")],check=True)
print("tamam")
