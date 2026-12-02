#!/usr/bin/env python3
"""tokens.json'dan her motor için renk/ölçü dosyaları üretir (tek kaynak).
Kullanım: python3 araclar/belirtec.py  (mr-anduv-1923/ klasöründen)"""
import json, os, re
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "belirtecler"))
t = json.load(open("tokens.json"))
themes = [x["id"] for x in t["color"]["themes"]]
colors = [(c["name"], c["value"] if isinstance(c["value"], dict) else {th: c["value"] for th in themes}, c.get("usage","")) for c in t["color"]["tokens"]]
lengths = [(x["name"], x["value"]) for fam in ("spacing","radius") for x in t[fam]["tokens"]]
def camel(n):
    p = n.split("-"); return p[0] + "".join(s.capitalize() for s in p[1:])
def pascal(n): return "".join(s.capitalize() for s in n.split("-"))
def rgb(h): h=h.lstrip("#"); return tuple(int(h[i:i+2],16) for i in (0,2,4))
HDR = "Mr. Anduv! 1923 tasarım belirteçleri — araclar/belirtec.py tarafından üretildi, elle düzenlemeyin."
# CSS
css = [f"/* {HDR} */", ":root, [data-tema=\"gece\"] {"]
css += [f"  --{n}: {v['gece']};" for n,v,_ in colors]
css += [f"  --{n}: {v};" for n,v in lengths]
for k,v in t["type"]["families"].items(): css.append(f"  --yazi-{k}: {v};")
css += ["}", "[data-tema=\"gun\"] {"] + [f"  --{n}: {v['gun']};" for n,v,_ in colors if v['gun']!=v['gece']] + ["}"]
open("mr-anduv-1923.css","w").write("\n".join(css)+"\n")
# Swift (SwiftUI)
sw = [f"// {HDR}", "import SwiftUI", "", "public enum Anduv1923 {", "    public enum Tema { case gece, gun }", ""]
for n,v,u in colors:
    a=rgb(v["gece"]); b=rgb(v["gun"])
    sw.append(f"    /// {u}")
    sw.append(f"    public static func {camel(n)}(_ t: Tema = .gece) -> Color {{ t == .gece ? Color(red: {a[0]/255:.4f}, green: {a[1]/255:.4f}, blue: {a[2]/255:.4f}) : Color(red: {b[0]/255:.4f}, green: {b[1]/255:.4f}, blue: {b[2]/255:.4f}) }}")
sw.append("")
for n,v in lengths: sw.append(f"    public static let {camel(n)}: CGFloat = {v.replace('px','')}")
sw += ["}", ""]
open("Anduv1923.swift","w").write("\n".join(sw))
# Kotlin (Jetpack Compose)
kt = [f"// {HDR}", "package com.anduv.tasarim", "", "import androidx.compose.ui.graphics.Color", "import androidx.compose.ui.unit.dp", ""]
for th in themes:
    kt.append(f"object Anduv1923{pascal(th)} {{")
    for n,v,u in colors: kt.append(f"    val {camel(n)} = Color(0xFF{v[th].lstrip('#').upper()}) // {u[:80]}")
    kt.append("}")
kt.append("object Anduv1923Olcu {")
for n,v in lengths: kt.append(f"    val {camel(n)} = {v.replace('px','')}.dp")
kt += ["}", ""]
open("Anduv1923.kt","w").write("\n".join(kt))
# C# (Unity)
cs = [f"// {HDR}", "using UnityEngine;", "", "namespace MrAnduv.Tasarim", "{", "    public static class Anduv1923", "    {", "        public enum Tema { Gece, Gun }"]
for n,v,u in colors:
    a=rgb(v["gece"]); b=rgb(v["gun"])
    cs.append(f"        /// <summary>{u}</summary>")
    cs.append(f"        public static Color {pascal(n)}(Tema t = Tema.Gece) => t == Tema.Gece ? new Color32({a[0]}, {a[1]}, {a[2]}, 255) : new Color32({b[0]}, {b[1]}, {b[2]}, 255);")
for n,v in lengths: cs.append(f"        public const float {pascal(n)} = {v.replace('px','')}f;")
cs += ["    }", "}", ""]
open("Anduv1923.cs","w").write("\n".join(cs))
# Godot (GDScript)
gd = [f"# {HDR}", "class_name Anduv1923", "extends RefCounted", ""]
for th in themes:
    gd.append(f"const {th.upper()} := {{")
    for n,v,_ in colors: gd.append(f"\t\"{n}\": Color(\"{v[th]}\"),")
    gd.append("}")
for n,v in lengths: gd.append(f"const {n.upper().replace('-','_')} := {v.replace('px','')}")
open("anduv_1923.gd","w").write("\n".join(gd)+"\n")
# JS (web/Capacitor oyunlar)
js = {"temalar": themes, "renk": {th: {n: v[th] for n,v,_ in colors} for th in themes}, "olcu": {n: int(v.replace('px','')) for n,v in lengths}, "yazi": t["type"]["families"]}
open("mr-anduv-1923.js","w").write(f"// {HDR}\nexport const Anduv1923 = {json.dumps(js, ensure_ascii=False, indent=2)};\nexport default Anduv1923;\n")
print("tamam:", sorted(os.listdir(".")))
