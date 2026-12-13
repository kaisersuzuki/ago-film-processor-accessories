# 3D-printable accessories for the AGO Film Processor

Two printable parts for the [AGO Film Processor](https://vintagevisual.eu/products/ago-film-processor) (used
with a Paterson tank):

1. **Quick pour collar.** A wide funnel collar that clips onto the top of the AGO, for pouring chemistry in
   and out quickly. It is an independent design in the spirit of the AGO Quick Pour Funnel accessory, not a
   copy of it.
2. **Bottle transfer funnel.** A vented funnel for pouring chemistry from the tank back into storage bottles,
   including the common 1 L collapsible (accordion) bottles.

Everything is parametric OpenSCAD. Ready-to-print QIDI Studio project files (`.3mf`) and plain STLs are
included.

> Not affiliated with or endorsed by AGO or Vintage Visual. "AGO" is their trademark and is used here only to
> say what these parts fit. Print and use at your own risk.

## 1. Quick pour collar

<p>
  <img src="images/collar.png" width="49%" alt="Collar, render">
  <img src="images/collar_on_ago.png" width="49%" alt="Collar on a simplified model of the AGO top">
</p>

The collar sits on the AGO's flat top plane, with a wide oval bowl that feeds the tank. It locates on the
body four ways:

- **Side walls** hug the body with 0.45 mm clearance a side, so it doesn't wobble.
- **Front wrap:** the front edge comes down 21 mm over the face (covering the label), so it can't tip back.
- **Front tabs** drop into the well in front of the tank opening, so it doesn't slide forward.
- **Two rear spring fingers**, one on each side. Each has a window that clips over a small PETG pad glued to
  the AGO's side face.

### Why glued pads

The AGO's sides are smooth, slick ABS with nothing to catch on. Spring fingers alone just flex out, and the
collar lifts straight off. A small square-edged pad on each side gives the finger window a positive catch.

- **Sliding:** the window's front and back edges block it completely.
- **Lifting:** a chamfer on the window's lower edge lets a firm straight pull spring the fingers out.
  Computed: about 1.5 kg to lift with 1.6 mm pads, about 2 kg with 2.0 mm pads.

A Sugru version was tried first; the Sugru never cured. Printed PETG pads replaced it.

### Pads and the glue jig

<p>
  <img src="images/pad_jig.png" width="49%" alt="Glue jigs, left and right, with the pad held by tabs">
  <img src="images/jig_on_ago.png" width="49%" alt="Jig seated on the AGO model">
</p>

Each jig hooks over the top plane and the front face, so the pad lands exactly where the finger window
expects it. The pad is held in the jig's cutout by four thin tabs on the outer face.

- **Pad:** 10 x 5 mm, standing 2.0 mm proud of the side face.
- **Position:** its centre is 33 mm back from the front face and 20 mm below the top plane.

To fit a pad (tested with a Loctite plastics kit: primer plus super glue):

1. Scuff the pad spot on the AGO and the back of the pad with fine sandpaper, then clean both with isopropyl.
2. Dry-fit the jig.
3. Prime both surfaces and wait as the kit says (60 s).
4. Put one small drop of glue on the pad's back, kept about 1 mm in from the edges.
5. Seat the jig, press it flat and hold for about a minute.
6. After a few hours, cut the four tabs with a razor in the gap. Don't pull the jig off.
7. Lift the jig away and shave the stubs flush.
8. Let the glue cure fully (24 h) before clipping the collar on.

The jig's AGO side is relieved around the cutout, so squeeze-out can't wick under the jig and glue it on.

**Pad height:** 2.0 mm is the most the printed collar takes, because the fingers' lead-in and release
chamfers are 2.3 mm deep. A 2.2 mm pad can jam going on and lock coming off. One pad in use is 1.6 mm (set
`jg_pad = 1.6`); it works but holds more lightly.

### Files

| File | What | Print |
|---|---|---|
| `ago_funnel/funnel_v6.3mf` / `.stl` | the collar, upside down for printing | PETG, 3 walls, Arachne, ironing on top; about 4 h 20 min, 86 g, no supports |
| `ago_funnel/pad_jig_2mm.3mf` / `.stl` | left and right glue jigs, each with its 2.0 mm pad | PETG, 3 walls, Arachne; about 20 min, 7 g |
| `ago_funnel/quick_pour_funnel_v6.scad` | parametric source for everything | |
| `ago_funnel/tools/catch_check.py` | Monte Carlo check of the clip (fit, push-on force, lift force, finger strain, chamfer margins) | |
| `ago_funnel/tools/build3mf.py` | builds a QIDI Studio project from an STL, using an existing `.3mf` as the settings template | |

The `.3mf` files were made for a QIDI Q2 (0.4 mm nozzle, textured PEI plate, PETG). On another printer, slice
the STLs with similar settings.

## 2. Bottle transfer funnel

<p>
  <img src="images/bottle_funnel.png" width="49%" alt="Bottle funnel, print orientation">
  <img src="images/bottle_funnel_section.png" width="45%" alt="Bottle funnel, cross-section">
</p>

- **Bowl:** 130 mm across with a straight splash rim. It holds about 670 ml, enough for a whole tank dump while
  the spout drains.
- **Spout:** a 30 mm straight stem (17 mm across), then a flare to the bowl. The stem is long enough for the
  funnel to stand in a narrow-neck bottle without being held.
- **Vent ribs** on the stem, flare and lower bowl stop the neck sealing, so air escapes and the funnel never
  backs up. Any neck opening from 19.4 mm to about 66 mm stays vented.
- **Tip:** bevelled to drip clean.
- **Inside:** smooth, with nothing to trap chemistry between baths.
- **Hang tab** on the rim for drying.

Files: `bottle_funnel/bottle_funnel.3mf` / `.stl` (prints mouth-down, no supports, about 4 h 10 min, 64 g) and
`bottle_funnel/bottle_funnel.scad`. Details and the fit table are in
[bottle_funnel/README.md](bottle_funnel/README.md).

## Rebuilding from source

You need [OpenSCAD](https://openscad.org) (a recent build with the Manifold backend is much faster).

```sh
cd ago_funnel
openscad --backend=manifold -D 'part="funnel_print"' -o funnel_v6.stl  quick_pour_funnel_v6.scad
openscad --backend=manifold -D 'part="jig_print"'    -o pad_jig_2mm.stl quick_pour_funnel_v6.scad

cd ../bottle_funnel
openscad --backend=manifold -o bottle_funnel.stl bottle_funnel.scad
```

Other useful `part` values in `quick_pour_funnel_v6.scad`:

| Part | What it gives you |
|---|---|
| `funnel` | the collar, upright |
| `assembly` | the collar on a simplified model of the AGO top |
| `mock` | that AGO model alone |
| `jig_check` | jig against the AGO model; should be empty |
| `check` | collar against the AGO model; should be empty |
| `catch_check` | the volume the finger windows overlap the pads |

Clip check, which reads its parameters from the `.scad`:

```sh
openscad --backend=manifold -D 'part="funnel"' -o /tmp/funnel.stl ago_funnel/quick_pour_funnel_v6.scad
python3 ago_funnel/tools/catch_check.py /tmp/funnel.stl      # needs numpy
```

Its friction range is set for Sugru pads (0.5-1.0). For PETG pads, edit `mu_s` to about 0.2-0.45: everything
passes except that the lift lands at 1-2 kg, a little under the 1.5-6 kg target.

## Design notes

- The AGO's top is a flat plane. The well in front of the tank opening is a concave ramp, not a pocket, so
  drop-in designs (v4, v5) failed. v6 sits on the plane and wraps the body instead.
- Coordinates in the source: Y = 0 is the body's front face, +Y runs toward the tank, Z = 0 is the top plane.
- Measured body figures (side rim, well wall 14-18 mm, well depth about 14 mm, trough 20 mm) live as
  parameters at the top of the `.scad` with comments. Check them against your own unit before printing.
