"""
Draws simple, realistic-looking product illustrations (SVG) for unbranded
goods: fruit, vegetables, herbs, grains, eggs, meat. These are original
drawings, so there are no copyright issues.

Usage: python3 scripts/product-art/generate.py apps/miniapp/public/products
"""
import math
import os
import random
import sys

S = 512
CX, CY = 256, 270


def esc(s):
    return s


class Art:
    def __init__(self, bg=('#FBF7EF', '#EFE6D6')):
        self.defs = []
        self.body = []
        self.n = 0
        self.bg = bg

    def gid(self):
        self.n += 1
        return f'g{self.n}'

    def radial(self, stops, cx=0.35, cy=0.3, r=0.75):
        i = self.gid()
        st = ''.join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stops)
        self.defs.append(f'<radialGradient id="{i}" cx="{cx}" cy="{cy}" r="{r}">{st}</radialGradient>')
        return f'url(#{i})'

    def linear(self, stops, x1=0, y1=0, x2=0, y2=1):
        i = self.gid()
        st = ''.join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in stops)
        self.defs.append(f'<linearGradient id="{i}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{st}</linearGradient>')
        return f'url(#{i})'

    def add(self, s):
        self.body.append(s)

    def clip(self, shape):
        i = self.gid()
        self.defs.append(f'<clipPath id="{i}">{shape}</clipPath>')
        return f'url(#{i})'

    def shadow(self, cx=CX, cy=430, rx=150, ry=22, o=0.18):
        f = self.radial([(0, f'rgba(60,45,25,{o})'), (1, 'rgba(60,45,25,0)')], 0.5, 0.5, 0.5)
        self.add(f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{f}"/>')

    def svg(self):
        bg = self.radial([(0, self.bg[0]), (1, self.bg[1])], 0.5, 0.4, 0.8)
        return (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {S} {S}" width="{S}" height="{S}">'
            f'<defs>{"".join(self.defs)}</defs><rect width="{S}" height="{S}" fill="{bg}"/>'
            # keep the subject inside the centre so portrait crops (cards) don't cut it
            + '<g transform="translate(256 262) scale(0.84) translate(-256 -256)">'
            + ''.join(self.body)
            + '</g></svg>'
        )


def shade(hex_color, f):
    """f<1 darker, f>1 lighter."""
    h = hex_color.lstrip('#')
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    if f < 1:
        r, g, b = (int(c * f) for c in (r, g, b))
    else:
        r, g, b = (int(c + (255 - c) * (f - 1)) for c in (r, g, b))
    return f'#{max(0,min(255,r)):02x}{max(0,min(255,g)):02x}{max(0,min(255,b)):02x}'


def blob(cx, cy, rx, ry, jitter=0.0, seed=1, pts=14, rot=0):
    rnd = random.Random(seed)
    coords = []
    for i in range(pts):
        a = 2 * math.pi * i / pts + rot
        k = 1 + rnd.uniform(-jitter, jitter)
        coords.append((cx + math.cos(a) * rx * k, cy + math.sin(a) * ry * k))
    # smooth closed path (Catmull-Rom → Bezier)
    d = f'M{coords[0][0]:.1f},{coords[0][1]:.1f}'
    n = len(coords)
    for i in range(n):
        p0, p1, p2, p3 = coords[i - 1], coords[i], coords[(i + 1) % n], coords[(i + 2) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += f' C{c1[0]:.1f},{c1[1]:.1f} {c2[0]:.1f},{c2[1]:.1f} {p2[0]:.1f},{p2[1]:.1f}'
    return d + 'Z'


def glossy(a, cx, cy, rx, ry, base, jitter=0.03, seed=1, light=1.35, dark=0.62, rot=0):
    fill = a.radial([(0, shade(base, light)), (0.55, base), (1, shade(base, dark))], 0.36, 0.3, 0.85)
    a.add(f'<path d="{blob(cx, cy, rx, ry, jitter, seed, rot=rot)}" fill="{fill}"/>')
    hl = a.radial([(0, 'rgba(255,255,255,0.55)'), (1, 'rgba(255,255,255,0)')], 0.5, 0.5, 0.5)
    a.add(f'<ellipse cx="{cx - rx*0.38:.0f}" cy="{cy - ry*0.42:.0f}" rx="{rx*0.28:.0f}" ry="{ry*0.18:.0f}" fill="{hl}" transform="rotate(-25 {cx - rx*0.38:.0f} {cy - ry*0.42:.0f})"/>')


def leaf(a, x, y, length, angle, color='#5E9B3A', width=0.38):
    g = a.linear([(0, shade(color, 1.25)), (1, shade(color, 0.75))], 0, 0, 1, 1)
    w = length * width
    a.add(
        f'<g transform="translate({x},{y}) rotate({angle})">'
        f'<path d="M0,0 C{w},{-length*0.25} {w*0.8},{-length*0.8} 0,{-length} C{-w*0.8},{-length*0.8} {-w},{-length*0.25} 0,0Z" fill="{g}"/>'
        f'<path d="M0,-4 L0,{-length*0.92}" stroke="{shade(color,0.6)}" stroke-width="2.5" opacity="0.5"/></g>'
    )


def stem(a, x, y, h=34, angle=10, color='#6B4A2B'):
    a.add(f'<path d="M{x},{y} q{angle},{-h*0.5} {angle*1.6},{-h}" stroke="{color}" stroke-width="9" fill="none" stroke-linecap="round"/>')


# ---------- single round fruits / veg ----------

def apple(color, seed=1, bg=None):
    a = Art(bg or ('#FFF8F2', '#F3E3D3'))
    a.shadow()
    glossy(a, CX - 70, CY + 30, 105, 98, shade(color, 0.92), 0.02, seed + 3)
    glossy(a, CX + 55, CY + 10, 125, 118, color, 0.02, seed)
    a.add(f'<path d="M{CX+40},{CY-95} q8,10 30,4" stroke="{shade(color,0.5)}" stroke-width="5" fill="none" opacity="0.5"/>')
    stem(a, CX + 52, CY - 98, 46, 6)
    leaf(a, CX + 62, CY - 128, 70, 62)
    return a


def pear(color='#C9C23A'):
    a = Art(('#FBFAEF', '#ECE8CF'))
    a.shadow(rx=120)
    for dx, sc, sd in ((-70, 0.85, 4), (50, 1, 1)):
        cx = CX + dx
        base = shade(color, 0.92) if dx < 0 else color
        fill = a.radial([(0, shade(base, 1.35)), (0.55, base), (1, shade(base, 0.6))], 0.36, 0.35, 0.85)
        r = 105 * sc
        d = (f'M{cx},{CY-150*sc} C{cx+40*sc},{CY-150*sc} {cx+50*sc},{CY-60*sc} {cx+r*0.9},{CY+10*sc} '
             f'C{cx+r*1.2},{CY+80*sc} {cx+r},{CY+150*sc} {cx},{CY+150*sc} C{cx-r},{CY+150*sc} {cx-r*1.2},{CY+80*sc} {cx-r*0.9},{CY+10*sc} '
             f'C{cx-50*sc},{CY-60*sc} {cx-40*sc},{CY-150*sc} {cx},{CY-150*sc}Z')
        a.add(f'<path d="{d}" fill="{fill}"/>')
        stem(a, cx, CY - 148 * sc, 30, 8)
    leaf(a, CX + 62, CY - 165, 60, 55)
    return a


def citrus(color, small=False, peel_dots=True, oval=1.0, bg=('#FFF9EC', '#F6E7C7')):
    a = Art(bg)
    a.shadow()
    r = 95 if small else 120
    spots = [(CX - 85, CY + 35, 0.9, 3), (CX + 60, CY + 5, 1, 1)]
    for x, y, sc, sd in spots:
        glossy(a, x, y, r * sc * oval, r * sc, color if sc == 1 else shade(color, 0.93), 0.015, sd)
        if peel_dots:
            rnd = random.Random(sd)
            for _ in range(40):
                ang = rnd.uniform(0, 2 * math.pi)
                rr = rnd.uniform(0, r * sc * 0.85)
                a.add(f'<circle cx="{x+math.cos(ang)*rr*oval:.0f}" cy="{y+math.sin(ang)*rr:.0f}" r="1.6" fill="{shade(color,0.8)}" opacity="0.45"/>')
    if oval > 1:  # lemon tips
        a.add(f'<ellipse cx="{CX+60+r*oval-4}" cy="{CY+5}" rx="14" ry="10" fill="{shade(color,0.85)}"/>')
    leaf(a, CX + 70, CY - r + 10, 75, 50, '#4E8A2E')
    return a


def tomato(color='#E0412B'):
    a = Art(('#FFF5F0', '#F4DCD2'))
    a.shadow()
    for x, y, r, sd in ((CX - 80, CY + 40, 95, 2), (CX + 55, CY + 10, 120, 1)):
        glossy(a, x, y, r * 1.08, r * 0.92, color if sd == 1 else shade(color, 0.92), 0.04, sd)
        # calyx
        pts = []
        for i in range(10):
            ang = -math.pi / 2 + i * math.pi / 5
            rr = 38 if i % 2 == 0 else 12
            pts.append(f'{x+math.cos(ang)*rr*1.2:.0f},{y-r*0.88+math.sin(ang)*rr*0.5:.0f}')
        a.add(f'<polygon points="{" ".join(pts)}" fill="#3F7D2A"/>')
        a.add(f'<rect x="{x-5}" y="{y-r*0.88-22}" width="10" height="24" rx="4" fill="#3F7D2A"/>')
    return a


def onion(color='#C98B4A', red=False):
    a = Art(('#FBF6EE', '#EEDFCB'))
    a.shadow()
    base = '#9B3A6A' if red else color
    for x, y, sc, sd in ((CX - 75, CY + 40, 0.85, 3), (CX + 50, CY + 15, 1, 1)):
        r = 115 * sc
        fill = a.radial([(0, shade(base, 1.4)), (0.6, base), (1, shade(base, 0.6))], 0.38, 0.35, 0.85)
        d = (f'M{x},{y-r*1.25} C{x+r*0.25},{y-r*0.9} {x+r*1.05},{y-r*0.6} {x+r},{y+r*0.1} '
             f'C{x+r*0.95},{y+r*0.75} {x+r*0.45},{y+r*0.95} {x},{y+r*0.95} C{x-r*0.45},{y+r*0.95} {x-r*0.95},{y+r*0.75} {x-r},{y+r*0.1} '
             f'C{x-r*1.05},{y-r*0.6} {x-r*0.25},{y-r*0.9} {x},{y-r*1.25}Z')
        a.add(f'<path d="{d}" fill="{fill}"/>')
        for k in (-0.55, -0.2, 0.2, 0.55):
            a.add(f'<path d="M{x+k*r*0.3:.0f},{y-r*1.1:.0f} Q{x+k*r*1.5:.0f},{y:.0f} {x+k*r*0.5:.0f},{y+r*0.9:.0f}" stroke="{shade(base,0.7)}" stroke-width="3" fill="none" opacity="0.45"/>')
        a.add(f'<path d="M{x},{y-r*1.22} q-6,-30 4,-48" stroke="{shade(base,0.6)}" stroke-width="7" fill="none" stroke-linecap="round"/>')
        a.add(f'<path d="M{x-14},{y+r*0.93} q14,14 28,0" stroke="#E9D9B6" stroke-width="6" fill="none"/>')
    return a


def potato(color='#C9A26A', spots=True, seed=5, bg=('#FAF5EC', '#EADCC5')):
    a = Art(bg)
    a.shadow()
    for x, y, rx, ry, sd, rot in ((CX - 80, CY + 45, 110, 80, seed + 1, 0.3), (CX + 55, CY + 5, 135, 95, seed, -0.2)):
        glossy(a, x, y, rx, ry, color, 0.09, sd, 1.25, 0.65, rot)
        if spots:
            rnd = random.Random(sd)
            for _ in range(7):
                a.add(f'<ellipse cx="{x+rnd.uniform(-rx*0.6,rx*0.6):.0f}" cy="{y+rnd.uniform(-ry*0.5,ry*0.5):.0f}" rx="5" ry="3" fill="{shade(color,0.6)}" opacity="0.6"/>')
    return a


def beet():
    a = Art(('#FBF3F3', '#EED8DB'))
    a.shadow()
    for x, y, sc in ((CX - 70, CY + 40, 0.85), (CX + 55, CY + 20, 1)):
        for ang in (-30, -5, 20):
            leaf(a, x, y - 100 * sc, 120 * sc, ang, '#4C8B39')
            a.add(f'<path d="M{x},{y-90*sc} l{ang*1.6*sc:.0f},{-80*sc:.0f}" stroke="#A3284F" stroke-width="7"/>')
        glossy(a, x, y, 110 * sc, 105 * sc, '#8E1F45', 0.05, 2)
        a.add(f'<path d="M{x},{y+100*sc} q8,40 -6,70" stroke="#7A1A3B" stroke-width="5" fill="none"/>')
    return a


def turnip(top='#8B4A9C', bottom='#F2EEE6', greens=True):
    a = Art(('#FAF7F4', '#E9E2DA'))
    a.shadow()
    for x, y, sc in ((CX - 70, CY + 45, 0.82), (CX + 55, CY + 20, 1)):
        if greens:
            for ang in (-25, 0, 25):
                leaf(a, x, y - 95 * sc, 115 * sc, ang, '#5C9A3C')
        fill = a.linear([(0, shade(top, 1.15)), (0.45, top), (0.55, bottom), (1, shade(bottom, 0.85))], 0, 0, 0, 1)
        a.add(f'<path d="{blob(x, y, 110*sc, 100*sc, 0.03, 3)}" fill="{fill}"/>')
        hl = a.radial([(0, 'rgba(255,255,255,0.5)'), (1, 'rgba(255,255,255,0)')], 0.5, 0.5, 0.5)
        a.add(f'<ellipse cx="{x-40*sc:.0f}" cy="{y-40*sc:.0f}" rx="{30*sc:.0f}" ry="{18*sc:.0f}" fill="{hl}"/>')
        a.add(f'<path d="M{x},{y+98*sc} q6,30 -4,52" stroke="{shade(bottom,0.7)}" stroke-width="4" fill="none"/>')
    return a


def garlic():
    a = Art(('#FBF9F5', '#ECE6DC'))
    a.shadow()
    for x, y, sc in ((CX - 75, CY + 45, 0.82), (CX + 50, CY + 15, 1)):
        r = 110 * sc
        fill = a.radial([(0, '#FFFFFF'), (0.6, '#F1E9DC'), (1, '#C9B9A2')], 0.38, 0.35, 0.85)
        d = (f'M{x},{y-r*1.15} C{x+r*0.3},{y-r*0.8} {x+r*1.1},{y-r*0.5} {x+r},{y+r*0.2} '
             f'C{x+r*0.9},{y+r*0.8} {x+r*0.4},{y+r*0.9} {x},{y+r*0.9} C{x-r*0.4},{y+r*0.9} {x-r*0.9},{y+r*0.8} {x-r},{y+r*0.2} '
             f'C{x-r*1.1},{y-r*0.5} {x-r*0.3},{y-r*0.8} {x},{y-r*1.15}Z')
        a.add(f'<path d="{d}" fill="{fill}"/>')
        for k in (-0.6, -0.25, 0.1, 0.45, 0.75):
            a.add(f'<path d="M{x+k*r*0.2:.0f},{y-r*1.05:.0f} Q{x+k*r*1.4:.0f},{y:.0f} {x+k*r*0.6:.0f},{y+r*0.88:.0f}" stroke="#C8B79C" stroke-width="3" fill="none" opacity="0.7"/>')
        a.add(f'<path d="M{x-20},{y+r*0.9} q20,18 40,0" stroke="#B8A68A" stroke-width="5" fill="none"/>')
    return a


def pumpkin():
    a = Art(('#FFF7EC', '#F4E0C3'))
    a.shadow(rx=180)
    base = '#E58A2E'
    for k, w in ((-1, 0.62), (1, 0.62), (0, 0.7)):
        cx = CX + k * 75
        fill = a.radial([(0, shade(base, 1.3)), (0.6, base), (1, shade(base, 0.62))], 0.4, 0.35, 0.8)
        a.add(f'<ellipse cx="{cx}" cy="{CY+30}" rx="{170*w:.0f}" ry="130" fill="{fill}"/>')
    a.add(f'<path d="M{CX},{CY-95} q-6,-40 18,-62" stroke="#5E7A2E" stroke-width="18" fill="none" stroke-linecap="round"/>')
    leaf(a, CX + 20, CY - 120, 80, 60, '#4E8A2E')
    return a


def cabbage(color='#9CC46A', red=False):
    a = Art(('#F6FAF0', '#DEE9CF'))
    a.shadow(rx=170)
    base = '#7A3D7E' if red else color
    for i, (r, op) in enumerate(((175, 1), (150, 1), (120, 1), (88, 1))):
        fill = a.radial([(0, shade(base, 1.35 + i * 0.05)), (0.7, shade(base, 1 + i * 0.05)), (1, shade(base, 0.7))], 0.4, 0.35, 0.8)
        a.add(f'<path d="{blob(CX + (i%2)*8, CY + 20 - i*6, r, r*0.88, 0.05, 10+i)}" fill="{fill}"/>')
        for v in range(4):
            ang = -2.2 + v * 0.55 + i * 0.3
            a.add(f'<path d="M{CX},{CY+40} Q{CX+math.cos(ang)*r*0.6:.0f},{CY+20+math.sin(ang)*r*0.5:.0f} {CX+math.cos(ang)*r*0.95:.0f},{CY+20+math.sin(ang)*r*0.85:.0f}" stroke="{shade(base,1.5)}" stroke-width="3" fill="none" opacity="0.55"/>')
    return a


def floret(color, head='#F3EBD3', broccoli=False):
    a = Art(('#F6F8F1', '#E2E7D6'))
    a.shadow(rx=170)
    if not broccoli:
        for ang in (-60, -20, 20, 60):
            leaf(a, CX, CY + 120, 170, ang, '#5E9B3A', 0.45)
    a.add(f'<path d="M{CX-40},{CY+150} L{CX-20},{CY+40} L{CX+20},{CY+40} L{CX+40},{CY+150}Z" fill="{"#7FAE4E" if broccoli else "#E6E0C6"}"/>')
    rnd = random.Random(3)
    for _ in range(26):
        x = CX + rnd.uniform(-120, 120)
        y = CY - 10 + rnd.uniform(-90, 50)
        r = rnd.uniform(34, 52)
        base = color if broccoli else head
        fill = a.radial([(0, shade(base, 1.3)), (0.7, base), (1, shade(base, 0.72))], 0.4, 0.35, 0.8)
        a.add(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r:.0f}" fill="{fill}"/>')
    return a


def watermelon():
    a = Art(('#F4FAF0', '#DDEAD3'))
    a.shadow(rx=190)
    fill = a.radial([(0, '#7BBF55'), (0.7, '#3E8A2E'), (1, '#24561C')], 0.38, 0.33, 0.85)
    a.add(f'<ellipse cx="{CX}" cy="{CY+20}" rx="200" ry="150" fill="{fill}"/>')
    c = a.clip(f'<ellipse cx="{CX}" cy="{CY+20}" rx="200" ry="150"/>')
    a.add(f'<g clip-path="{c}">')
    for k in range(-5, 6):
        a.add(f'<path d="M{CX+k*40},{CY-135} Q{CX+k*55},{CY+20} {CX+k*40},{CY+175}" stroke="#1F4E1A" stroke-width="16" fill="none" opacity="0.55"/>')
    a.add('</g>')
    # slice
    a.add(f'<path d="M{CX+40},{CY+150} A120,120 0 0 1 {CX+250},{CY+150}Z" fill="#2F7A2A"/>')
    a.add(f'<path d="M{CX+52},{CY+150} A108,108 0 0 1 {CX+238},{CY+150}Z" fill="#F4F0D8"/>')
    a.add(f'<path d="M{CX+62},{CY+150} A98,98 0 0 1 {CX+228},{CY+150}Z" fill="#E8434A"/>')
    for i in range(7):
        ang = math.pi + (i + 0.5) * math.pi / 7
        a.add(f'<ellipse cx="{CX+145+math.cos(ang)*60:.0f}" cy="{CY+150+math.sin(ang)*55:.0f}" rx="4" ry="7" fill="#2A1A10"/>')
    return a


def melon():
    a = Art(('#FFFAEE', '#F1E5C8'))
    a.shadow(rx=190)
    glossy(a, CX, CY + 20, 200, 130, '#E5C45A', 0.02, 1, 1.25, 0.7)
    c = a.clip(f'<ellipse cx="{CX}" cy="{CY+20}" rx="196" ry="126"/>')
    a.add(f'<g clip-path="{c}">')
    for k in range(-5, 6):
        a.add(f'<path d="M{CX-190},{CY+20+k*22} Q{CX},{CY-20+k*26} {CX+190},{CY+20+k*22}" stroke="#B89A3F" stroke-width="2.5" fill="none" opacity="0.45"/>')
    for k in range(-6, 7):
        a.add(f'<path d="M{CX+k*30},{CY-105} Q{CX+k*38},{CY+20} {CX+k*30},{CY+145}" stroke="#B89A3F" stroke-width="2.5" fill="none" opacity="0.45"/>')
    a.add('</g>')
    return a


def elongated(kind):
    a = Art(('#FBF7EF', '#EDE3D2'))
    a.shadow(rx=180)
    if kind in ('carrot', 'carrot_yellow'):
        base = '#F08A24' if kind == 'carrot' else '#F2C230'
        for dx, rot, sc in ((-50, 18, 0.9), (40, 8, 1)):
            g = a.linear([(0, shade(base, 1.3)), (0.5, base), (1, shade(base, 0.7))], 0, 0, 1, 0)
            a.add(f'<g transform="translate({CX+dx},{CY}) rotate({rot}) scale({sc})">')
            for ang in (-25, -8, 10, 26):
                leaf(a, 0, -150, 120, ang, '#4E9A33', 0.25)
            a.add(f'<path d="M-42,-150 C-46,-60 -20,80 0,190 C20,80 46,-60 42,-150 Q0,-170 -42,-150Z" fill="{g}"/>')
            for y in range(-120, 150, 32):
                a.add(f'<path d="M{-30+abs(y)*0.05:.0f},{y} q12,4 22,0" stroke="{shade(base,0.7)}" stroke-width="3" fill="none"/>')
            a.add('</g>')
    elif kind == 'cucumber':
        for dx, dy, rot in ((-30, 40, -12), (20, -20, -18)):
            g = a.linear([(0, '#8CC461'), (0.5, '#3E8A2E'), (1, '#24561C')], 0, 0, 0, 1)
            a.add(f'<g transform="translate({CX+dx},{CY+dy}) rotate({rot})"><rect x="-200" y="-45" width="400" height="90" rx="45" fill="{g}"/>')
            rnd = random.Random(dx)
            for _ in range(30):
                a.add(f'<circle cx="{rnd.uniform(-180,180):.0f}" cy="{rnd.uniform(-35,35):.0f}" r="3" fill="#C9E2A6" opacity="0.7"/>')
            a.add('<rect x="-200" y="-12" width="12" height="24" rx="5" fill="#6B8F2E"/></g>')
    elif kind == 'eggplant':
        for dx, rot, sc in ((-55, -25, 0.88), (45, -10, 1)):
            g = a.radial([(0, '#9A5BB0'), (0.6, '#4F2266'), (1, '#2A0F38')], 0.35, 0.35, 0.8)
            a.add(f'<g transform="translate({CX+dx},{CY+20}) rotate({rot}) scale({sc})">'
                  f'<path d="M-30,-140 C-80,-60 -120,40 -95,120 C-70,190 70,190 95,120 C120,40 80,-60 30,-140Z" fill="{g}"/>'
                  f'<path d="M-45,-140 Q0,-110 45,-140 Q20,-170 0,-175 Q-20,-170 -45,-140Z" fill="#4C7A2A"/>'
                  f'<rect x="-7" y="-205" width="14" height="40" rx="5" fill="#4C7A2A"/>'
                  f'<ellipse cx="-45" cy="0" rx="14" ry="50" fill="rgba(255,255,255,0.25)"/></g>')
    elif kind == 'banana':
        for i in range(4):
            g = a.linear([(0, '#FFE16A'), (0.6, '#F4C625'), (1, '#C79A12')], 0, 0, 0, 1)
            a.add(f'<g transform="translate({CX-10},{CY+10+i*18}) rotate({-8+i*7})">'
                  f'<path d="M-180,-40 C-120,60 120,60 180,-40 C150,10 -150,10 -180,-40Z" fill="{g}" stroke="#B88F10" stroke-width="2"/>'
                  f'<rect x="170" y="-52" width="22" height="16" rx="4" fill="#6B5418"/></g>')
    elif kind == 'ginger':
        base = '#D9B27A'
        for x, y, rx, ry, sd in ((CX - 80, CY + 30, 90, 55, 1), (CX + 30, CY, 110, 60, 2), (CX + 120, CY + 50, 70, 45, 3), (CX - 10, CY + 75, 80, 45, 4), (CX + 70, CY - 60, 50, 40, 5)):
            glossy(a, x, y, rx, ry, base, 0.12, sd, 1.2, 0.7)
            for k in range(3):
                a.add(f'<path d="M{x-rx*0.6+k*rx*0.5:.0f},{y-ry*0.5:.0f} q6,{ry*0.5:.0f} 0,{ry:.0f}" stroke="#A9865A" stroke-width="2" fill="none" opacity="0.6"/>')
    return a


def pepper(color, chili=False):
    a = Art(('#FFF7F2', '#F2DFD5'))
    a.shadow()
    if chili:
        for i, c in enumerate((color, shade(color, 0.85), '#3E8A2E')):
            g = a.linear([(0, shade(c, 1.3)), (0.5, c), (1, shade(c, 0.7))], 0, 0, 0, 1)
            a.add(f'<g transform="translate({CX-60+i*55},{CY+20}) rotate({-35+i*25})">'
                  f'<path d="M-22,-110 C-30,0 -10,90 10,150 C20,60 30,-20 22,-110Z" fill="{g}"/>'
                  f'<path d="M-24,-110 Q0,-125 24,-110 L10,-150" stroke="#3F6E25" stroke-width="10" fill="#3F6E25" stroke-linecap="round"/></g>')
        return a
    for x, y, sc, c in ((CX - 80, CY + 40, 0.82, shade(color, 0.92)), (CX + 50, CY + 15, 1, color)):
        r = 115 * sc
        for k in (-0.55, 0, 0.55):
            fill = a.radial([(0, shade(c, 1.4)), (0.6, c), (1, shade(c, 0.6))], 0.4, 0.3, 0.85)
            a.add(f'<ellipse cx="{x+k*r*0.75:.0f}" cy="{y+abs(k)*10:.0f}" rx="{r*0.55:.0f}" ry="{r:.0f}" fill="{fill}"/>')
        a.add(f'<path d="M{x},{y-r*0.95} q-4,-30 14,-46" stroke="#3F6E25" stroke-width="14" fill="none" stroke-linecap="round"/>')
        a.add(f'<ellipse cx="{x}" cy="{y-r*0.92}" rx="{r*0.4:.0f}" ry="14" fill="#4C7A2A"/>')
    return a


def grapes(color, dark):
    a = Art(('#F8F6F2', '#E7E1D8'))
    a.shadow(rx=130)
    rows = [7, 6, 6, 5, 4, 3, 2, 1]
    y = CY - 120
    for i, n in enumerate(rows):
        for j in range(n):
            x = CX - (n - 1) * 23 + j * 46 + (i % 2) * 6
            fill = a.radial([(0, shade(color, 1.45)), (0.6, color), (1, dark)], 0.35, 0.3, 0.8)
            a.add(f'<ellipse cx="{x}" cy="{y}" rx="27" ry="30" fill="{fill}"/>')
            a.add(f'<ellipse cx="{x-8}" cy="{y-10}" rx="6" ry="4" fill="rgba(255,255,255,0.55)"/>')
        y += 40
    a.add(f'<path d="M{CX},{CY-150} q-6,-40 20,-70" stroke="#6B4A2B" stroke-width="10" fill="none" stroke-linecap="round"/>')
    leaf(a, CX + 15, CY - 195, 100, 70, '#5E9B3A', 0.55)
    return a


def berries(kind):
    a = Art(('#FFF5F5', '#F2DADA'))
    a.shadow(rx=170)
    rnd = random.Random(7)
    spots = [(CX + rnd.uniform(-130, 130), CY + rnd.uniform(-40, 90)) for _ in range(9)]
    for x, y in sorted(spots, key=lambda p: p[1]):
        if kind == 'strawberry':
            g = a.radial([(0, '#FF7A6E'), (0.6, '#E0243A'), (1, '#9B1426')], 0.35, 0.3, 0.85)
            a.add(f'<path d="M{x},{y+60} C{x-55},{y+20} {x-55},{y-40} {x},{y-40} C{x+55},{y-40} {x+55},{y+20} {x},{y+60}Z" fill="{g}"/>')
            for _ in range(10):
                a.add(f'<ellipse cx="{x+rnd.uniform(-30,30):.0f}" cy="{y+rnd.uniform(-25,35):.0f}" rx="2" ry="3" fill="#F7E07A"/>')
            for ang in range(-60, 61, 30):
                leaf(a, x, y - 38, 26, ang, '#3F8A2A', 0.45)
        else:  # raspberry
            for k in range(14):
                ang = k * 2.4
                r = 6 + k * 2.2
                fill = a.radial([(0, '#FF7FA0'), (1, '#B5173F')], 0.35, 0.3, 0.8)
                a.add(f'<circle cx="{x+math.cos(ang)*r*0.9:.0f}" cy="{y+math.sin(ang)*r:.0f}" r="11" fill="{fill}"/>')
    return a


def pomegranate():
    a = Art(('#FFF5F3', '#F2DAD6'))
    a.shadow()
    glossy(a, CX - 20, CY + 20, 150, 140, '#B5233A', 0.04, 2)
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        rr = 40 if i % 2 == 0 else 22
        pts.append(f'{CX-20+math.cos(ang)*rr:.0f},{CY-135+math.sin(ang)*rr*0.6:.0f}')
    a.add(f'<polygon points="{" ".join(pts)}" fill="#8E1A2C"/>')
    # opened half
    a.add(f'<ellipse cx="{CX+130}" cy="{CY+105}" rx="95" ry="70" fill="#8E1A2C"/>')
    a.add(f'<ellipse cx="{CX+130}" cy="{CY+100}" rx="82" ry="58" fill="#F5D9C5"/>')
    rnd = random.Random(4)
    for _ in range(45):
        x, y = CX + 130 + rnd.uniform(-70, 70), CY + 100 + rnd.uniform(-45, 45)
        if ((x - CX - 130) / 75) ** 2 + ((y - CY - 100) / 50) ** 2 < 1:
            a.add(f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="8" ry="10" fill="#D8213F" stroke="#FF8A9A" stroke-width="1.5"/>')
    return a


def kiwi(gold=False):
    a = Art(('#F8F8EE', '#E6E6D2'))
    a.shadow()
    glossy(a, CX - 60, CY + 10, 135, 105, '#8A6A3E', 0.03, 1, 1.15, 0.7)
    flesh = '#E9C93A' if gold else '#7DB83E'
    a.add(f'<circle cx="{CX+95}" cy="{CY+80}" r="105" fill="#7A5A33"/>')
    a.add(f'<circle cx="{CX+95}" cy="{CY+80}" r="96" fill="{a.radial([(0, shade(flesh,1.5)), (0.4, flesh), (1, shade(flesh,0.85))],0.5,0.5,0.5)}"/>')
    a.add(f'<circle cx="{CX+95}" cy="{CY+80}" r="26" fill="#F6F2D8"/>')
    for i in range(22):
        ang = i * 2 * math.pi / 22
        a.add(f'<ellipse cx="{CX+95+math.cos(ang)*42:.0f}" cy="{CY+80+math.sin(ang)*42:.0f}" rx="3" ry="6" fill="#2A1E10" transform="rotate({math.degrees(ang)+90:.0f} {CX+95+math.cos(ang)*42:.0f} {CY+80+math.sin(ang)*42:.0f})"/>')
    return a


def avocado():
    a = Art(('#F6F8EE', '#E2E8D2'))
    a.shadow()
    for x, flip in ((CX - 70, 1), (CX + 80, -1)):
        d = f'M{x},{CY-140} C{x+70},{CY-140} {x+60},{CY-40} {x+95},{CY+40} C{x+125},{CY+130} {x+60},{CY+165} {x},{CY+165} C{x-60},{CY+165} {x-125},{CY+130} {x-95},{CY+40} C{x-60},{CY-40} {x-70},{CY-140} {x},{CY-140}Z'
        a.add(f'<path d="{d}" fill="#2F4A1E"/>')
        if flip < 0:
            a.add(f'<path d="{d}" fill="{a.radial([(0,"#F2EE9A"),(0.7,"#C9D66A"),(1,"#7FA33A")],0.5,0.6,0.6)}" transform="translate({x} {CY+20}) scale(0.9) translate({-x} {-CY-20})"/>')
            glossy(a, x, CY + 70, 48, 50, '#9A5A2A', 0.01, 1)
    return a


def pineapple():
    a = Art(('#FFF9EC', '#F2E5C5'))
    a.shadow(rx=120)
    for ang in range(-50, 51, 20):
        leaf(a, CX, CY - 100, 150 - abs(ang), ang, '#3F8A3A', 0.18)
    fill = a.radial([(0, '#F2C04A'), (0.6, '#D8962A'), (1, '#8A5A16')], 0.4, 0.35, 0.8)
    a.add(f'<ellipse cx="{CX}" cy="{CY+60}" rx="105" ry="140" fill="{fill}"/>')
    c = a.clip(f'<ellipse cx="{CX}" cy="{CY+60}" rx="105" ry="140"/>')
    a.add(f'<g clip-path="{c}">')
    for k in range(-8, 8):
        a.add(f'<path d="M{CX-110},{CY+k*30} L{CX+110},{CY+k*30+90}" stroke="#8A5A16" stroke-width="3" opacity="0.5"/>')
        a.add(f'<path d="M{CX+110},{CY+k*30} L{CX-110},{CY+k*30+90}" stroke="#8A5A16" stroke-width="3" opacity="0.5"/>')
    a.add('</g>')
    a.add(f'<ellipse cx="{CX}" cy="{CY+60}" rx="105" ry="140" fill="none" stroke="#7A4E12" stroke-width="4"/>')
    return a


def peach():
    a = Art(('#FFF5EE', '#F4DFD0'))
    a.shadow()
    for x, y, sc, sd in ((CX - 75, CY + 40, 0.85, 3), (CX + 50, CY + 15, 1, 1)):
        fill = a.radial([(0, '#FFD9A0'), (0.5, '#F49A5A'), (0.85, '#D9503A'), (1, '#A0302A')], 0.3, 0.35, 0.85)
        a.add(f'<path d="{blob(x, y, 118*sc, 112*sc, 0.02, sd)}" fill="{fill}"/>')
        a.add(f'<path d="M{x+10},{y-105*sc} Q{x-25*sc},{y} {x+5},{y+105*sc}" stroke="#B5482F" stroke-width="3" fill="none" opacity="0.5"/>')
    leaf(a, CX + 60, CY - 95, 70, 50)
    return a


def quince():
    return apple('#E5C64A', seed=11, bg=('#FFFAEE', '#F1E6C8'))


def exotic(kind):
    a = Art(('#FBF4F7', '#ECDDE4'))
    a.shadow()
    if kind == 'dragon':
        glossy(a, CX, CY + 20, 115, 150, '#E23C82', 0.02, 1)
        for i in range(8):
            ang = i * 45
            a.add(f'<g transform="translate({CX+math.cos(math.radians(ang))*95:.0f},{CY+20+math.sin(math.radians(ang))*130:.0f}) rotate({ang+90})"><path d="M0,0 Q14,-30 0,-55 Q-6,-25 0,0Z" fill="#7FB83E"/></g>')
    else:  # passion fruit
        for x, y, sd in ((CX - 70, CY + 40, 2), (CX + 60, CY + 10, 1)):
            glossy(a, x, y, 105, 100, '#5E2A4E', 0.03, sd)
            rnd = random.Random(sd)
            for _ in range(20):
                a.add(f'<circle cx="{x+rnd.uniform(-70,70):.0f}" cy="{y+rnd.uniform(-60,60):.0f}" r="2.5" fill="#B987A8" opacity="0.6"/>')
    return a


# ---------- greens ----------

def herbs(color='#3F8A2E', fine=False, bg=('#F3F9EF', '#DCEAD2')):
    a = Art(bg)
    a.shadow(rx=110)
    rnd = random.Random(5)
    for i in range(22):
        ang = rnd.uniform(-38, 38)
        L = rnd.uniform(200, 280)
        x2 = CX + math.sin(math.radians(ang)) * L
        y2 = CY + 150 - math.cos(math.radians(ang)) * L
        a.add(f'<path d="M{CX},{CY+170} Q{CX+(x2-CX)*0.3:.0f},{CY+40} {x2:.0f},{y2:.0f}" stroke="{shade(color,0.8)}" stroke-width="4" fill="none"/>')
        for k in range(3 if not fine else 6):
            t = 0.55 + k * (0.15 if not fine else 0.08)
            lx = CX + (x2 - CX) * t
            ly = CY + 170 + (y2 - CY - 170) * t
            if fine:
                a.add(f'<path d="M{lx:.0f},{ly:.0f} l{rnd.uniform(-30,30):.0f},{rnd.uniform(-30,-10):.0f}" stroke="{shade(color,1.15)}" stroke-width="3"/>')
            else:
                leaf(a, lx, ly, rnd.uniform(36, 52), ang + rnd.uniform(-50, 50), color, 0.6)
    a.add(f'<rect x="{CX-30}" y="{CY+105}" width="60" height="18" rx="6" fill="#C9A26A"/>')
    return a


def lettuce(iceberg=False):
    a = Art(('#F4FAEF', '#DCEAD2'))
    a.shadow(rx=170)
    base = '#B9DB7A' if iceberg else '#7DBA4A'
    rnd = random.Random(2)
    for i in range(14 if not iceberg else 6):
        ang = i * (360 / (14 if not iceberg else 6))
        r = 150 if not iceberg else 120
        fill = a.radial([(0, shade(base, 1.4)), (1, shade(base, 0.75))], 0.5, 0.7, 0.8)
        a.add(f'<path d="{blob(CX+math.cos(math.radians(ang))*40, CY+20+math.sin(math.radians(ang))*30, r*0.7, r*0.55, 0.15, i)}" fill="{fill}" opacity="0.95"/>')
    if iceberg:
        glossy(a, CX, CY + 20, 120, 105, base, 0.05, 3, 1.3, 0.8)
    return a


# ---------- grains, dry goods ----------

def bowl_of(kind):
    a = Art(('#FBF6EE', '#ECDFCB'))
    a.shadow(rx=200, cy=440)
    # pile inside bowl
    specs = {
        'rice': ('#FAF7EE', '#D9D2C0', 8, 4, 700),
        'buckwheat': ('#A26E3E', '#6A4220', 8, 6, 450),
        'beans': ('#8E2F2A', '#5A1A16', 16, 10, 120),
        'chickpeas': ('#E5C78C', '#B99456', 15, 14, 130),
        'mung': ('#5E8A2E', '#3E5E1E', 8, 6, 380),
        'raisins': ('#7A3A2A', '#4A1E14', 12, 9, 170),
        'apricot': ('#F0A84A', '#B86A1E', 22, 18, 50),
        'dates': ('#7A3E1E', '#3E1E0E', 26, 14, 40),
        'walnut': ('#C9A26A', '#8A6A3A', 26, 22, 36),
        'sugar': ('#FFFFFF', '#E3E3E3', 6, 6, 600),
        'flour': ('#FFFFFF', '#EFEAE0', 0, 0, 0),
    }
    c1, c2, rx, ry, n = specs[kind]
    mound = a.radial([(0, '#FFFFFF' if kind in ('rice', 'sugar', 'flour') else shade(c1, 1.2)), (1, c2)], 0.5, 0.3, 0.8)
    a.add(f'<path d="M{CX-170},{CY+40} Q{CX},{CY-170} {CX+170},{CY+40}Z" fill="{mound}"/>')
    rnd = random.Random(9)
    for _ in range(n):
        x = rnd.uniform(-160, 160)
        top = -130 * (1 - (x / 170) ** 2)
        y = rnd.uniform(top + 10, 40)
        fill = a.radial([(0, shade(c1, 1.35)), (0.6, c1), (1, c2)], 0.35, 0.3, 0.8)
        if kind == 'walnut':
            a.add(f'<circle cx="{CX+x:.0f}" cy="{CY+y:.0f}" r="{rx}" fill="{fill}"/><path d="M{CX+x-rx*0.6:.0f},{CY+y:.0f} q{rx*0.6:.0f},-12 {rx*1.2:.0f},0" stroke="{c2}" stroke-width="3" fill="none"/>')
        else:
            a.add(f'<ellipse cx="{CX+x:.0f}" cy="{CY+y:.0f}" rx="{rx}" ry="{ry}" fill="{fill}" transform="rotate({rnd.uniform(0,180):.0f} {CX+x:.0f} {CY+y:.0f})"/>')
    bowl = a.linear([(0, '#F3E9D8'), (0.5, '#D9C3A0'), (1, '#A98A60')], 0, 0, 0, 1)
    a.add(f'<path d="M{CX-200},{CY+30} Q{CX-190},{CY+175} {CX},{CY+175} Q{CX+190},{CY+175} {CX+200},{CY+30}Z" fill="{bowl}"/>')
    a.add(f'<ellipse cx="{CX}" cy="{CY+30}" rx="200" ry="22" fill="none" stroke="#C9B08A" stroke-width="6"/>')
    return a


def sack(label_color='#C9A26A'):
    a = Art(('#FBF6EE', '#ECDFCB'))
    a.shadow(rx=170)
    g = a.linear([(0, '#F2E7CF'), (0.5, '#E0CFA9'), (1, '#B59B6E')], 0, 0, 1, 0)
    a.add(f'<path d="M{CX-130},{CY-110} Q{CX-160},{CY+60} {CX-140},{CY+165} L{CX+140},{CY+165} Q{CX+160},{CY+60} {CX+130},{CY-110} Q{CX},{CY-80} {CX-130},{CY-110}Z" fill="{g}"/>')
    a.add(f'<path d="M{CX-130},{CY-110} Q{CX},{CY-150} {CX+130},{CY-110} Q{CX},{CY-60} {CX-130},{CY-110}Z" fill="#FFFFFF"/>')
    a.add(f'<path d="M{CX-125},{CY-105} q60,-60 120,-40 q60,-30 130,40" fill="#FFFFFF" opacity="0.9"/>')
    for k in range(6):
        a.add(f'<path d="M{CX-140},{CY-60+k*36} q140,12 280,0" stroke="#C8B48A" stroke-width="2" fill="none" opacity="0.6"/>')
    a.add(f'<ellipse cx="{CX+150}" cy="{CY+150}" rx="70" ry="22" fill="#FFFFFF" opacity="0.95"/>')
    return a


def eggs():
    a = Art(('#FBF7F0', '#EDE2D0'))
    a.shadow(rx=200)
    tray = a.linear([(0, '#D9CBB0'), (1, '#A8977A')], 0, 0, 0, 1)
    a.add(f'<rect x="{CX-210}" y="{CY+40}" width="420" height="110" rx="24" fill="{tray}"/>')
    for row in range(2):
        for col in range(5):
            x = CX - 168 + col * 84
            y = CY + 30 - row * 70
            fill = a.radial([(0, '#FFF6EA'), (0.6, '#F0D2AE'), (1, '#C79A6A')], 0.35, 0.3, 0.8)
            a.add(f'<ellipse cx="{x}" cy="{y}" rx="38" ry="50" fill="{fill}"/>')
    return a


def meat(kind):
    a = Art(('#FBF3F1', '#EED9D5'))
    a.shadow(rx=190)
    if kind == 'chicken':
        for i, (dx, rot) in enumerate(((-70, -20), (50, 15), (-10, 5))):
            skin = a.radial([(0, '#FBD9A8'), (0.6, '#EBB57A'), (1, '#B87A42')], 0.4, 0.35, 0.8)
            a.add(f'<g transform="translate({CX+dx},{CY+20+i*10}) rotate({rot})">'
                  f'<rect x="-14" y="40" width="28" height="110" rx="12" fill="#F4EBDD"/>'
                  f'<circle cx="-14" cy="150" r="14" fill="#F4EBDD"/><circle cx="14" cy="150" r="14" fill="#F4EBDD"/>'
                  f'<path d="M0,-130 C80,-130 85,0 30,60 L-30,60 C-85,0 -80,-130 0,-130Z" fill="{skin}"/></g>')
    else:
        red = '#B8323A' if kind == 'beef' else '#C9505A'
        g = a.radial([(0, shade(red, 1.3)), (0.7, red), (1, shade(red, 0.6))], 0.4, 0.35, 0.8)
        a.add(f'<path d="{blob(CX, CY+20, 200, 125, 0.12, 4)}" fill="#F3E6DA"/>')
        a.add(f'<path d="{blob(CX, CY+20, 185, 110, 0.12, 4)}" fill="{g}"/>')
        rnd = random.Random(2)
        for _ in range(14):
            x, y = CX + rnd.uniform(-140, 140), CY + 20 + rnd.uniform(-70, 70)
            a.add(f'<path d="M{x:.0f},{y:.0f} q{rnd.uniform(-30,30):.0f},{rnd.uniform(-15,15):.0f} {rnd.uniform(20,50):.0f},{rnd.uniform(-10,10):.0f}" stroke="#F6E3E0" stroke-width="{rnd.uniform(2,5):.0f}" fill="none" opacity="0.8"/>')
    return a


def bread():
    a = Art(('#FBF5EA', '#EEDCC0'))
    a.shadow(rx=200)
    g = a.radial([(0, '#F2C27A'), (0.55, '#D68F3E'), (1, '#8A4E1A')], 0.45, 0.4, 0.75)
    a.add(f'<circle cx="{CX}" cy="{CY+20}" r="185" fill="{g}"/>')
    a.add(f'<circle cx="{CX}" cy="{CY+20}" r="95" fill="{a.radial([(0,"#F7E2B8"),(1,"#E2B776")],0.5,0.5,0.6)}"/>')
    rnd = random.Random(3)
    for _ in range(60):
        ang, rr = rnd.uniform(0, 2 * math.pi), rnd.uniform(0, 80)
        a.add(f'<circle cx="{CX+math.cos(ang)*rr:.0f}" cy="{CY+20+math.sin(ang)*rr:.0f}" r="2.5" fill="#B07A3A" opacity="0.7"/>')
    for i in range(12):
        ang = i * math.pi / 6
        a.add(f'<path d="M{CX+math.cos(ang)*110:.0f},{CY+20+math.sin(ang)*110:.0f} Q{CX+math.cos(ang+0.15)*140:.0f},{CY+20+math.sin(ang+0.15)*140:.0f} {CX+math.cos(ang)*170:.0f},{CY+20+math.sin(ang)*170:.0f}" stroke="#A86A2A" stroke-width="5" fill="none" opacity="0.5"/>')
    return a


ART = {
    'apple-red': lambda: apple('#D8303A'),
    'apple-yellow': lambda: apple('#E8C64A', seed=5),
    'apple-green': lambda: apple('#8CC04A', seed=7),
    'pear': pear,
    'quince': quince,
    'orange': lambda: citrus('#F28A1E'),
    'mandarin': lambda: citrus('#F59A2A', small=True),
    'lemon': lambda: citrus('#F2D23A', oval=1.25),
    'lime': lambda: citrus('#7DB83E', small=True, oval=1.15, bg=('#F5FAEE', '#E0ECCF')),
    'pomegranate': pomegranate,
    'peach': peach,
    'kiwi': kiwi,
    'kiwi-gold': lambda: kiwi(True),
    'avocado': avocado,
    'pineapple': pineapple,
    'banana': lambda: elongated('banana'),
    'grapes-green': lambda: grapes('#BFD86A', '#7E9A2E'),
    'grapes-red': lambda: grapes('#B8384E', '#5E1424'),
    'strawberry': lambda: berries('strawberry'),
    'raspberry': lambda: berries('raspberry'),
    'watermelon': watermelon,
    'melon': melon,
    'dragon-fruit': lambda: exotic('dragon'),
    'passion-fruit': lambda: exotic('passion'),
    'potato': potato,
    'onion': onion,
    'green-onion': lambda: herbs('#4E9A33', fine=True),
    'carrot': lambda: elongated('carrot'),
    'carrot-yellow': lambda: elongated('carrot_yellow'),
    'tomato': tomato,
    'tomato-pink': lambda: tomato('#E86A6A'),
    'cucumber': lambda: elongated('cucumber'),
    'eggplant': lambda: elongated('eggplant'),
    'ginger': lambda: elongated('ginger'),
    'cabbage': cabbage,
    'cabbage-red': lambda: cabbage(red=True),
    'cauliflower': lambda: floret('#F3EBD3'),
    'broccoli': lambda: floret('#4E8A2E', broccoli=True),
    'pepper-red': lambda: pepper('#D8303A'),
    'pepper-yellow': lambda: pepper('#F2C230'),
    'chili': lambda: pepper('#D8303A', chili=True),
    'garlic': garlic,
    'pumpkin': pumpkin,
    'beet': beet,
    'radish': lambda: turnip('#C9304A', '#F7F2EC'),
    'turnip': turnip,
    'herbs': herbs,
    'dill': lambda: herbs('#5E9A3A', fine=True),
    'lettuce': lettuce,
    'iceberg': lambda: cabbage('#CFE59A'),
    'rice': lambda: bowl_of('rice'),
    'buckwheat': lambda: bowl_of('buckwheat'),
    'beans': lambda: bowl_of('beans'),
    'chickpeas': lambda: bowl_of('chickpeas'),
    'mung': lambda: bowl_of('mung'),
    'raisins': lambda: bowl_of('raisins'),
    'dried-apricot': lambda: bowl_of('apricot'),
    'dates': lambda: bowl_of('dates'),
    'walnuts': lambda: bowl_of('walnut'),
    'sugar': lambda: bowl_of('sugar'),
    'flour': sack,
    'eggs': eggs,
    'beef': lambda: meat('beef'),
    'lamb': lambda: meat('lamb'),
    'chicken': lambda: meat('chicken'),
    'bread': bread,
}

if __name__ == '__main__':
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for name, fn in ART.items():
        with open(os.path.join(out, f'{name}.svg'), 'w') as f:
            f.write(fn().svg())
    print(len(ART), 'images')
