// Quick-pour funnel for AGO Film Processor (v6, sits on top)
//
// v4 and v5 tried to drop into the well and failed: the well is not a pocket.
// Its floor is a concave ramp that carries fluid into the tank, with two shoulders
// and the drive boss rising to the top plane. User, 2026-12-10: the whole top of
// the AGO (rim, shoulders, boss) is one flat plane; nothing rises above it.
//
// So v6 sits ON that plane: a collar whose outline is the body's top outline,
// open at the bottom, so whatever is poured lands in the AGO's own well and runs
// down its ramp into the tank. A skirt hangs a few mm down the outside of the
// front and side faces to locate it. The back is left without a skirt (seal and
// red ring behind it).
//
// The front wall leans well forward so the pouring lip reaches out over the control panel
// (as the retail funnel does); liquid hitting it runs back down into the well.
//
// Units mm. Axes: X left-right, Y front-to-back, Z up.
// Origin: the top plane (Z=0), the front outer face (Y=0), centre (X=0).

/* [Measured by user, 2026-12-10] */
body_w     = 139.42;  // outside width at the top, near the front (calipers)
body_w_b   = 137.70;  // outside width at the top, near the back (calipers): the body tapers
body_l     = 57.82;   // outside length, front face to the back face of the side wall (calipers)
flat_run   = 47.6;    // side-wall top is flat this far from the front, then steps down 3 mm to the seal
teeth_y    = 50;      // tank mounted: tips of the gear teeth start this far from the front face, along the top
well_w     = 117;     // mouth width (inside width 117-118 by calipers at the front; 120.65 by ruler at the back)
rim_front  = 14;      // mouth starts here. Ruler said 1/4 in; photos say 10-15. 14 is the safe side: if the
                      // rim is narrower the band just overhangs the well, and the panel seam stays dry

/* [Assumed] */
body_r     = 0.5;   // plan radius of the body corner edges (not measured): skirt inner corner r 0.8 clears even a sharp corner

/* [Collar] */
clr        = 0.5;   // gap between skirt and body faces, each side (review: shrinkage, lean, "near" widths)
skirt_t    = 2.19;   // skirt thickness (5 extrusion lines, same as the fingers)
skirt_d    = 6;     // how far the skirt hangs down the front and side faces
wall       = 3.2;   // wall thickness above the top
H          = 55;    // wall height above the top plane
flare      = 15;    // outward lean of the side walls, degrees
front_lean = 40;    // forward lean of the front wall, degrees from vertical (<= 45: prints without support)
back_end   = 47;    // the collar ends here: on the flat run (47.6), 3 mm in front of the teeth (50)

/* [Retention: sprung fingers in a deep side skirt] */
// v6 print (2026-12-11): skirt inside measured 140 at the front (designed 140.42), so ~0.3 play per side and
// no grip. Fix: the side skirts hang deeper and carry vertical spring fingers with an inward bump that
// presses on the body's side faces. A finger bends across the print layers (vertical cantilever).
side_d     = 30;    // side skirt depth below the top plane (front skirt stays skirt_d: the front face rakes)
side_clr   = 0.45;  // finger and band clearance to the side faces (was 1.2 for the bump fingers): kept small so
                    // the Sugru catch engages more than the collar's sideways play (about 0.24 actual)
finger_y   = [33];  // finger centres along each side (the front pair became the corner wrap, 2026-12-11)
finger_w   = 19.5;    // finger width (along Y)
finger_t   = 2.19;   // finger thickness: exactly 5 extrusion lines (0.42 + 3 x 0.45 + 0.42), no gap fill
slit       = 1.2;   // gap between a finger and the 6 mm skirt
root_c     = 0.3;   // chamfer at the inside root of a finger (less than side_clr, or it touches the body)

/* [Front tabs: stop a push from the tank side sliding it up the raked front face] */
// User, 2026-12-11 (calipers, tight, so the tabs get room): beside the barrel the well's front edge is 14
// behind the front face; the front wall slopes back to 18 at the bottom, 14 deep; the low area there is 20
// wide, centred about 33 either side of the barrel (user's marks).
well_edge  = 14;    // front face to the well's front edge at the top
well_wall_b = 18;   // ... at the well bottom
well_dep   = 14;    // well depth there
trough_w   = 20;    // width of the low area the tab drops into
tab_x      = 33;    // tab centres, either side of the barrel
tab_w      = 8;     // tab width (6 mm room each side: x 33 is read off a photo)
tab_d      = 8;     // how far a tab reaches below the top plane (6 mm above the floor)
tab_t      = 2.4;   // tab thickness, front to back
tab_gap    = 1.0;   // gap between a tab and the well's front wall (16 deg wall: a tab 1 mm too far forward
                    // would lift the band about 3.5 mm, and the 14 is a tight reading on a rounded edge)
tab_ch     = 2;     // chamfer on the tab's lower side corners (the barrel flares at depth)
tab_lead   = 1.0;   // chamfer on the tab's lower front edge
proud      = 0.7;   // bump crest stands this far inside the nominal body face (interference)
bump_lead  = 22;    // lead-in ramp, degrees from vertical (low side, meets the body first)
bump_back  = 45;    // return ramp, degrees from vertical (prints as a 45 deg overhang when flipped)
bump_crest = 1.0;   // flat crest height

/* [Output] */
part = "funnel";    // funnel | gauge | gauge_print | funnel_print | mock | assembly
gauge_h = 3;
coupon_h = 13;      // clip coupon: band + gusset + wall stub (a flat band twists and under-reads the grip)        // gauge: only the base band on the rim and the skirt (fit of outline and skirt)
$fn = 64;
sx = 0; sy = 0; sz = 0;   // shift_check offsets

// body top outline (tapers toward the back), front at Y=0
module body_plan() offset(body_r) offset(-body_r)
  polygon([[-body_w / 2, 0], [body_w / 2, 0], [body_w_b / 2, body_l], [-body_w_b / 2, body_l]]);

y_back = back_end;
module clip_back(yb) intersection() { children(); translate([-500, -500]) square([1000, 500 + yb]); }

lead = 0.8;   // chamfer on the skirt's lower edges: lead-in inside, softened edge outside
module skirt() union() {
  difference() { skirt6(); for (sg = [-1, 1], fy = finger_y) finger_window(sg, fy); }
  front_wrap();
}

// Front wrap (user, 2026-12-11, after the tab strip): the front skirt goes 15 mm deeper, over the AGO label, and
// turns both front corners as one piece with no slot, back to the rear fingers' windows. Rigid, so a small
// clearance; it stops a push from the tank side tipping the collar forward over the front edge.
front_d  = 21;      // depth below the top plane (6 + 15 to cover the label)
wrap_clr = 0.45;    // side clearance (the v6 skirt at 0.5 measured 0.29 per side, so about 0.24 here; the
                    // unknown draft over 21 mm is up to ±0.18, so no case interferes; the rear fingers centre it)
front_clr = 0.5;    // front face clearance: the label plate and two screw heads are under the wrap
wrap_y   = finger_y[0] - finger_w / 2 - slit;   // runs back to the rear finger window
module front_wrap() intersection() {
  difference() {
    hull() {
      translate([0, 0, -front_d]) linear_extrude(0.01) offset(-lead) outer_plan();
      translate([0, 0, -front_d + lead]) linear_extrude(front_d - lead + 0.01) outer_plan();
    }
    translate([0, -(front_clr - wrap_clr), 0]) hull() {
      translate([0, 0, -front_d - 0.01]) linear_extrude(0.01) offset(wrap_clr + lead) body_plan();
      translate([0, 0, -front_d + lead]) linear_extrude(front_d - lead + 0.02) offset(wrap_clr) body_plan();
    }
  }
  translate([-200, -50, -50]) cube([400, 50 + wrap_y, 51]);
}
module skirt6() difference() {
  hull() {
    translate([0, 0, -skirt_d]) linear_extrude(0.01) offset(-lead) outer_plan();
    translate([0, 0, -skirt_d + lead]) linear_extrude(skirt_d - lead + 0.01) outer_plan();
  }
  hull() {
    translate([0, 0, -skirt_d - 0.01]) linear_extrude(0.01) offset(clr + lead) body_plan();
    translate([0, 0, -skirt_d + lead]) linear_extrude(skirt_d - lead + 0.02) offset(clr) body_plan();
  }
}

// body half-width at y (linear taper between the two caliper widths)
function half_w(y) = (body_w + (body_w_b - body_w) * y / body_l) / 2;
taper_a = atan((body_w - body_w_b) / 2 / body_l);   // inward lean of each side face in plan, degrees


// one finger (sgn = 1 right, -1 left): a free tab hanging from the band, its outer face flush with the
// band edge (fully rooted), a 1 mm chamfer at the inside root, and the bump at its tip
/* [Sugru catch (2026-12-11): the AGO's sides are too slick for friction fingers] */
// (Superseded by the glue jig below.) One flat Sugru pad is moulded on each side face with the printed stencil (part "stencil_print"): a
// rectangle nub_w x nub_hz, exactly nub_h thick (the stencil's thickness, scraped flush). The finger has a
// window the pad sits in. Its front and back edges are square, so a push along the AGO is caught by the pad.
// Its lower edge is chamfered inside at win_rel from vertical, so a firm straight lift springs the finger out
// over the pad (the release). The tip has a lead chamfer that rides over the pad going on.
nub_h      = 1.6;   // pad thickness = stencil thickness (8 layers of 0.2)
nub_w      = 10;    // pad length along the side
nub_hz     = 5;     // pad height
nub_zc     = -20;   // pad centre below the top plane
win_sy     = 0.6;   // window slack each side along y (stencil placement error, and Sugru swell)
win_sz     = 0.5;   // window slack above and below (the stencil registers on the top plane)
win_rel    = 33;    // release chamfer on the window's lower edge, degrees from vertical
tip_lead   = 25;    // lead chamfer at the finger tip, degrees from vertical
ch_x       = 2.3;   // release chamfer depth into the finger (more than the pad's reach into the window)
tip_ch     = 2.3;   // tip lead chamfer depth (more than the spring-out needed to pass the pad)
bar_t      = 3.6;   // the finger thickens outward to this below thick_z: a 2.19 finger chamfered 1.9 left a
thick_z    = 15;    // 0.3 mm bridge over the window when printed upside down ("floating cantilever")
win_w = nub_w + 2 * win_sy; win_top = nub_zc + nub_hz / 2 + win_sz; win_bot = nub_zc - nub_hz / 2 - win_sz;
gp_clr = 0.15; gp_t = nub_h - 0.2;   // glue-on pads, see part "glue_pads_print"

module finger(sgn, fy) {
  x0 = half_w(fy) + side_clr;
  translate([sgn * x0, fy, 0]) rotate([0, 0, sgn * taper_a]) mirror([sgn > 0 ? 0 : 1, 0, 0]) {
    difference() {
      rotate([90, 0, 0]) linear_extrude(finger_w, center = true)   // thickens outward at 45 deg
        polygon([[0, 0.01], [finger_t, 0.01], [finger_t, -thick_z], [bar_t, -thick_z - (bar_t - finger_t)],
                 [bar_t, -side_d], [0, -side_d]]);
      // window through the finger
      translate([-1, -win_w / 2, win_bot]) cube([bar_t + 2, win_w, win_top - win_bot]);
      rotate([90, 0, 0]) linear_extrude(finger_w + 2, center = true) {
        // release chamfer: inner face, lower edge of the window
        polygon([[-0.01, win_bot + 0.01], [ch_x, win_bot + 0.01], [-0.01, win_bot - ch_x / tan(win_rel)]]);
        // lead chamfer at the tip, inner face
        polygon([[-0.01, -side_d - 0.01], [tip_ch, -side_d - 0.01], [-0.01, -side_d + tip_ch / tan(tip_lead)]]);
      }
    }
    rotate([90, 0, 0]) linear_extrude(finger_w, center = true)
      polygon([[0.01, 0.01], [-root_c, 0.01], [0.01, -root_c]]);   // root chamfer, inside
  }
}

// the Sugru pad on the body, for checks (part "pads")
module pad(sgn) translate([sgn * half_w(finger_y[0]), finger_y[0], 0]) rotate([0, 0, sgn * taper_a])
  mirror([sgn > 0 ? 0 : 1, 0, 0]) translate([-0.01, -nub_w / 2, nub_zc - nub_hz / 2]) cube([nub_h + 0.01, nub_w, nub_hz]);

// stencil for the right side (mirror for the left): a nub_h plate on the side face with the pad's cutout,
// registered by a lip over the top edge (on the top plane) and a lip round the front corner (on the front
// face). Coat it with dish soap so the Sugru lets go.
st_len = 44; st_dep = 26; st_lip = 1.6; st_reach = 6;   // 26 deep: clear of where the front face may start to rake
module stencil() translate([half_w(0), 0, 0]) rotate([0, 0, taper_a]) stencil_local();
module stencil_local() difference() {
  union() {
    translate([0, -0.1, -st_dep]) cube([nub_h, st_len + 0.1, st_dep + 0.1]);                   // plate
    translate([-st_reach, -0.1, 0]) cube([st_reach + nub_h, st_len + 0.1, st_lip]);             // top lip
    translate([-st_reach, -st_lip, -st_dep]) cube([st_reach + nub_h, st_lip, st_dep + st_lip]);  // front lip
  }
  translate([-1, finger_y[0] - nub_w / 2, nub_zc - nub_hz / 2]) cube([nub_h + 2, nub_w, nub_hz]);
}
// gap in the 6 mm skirt around each finger
module finger_window(sgn, fy) {
  translate([sgn * half_w(fy), fy, 0]) rotate([0, 0, sgn * taper_a])
    translate([sgn > 0 ? -1 : -20, -finger_w / 2 - slit, -50]) cube([21, finger_w + 2 * slit, 50]);
}
module retention() for (sg = [-1, 1], fy = finger_y) finger(sg, fy);

// outer footprint of the walls at the top plane, and the open mouth inside
band_r = 4;   // plan radius of the band and skirt corners at the back end
module outer_plan() offset(band_r) offset(-band_r) clip_back(y_back) offset(side_clr + skirt_t) body_plan();   // band reaches the fingers' outer face
module inner_plan() translate([-well_w / 2, rim_front]) offset(3) offset(-3) square([well_w, y_back - wall - rim_front]);

// walls: a shell whose inside face starts at the mouth edge (the rim's inner edge) and leans
// outward by `flare` toward the front and sides. The back wall stays vertical: the gear teeth and the
// red ring are right behind it.
// offset d, cut flat at yb, and the cut corners rounded to the same radius as the front corners
// (3 + d); for the outer and inner faces of a wall the back corners come out concentric
// z: height of the slice. The sides move out z*tan(flare), the front moves forward z*tan(front_lean).
module flared(z, d, yb) let(ds = z * tan(flare), df = z * tan(front_lean) - ds, r = 3 + d + ds)
  offset(r) offset(-r) intersection() {
    hull() { offset(d + ds) children(); translate([0, -df]) offset(d + ds) children(); }
    translate([-500, -500]) square([1000, 500 + yb]);
  }
lip_c = 0.6;   // chamfer on both edges of the wall top (the bed face when printed: no elephant foot)
module walls(h) {
  difference() {
    hull() {
      linear_extrude(0.01) flared(0, wall, y_back) inner_plan();
      translate([0, 0, h - lip_c]) linear_extrude(0.01) flared(h - lip_c, wall, y_back) inner_plan();
      translate([0, 0, h - 0.01]) linear_extrude(0.01) flared(h, wall - lip_c, y_back - lip_c) inner_plan();
    }
    hull() {
      translate([0, 0, -0.01]) linear_extrude(0.01) flared(0, 0, y_back - wall) inner_plan();
      translate([0, 0, h - lip_c]) linear_extrude(0.01) flared(h - lip_c, 0, y_back - wall) inner_plan();
      translate([0, 0, h + 0.01]) linear_extrude(0.01) flared(h, lip_c, y_back - wall + lip_c) inner_plan();
    }
  }
}

// base band: covers the rim so the joint is wide, from the outer footprint in to the mouth
module base(t) linear_extrude(t) difference() { outer_plan(); inner_plan(); }

// interior of the flared shell (used to keep the gusset out of the funnel)
module interior(h) hull() {
  translate([0, 0, -0.01]) linear_extrude(0.01) flared(0, 0, y_back - wall) inner_plan();
  translate([0, 0, h + 0.01]) linear_extrude(0.01) flared(h, 0, y_back - wall) inner_plan();
}
// 45-deg-or-steeper fill between the base band's outer edge and the wall's outer face, so the
// part prints upside down (wall rim on the bed) without supports under the band
gusset_h = 10;
module gusset() difference() {
  hull() {
    linear_extrude(base_t) outer_plan();
    translate([0, 0, base_t + gusset_h]) linear_extrude(0.01) flared(base_t + gusset_h, wall, y_back) inner_plan();
  }
  translate([0, 0, -1]) interior(base_t + gusset_h + 2);
  translate([0, 0, -1]) linear_extrude(base_t + gusset_h + 3) inner_plan();
}
base_t = 3;
module funnel(h = H) intersection() {
  union() { skirt(); base(base_t); retention(); front_tabs(); walls(h); gusset(); }
  translate([-200, -200, -50]) cube([400, 400, 50 + h]);
}

// one front tab in the Y-Z plane: its front face runs parallel to the sloped well wall, tab_gap behind it;
// it hangs from a 45 deg rib on the front wall's inner face (printed upside down, no layer reaches past the
// one before by more than its height; the band's mouth edge is itself a ledge under the 40 deg wall)
function wall_y(z) = well_edge + (well_wall_b - well_edge) * (-z) / well_dep;
module front_tab(sg) {
  y0 = well_edge + tab_gap; y1 = wall_y(-tab_d) + tab_gap; t = tab_t;
  zr = (y0 + t - rim_front) / (1 - tan(front_lean)) + 1;   // where the rib meets the wall, + 1 overlap
  translate([sg * tab_x, 0, 0]) intersection() {
   rotate([90, 0, 90]) linear_extrude(tab_w, center = true)
    polygon([[y0, 0], [y1 - tab_lead * 0.3, -tab_d + tab_lead], [y1 + tab_lead, -tab_d], [y1 + t, -tab_d],
             [y0 + t, 0], [y0 + t - zr, zr], [y0 + t - zr - 2.5, zr], [rim_front - 2.5, 0]]);
   // lower side corners chamfered (seen from the front)
   rotate([90, 0, 0]) linear_extrude(200, center = true)
     polygon([[-tab_w / 2, zr + 1], [-tab_w / 2, -tab_d + tab_ch], [-tab_w / 2 + tab_ch, -tab_d],
              [tab_w / 2 - tab_ch, -tab_d], [tab_w / 2, -tab_d + tab_ch], [tab_w / 2, zr + 1]]);
  }
}
module front_tabs() for (sg = [-1, 1]) front_tab(sg);

module mock() color("red", 0.35) {
  difference() {
    translate([0, 0, -60]) linear_extrude(60) body_plan();
    // the two low areas of the well where the tabs go: sloped front wall, open to the back
    for (sg = [-1, 1]) translate([sg * tab_x, 0, 0]) rotate([90, 0, 90]) linear_extrude(trough_w, center = true)
      polygon([[well_edge, 0.01], [well_wall_b, -well_dep], [70, -well_dep], [70, 0.01]]);
  }
  // gear-teeth zone, tank mounted: everything from teeth_y back, up to the teeth top (45)
  translate([-80, teeth_y, 0]) cube([160, 30, 45]);
}

// glue jig (2026-12-12): the stencil with the PETG pad held in its cutout by four thin
// tabs on the outer face. Glue the pad's inner face, press the jig flat in place (it registers like the
// stencil), let the glue set, cut the tabs with a razor in the gap, lift the jig off and trim the stubs.
// The pad is nub_h - jg_glue thick, held jg_glue off the AGO face, so its outer face stands nub_h proud.
jg_gap = 0.6;    // pad-to-cutout gap (room for a razor; survives first-layer squish)
jg_glue = 0;     // glue gap under the pad: 0 for a Loctite plastics kit (primer + super glue), which
                 // wants a tight joint; the film is a few hundredths, inside the pad's +-0.08 tolerance
jg_relief = 0.4; jg_rmar = 3;   // relief on the jig's AGO-side face around the cutout, so squeeze-out
                                 // cannot wick under the jig and glue it to the AGO
jg_tab_w = 0.6; jg_tab_t = 0.4;   // tab width along the edge, and thickness (2 layers on the outer face)
// jg_pad: the pad's height off the AGO face. The left pad was reprinted at 2.0 (2026-12-13: the glued 1.6 pad
// felt too thin). catch_check at 2.0, PETG friction: lift 2.0 kg median (1.6: 1.5 kg), push on 1.6 kg, strain
// max 1.33 %, spring-out max 2.28 against the 2.3 tip and release chamfers (tight but clear; 2.2 would jam).
// The jig plate is as thick as the pad so it prints flat; it grows outward only, so fit and removal are unchanged.
jg_pad = 2.0;
jg_t = jg_pad;
module jig_pad_local() translate([jg_glue, finger_y[0] - nub_w / 2, nub_zc - nub_hz / 2]) cube([jg_pad - jg_glue, nub_w, nub_hz]);
module jig_local() {
  difference() {
    union() {
      translate([0, -0.1, -st_dep]) cube([jg_t, st_len + 0.1, st_dep + 0.1]);
      translate([-st_reach, -0.1, 0]) cube([st_reach + jg_t, st_len + 0.1, st_lip]);
      translate([-st_reach, -st_lip, -st_dep]) cube([st_reach + jg_t, st_lip, st_dep + st_lip]);
    }
    translate([-1, finger_y[0] - nub_w / 2 - jg_gap, nub_zc - nub_hz / 2 - jg_gap])
      cube([jg_t + 2, nub_w + 2 * jg_gap, nub_hz + 2 * jg_gap]);
    translate([-1, finger_y[0] - nub_w / 2 - jg_gap - jg_rmar, nub_zc - nub_hz / 2 - jg_gap - jg_rmar])
      cube([1 + jg_relief, nub_w + 2 * (jg_gap + jg_rmar), nub_hz + 2 * (jg_gap + jg_rmar)]);
  }
  jig_pad_local();
  // tabs across the gap on the long (top and bottom) edges, flush with the outer face
  for (dy = [-3, 3], zs = [-1, 1])
    translate([jg_t - jg_tab_t, finger_y[0] + dy - jg_tab_w / 2,
               zs > 0 ? nub_zc + nub_hz / 2 - 0.1 : nub_zc - nub_hz / 2 - jg_gap - 0.1])
      cube([jg_tab_t, jg_tab_w, jg_gap + 0.2]);
}
module jig() translate([half_w(0), 0, 0]) rotate([0, 0, taper_a]) jig_local();
module jig_pad() translate([half_w(0), 0, 0]) rotate([0, 0, taper_a]) jig_pad_local();
if (part == "funnel") funnel();
else if (part == "gauge") funnel(gauge_h);
else if (part == "gauge_print") rotate([180, 0, 0]) funnel(gauge_h);   // wall rim on the bed
else if (part == "funnel_print") rotate([180, 0, 0]) funnel();
else if (part == "coupon" || part == "coupon_print")   // clip test: band, gusset and a wall stub keep the
  rotate([part == "coupon_print" ? 180 : 0, 0, 0]) funnel(coupon_h);   // fingers' support as stiff as the funnel's
else if (part == "tab_coupon" || part == "tab_coupon_print")   // front strip: front skirt, front fingers, tabs
  rotate([part == "tab_coupon_print" ? 180 : 0, 0, 0]) intersection() {
    funnel(coupon_h);
    translate([-200, -50, -50]) cube([400, 50 + wrap_y + 0.4, 100]);
  }
else if (part == "shift_check")   // funnel moved by (sx, sy): measures the play the tabs and skirts allow
  intersection() { translate([sx, sy, sz]) funnel(); union() { mock(); for (sg = [-1, 1]) pad(sg); } }
else if (part == "pads") for (sg = [-1, 1]) pad(sg);
else if (part == "jig") jig();
else if (part == "jig_print")   // right and mirrored left, outer face down (tabs in the first two layers)
  for (i = [0, 1]) translate([i * 45, 0, 0]) mirror([i, 0, 0]) translate([0, 0, jg_t]) rotate([0, 90, 0]) jig_local();
else if (part == "jig_check") intersection() { jig(); mock(); }           // should be ~0
else if (part == "jig_pad_err") difference() { jig_pad(); pad(1); }         // pad outside the analysed pad: ~0
else if (part == "stencil") stencil();
// printed PETG pads to glue on in place of Sugru (2026-12-12: the Sugru did not cure). Each pad drops into
// the stencil cutout with 0.15 clearance a side and is 0.2 thinner than the stencil: press it flush with the
// stencil face and the glue fills the 0.2 gap, so the pad stands nub_h proud. Glue face down on the textured
// plate; the square outer edges are what the window catches on. Six, so there are spares.
else if (part == "glue_pads_print")
  for (i = [0 : 5]) translate([(i % 3) * (nub_w + 4), floor(i / 3) * (nub_hz + 4), 0])
    cube([nub_w - 2 * gp_clr, nub_hz - 2 * gp_clr, gp_t]);
else if (part == "stencil_print")   // a right and a mirrored left, plate face down
  for (i = [0, 1]) translate([i * 45, 0, 0]) mirror([i, 0, 0]) translate([0, 0, nub_h]) rotate([0, 90, 0]) stencil_local();
else if (part == "stencil_check") intersection() { stencil(); mock(); }   // contact only: should be ~0
else if (part == "catch_check") intersection() { funnel(); union() { mock(); for (sg = [-1, 1]) pad(sg); } }
else if (part == "interior") interior(H);   // pour volume above the top plane
else if (part == "mock") mock();
else if (part == "assembly") { mock(); funnel(); }
else if (part == "check") intersection() { funnel(); mock(); }   // should be empty (band rests on the top: contact only)
