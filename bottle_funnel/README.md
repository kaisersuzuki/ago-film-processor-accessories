# Chemical transfer funnel

Funnel for pouring chemistry from the AGO / Paterson tank into plastic storage bottles.
Source: `bottle_funnel.scad`. Print file: `bottle_funnel.3mf` (QIDI Q2, slot 3 PETG, Arachne, 3 walls),
sliced clean: about 249 min, 64 g. Prints mouth-down, no supports.

## Design cues (online, 2026-12-12)
- AGO's shop (Vintage Visual) sells a plain 15 cm darkroom funnel with a filter for decanting into
  storage bottles, and a wide-mouth 1000 ml brown storage bottle.
- Vented "anti-airlock" funnels (Printables/Cults) put channels on the spout so air leaves the bottle
  while liquid goes in, so the bowl never backs up.

## Features and numbers
- Bowl: 130 mm inside diameter, 20 mm straight splash rim, cone 35 deg from vertical. Capacity about 670 ml,
  enough to take a whole tank dump while the spout drains.
- Spout, in two stages: a 30 mm straight stem, 17 mm outside diameter (bore 13.8 mm), then a 25 mm flare
  up to 30 mm at the cone. The tip is bevelled 30 deg so it drips clean. The long stem lets the funnel
  stand in a narrow neck on its own.
- Vent ribs: 4 ribs, 1.2 mm proud, running along the stem, the flare and the lower cone (up to 64 mm
  diameter). Outside diameter over the ribs is 19.4 mm on the stem and 32.4 mm at the spout top.
- Fit: any neck with an inside diameter from 19.4 mm to about 66 mm stays vented. Insertion depth from
  the tip: 22 mm neck 35 mm, 25 mm neck 41, 30 mm neck 50, 38 mm neck 58, 50 mm neck 67 (printed by the
  `REPORT` echo).
- Interior is smooth with no ledges or mesh, so no chemistry is trapped between baths.
  The filter was left out on purpose.
- Flange and hang tab at the mouth (8 mm hole) for drying on a hook.
- Wall 1.6 mm.

## Changing the fit
- For a bottle with a smaller neck, lower `stem_od`, then re-render and rebuild:
  `openscad --backend=manifold -o bottle_funnel.stl bottle_funnel.scad`
  `python3 -I ../ago_funnel/tools/build3mf.py <template.3mf> bottle_funnel.stl bottle_funnel.3mf bottle_funnel 3 '{"wall_loops": "3", "wall_generator": "arachne"}'`
- Rinse it between chemicals, or keep one funnel per chemical.
