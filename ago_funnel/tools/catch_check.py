"""Checks for the Sugru catch on quick_pour_funnel_v6.scad (replaces the friction model of clip_check.py).

Each rear finger has a window that a flat Sugru pad (moulded with the printed stencil) sits in. The window's
front and back edges are square: a push along the AGO is caught by the pad. Its lower edge has a release
chamfer, so a firm straight lift springs the finger out over the pad. The tip has a lead chamfer.

Usage: python tools/catch_check.py <funnel.stl>   (part="funnel"; for the weight's position)
Reads the finger, pad and clearance parameters from the scad. Monte Carlo over material, friction, the real
gap at the pad, side-face draft, stencil and Sugru thickness, and the collar's sideways shift.
Finger stiffness: a cantilever from the top plane with the window's reduced width, integrated numerically.
"""
import sys, os, re, struct, numpy as np

scad = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'quick_pour_funnel_v6.scad')).read()
def num(name): return float(re.search(r'^%s\s*=\s*([^;]+);' % name, scad, re.M).group(1).split('//')[0])

def load(p):
    d = open(p, 'rb').read()
    if d[:5] == b'solid' and b'facet' in d[:400]:
        v = [list(map(float, l.split()[1:])) for l in d.decode().splitlines() if l.strip().startswith('vertex')]
        return np.array(v).reshape(-1, 3, 3)
    n = struct.unpack('<I', d[80:84])[0]
    a = np.frombuffer(d, dtype=np.dtype([('n', '<f4', 3), ('v', '<f4', (3, 3)), ('a', '<u2')]), count=n, offset=84)
    return a['v'].astype(float)

t, b, L = num('finger_t'), num('finger_w'), num('side_d')
side_clr, nub_h, nub_w, nub_hz, nub_zc = num('side_clr'), num('nub_h'), num('nub_w'), num('nub_hz'), num('nub_zc')
win_sy, win_sz = num('win_sy'), num('win_sz')
rel, lead, ch_x, tip_ch = np.radians(num('win_rel')), np.radians(num('tip_lead')), num('ch_x'), num('tip_ch')
fy = float(re.search(r'^finger_y\s*=\s*\[([^\]]+)\]', scad, re.M).group(1).split(',')[0])
win_w = nub_w + 2 * win_sy
win_top = -(nub_zc + nub_hz / 2 + win_sz)          # distances below the top plane (root at 0)
win_bot = -(nub_zc - nub_hz / 2 - win_sz)

f = load(sys.argv[1]); v0, v1, v2 = f[:, 0], f[:, 1], f[:, 2]
vol = np.einsum('ij,ij->i', v0, np.cross(v1, v2)) / 6
cg = ((v0 + v1 + v2) / 4 * vol[:, None]).sum(0) / vol.sum()
W = 0.085 * 9.81                                   # about 85 g as sliced
zmax = f[..., 2].max()

# --- finger compliance at distance a below the root: integral of (a - s)^2 / (E I(s))
s = np.linspace(0, L, 3001); ds = s[1] - s[0]
width = np.where((s > win_top) & (s < win_bot), b - win_w, b)
tb, tz = num('bar_t'), num('thick_z')
thick = np.clip(t + (s - tz), t, tb)                 # 45 deg outward thickening below thick_z
I = width * thick ** 3 / 12
def C(a, E):                                       # mm/N
    m = s <= a
    return (((a - s[m]) ** 2 / I[m]).sum() * ds) / E
def strain(P, a, E):                               # max over the root and the windowed section, %
    root = P * a * (t / 2) / (b * t ** 3 / 12) / E
    sec = P * max(a - win_top, 0) * (tb / 2) / ((b - win_w) * tb ** 3 / 12) / E
    return 100 * np.maximum(1.4 * root, sec)       # 1.4: notch at the root chamfer

rng = np.random.default_rng(3); n = 20000
E = rng.uniform(1700, 2100, n)
# real gap between the finger's inner face and the side face, at the pad height: the v6 skirt at clr 0.5
# measured 0.29 per side, so real = design - 0.21 (± 0.05 for that measurement), plus side-face draft
g = side_clr - rng.normal(0.21, 0.05, n) + abs(nub_zc) * np.tan(np.radians(rng.uniform(-0.5, 0.5, n)))
h = nub_h + rng.normal(0, 0.08, n)                 # stencil 1.4 ± layer error, scrape, slump
shift = rng.uniform(0, 1, n) * np.clip(g, 0, None) # collar pushed sideways, up to the far side's gap
e_rest = h - g                                     # how far the pad reaches into the window (centred)
e_min = h - g - shift                              # worst side when the collar is shoved sideways
e_ins = np.clip(h - g + shift, 0, None)            # the finger must spring out this far to pass (worst side)

# The bar below the window has two inner-face chamfers: the release ramp falling from the window edge and the
# lead ramp rising from the tip. Where they overlap the bar's inner face is a ridge, recessed r_min.
# d = depth below the window's lower edge; a = win_bot + d from the root.
mu_s = rng.uniform(0.5, 1.0, n)                    # PETG on cured Sugru (silicone rubber): high friction
bar_len = L - win_bot
d = np.linspace(0, bar_len, 141)
r_rel = ch_x - d * np.tan(rel)
r_tip = tip_ch - (bar_len - d) * np.tan(lead)
r = np.maximum(np.maximum(r_rel, r_tip), 0)
on_rel = r_rel >= r_tip                            # the release ramp side of the ridge
Cd = np.array([C(win_bot + x, 1900) for x in d]) * 1900   # compliance x E
i_pk = np.argmin(r); r_min = r[i_pk]; a_pk = win_bot + d[i_pk]
fac = lambda ang, m: (np.tan(ang) + m) / (1 - m * np.tan(ang))

# release (lift): the pad's lower edge climbs the release ramp; the push grows with the deflection
defl_rel = np.clip(e_rest[:, None] - r[None, on_rel], 0, None)
P_rel_d = defl_rel / (Cd[None, on_rel] / E[:, None])
F_rel1 = (P_rel_d * fac(rel, mu_s)[:, None]).max(1)                     # one finger, peak
F_lift = 2 * F_rel1 + W
# going on: the pad's upper edge climbs the lead ramp from the tip (worst side, collar shoved over)
on_tip = ~on_rel
defl_ins = np.clip(e_ins[:, None] - r[None, on_tip], 0, None)
P_ins_d = defl_ins / (Cd[None, on_tip] / E[:, None])
F_ins = 2 * (P_ins_d * fac(lead, mu_s)[:, None]).max(1)                  # both fingers at once
# largest bend: passing the ridge
P_pk = np.clip(e_ins - r_min, 0, None) / (C(a_pk, 1900) * 1900 / E)
eps = strain(P_pk, a_pk, E)

# forward tip (push toward the front at the top of the back wall): the pads block any y-motion of the
# windows, so the pivot must sit at the pads' height (z = -win_bot ± slack); the front wrap and tabs then push
# it forward. Resistance: the release of both fingers (vertical, at y = fy) and the weight.
alpha = np.arctan((num('well_wall_b') - num('well_edge')) / num('well_dep')); ta = np.tan(alpha)
y0 = num('well_edge') + num('tab_gap'); td = num('tab_d')
def tip(tabs):
    py = -np.concatenate([np.linspace(0, 80, 161), np.geomspace(81, 2000, 80)])
    pz = np.full_like(py, -win_bot)
    ok = pz <= -num('front_d')
    if tabs:
        for qy, qz in ((y0, 0.0), (y0 + td * ta, -td)):
            ok &= (qz - pz) <= (qy - py) * ta
    py, pz = py[ok], pz[ok]
    return ((W * (cg[1] - py))[None, :] + 2 * F_rel1[:, None] * (fy - py)[None, :]).__truediv__(zmax - pz).min(1)
F_tip_tabs, F_tip_none = tip(True), tip(False)

pc = lambda x, q: np.percentile(x, q)
kg = lambda x: x / 9.81
print(f"finger {b} x {L} x {t}, window {win_w:.1f} x {win_bot - win_top:.0f} at {win_top:.0f}-{win_bot:.0f} below the top; "
      f"pad {nub_w:.0f} x {nub_hz:.0f} x {nub_h} at y {fy:.0f}")
print(f"bar {bar_len:.1f} long; chamfer ridge recessed {r_min:.2f} at {a_pk:.1f} below the top; stiffness there {1/C(a_pk,1900):.1f} N/mm")
print(f"real gap at pad   p5 {pc(g,5):.2f}  median {np.median(g):.2f}  p95 {pc(g,95):.2f} mm")
print(f"pad reach into window: centred p5 {pc(e_rest,5):.2f} med {np.median(e_rest):.2f};  "
      f"collar shoved sideways (worst side) min {e_min.min():.2f} p5 {pc(e_min,5):.2f} mm")
print(f"pad reach max {e_rest.max():.2f} (release chamfer {ch_x});  spring-out to pass  max {e_ins.max():.2f} mm (tip chamfer {tip_ch}); bend at the ridge max {(e_ins - r_min).max():.2f};  strain p50 {np.median(eps):.2f} %  max {eps.max():.2f} % (root x1.4)")
print(f"push on (both)    median {np.median(F_ins):.0f} N ({kg(np.median(F_ins)):.1f} kg)  max {F_ins.max():.0f} N")
print(f"lift off (both)   p5 {pc(F_lift,5):.0f} N  median {np.median(F_lift):.0f} N ({kg(np.median(F_lift)):.1f} kg)  p95 {pc(F_lift,95):.0f} N")
print(f"tip by a push at the back wall top: with tabs p5 {pc(F_tip_tabs,5):.0f} N median {np.median(F_tip_tabs):.0f} N; "
      f"no tabs p5 {pc(F_tip_none,5):.0f} N")
print("slide along the AGO: blocked by the pad (square window edges); limit = the Sugru pad's bond, not modelled")

crit = {
    'pad engages even with the collar shoved sideways (min > 0.4 mm)': e_min.min() > 0.4,
    'strain < 1.5 % in every case (passing the pad, x1.4 root notch)': eps.max() < 1.5,
    'push on < 60 N in every case': F_ins.max() < 60,
    'tip chamfer deeper than the spring-out + 0.3 (no jam going on)': e_ins.max() + 0.3 < tip_ch,
    'release chamfer deeper than the pad reach + 0.3 (it can come off)': e_rest.max() + 0.3 < ch_x,
    'lift off 15-60 N in 90 % (firm, but by hand; Sugru friction 0.5-1.0)': pc(F_lift, 5) > 15 and pc(F_lift, 95) < 60,
    'tip by a push at the top >= 10 N in 95 % (with tabs)': pc(F_tip_tabs, 5) >= 10,
}
print()
for k_, ok in crit.items(): print('PASS' if ok else 'FAIL', k_)
sys.exit(0 if all(crit.values()) else 1)
