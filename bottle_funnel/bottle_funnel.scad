// Chemical transfer funnel: AGO / Paterson tank to plastic storage bottles.
//
// Design cues: AGO's own shop sells a 15 cm darkroom funnel for decanting
// into storage bottles; vented "anti-airlock" funnels keep air escaping from
// the bottle so the bowl does not back up.
//
// Features
//  - tapered spout that self-seats in narrow and wide bottle necks
//  - external vent ribs on the spout and lower cone, so the taper can never
//    seal the neck (air escapes up the channels between the ribs)
//  - bevelled tip to drip clean and avoid sealing on the liquid surface
//  - straight splash rim above the cone, buffering a full tank dump
//  - flat flange and hang tab at the mouth
// Prints mouth-down on the plate, no supports.
//
// Coordinates: Z=0 is the mouth (plate), +Z towards the spout tip.

part = "funnel";   // funnel | section

$fn = 128;

wall      = 1.6;    // wall thickness
mouth_id  = 130;    // inside diameter of the bowl
rim_h     = 20;     // straight splash rim height
cone_ang  = 35;     // cone wall angle from vertical (print overhang)
sp_top_od = 30;     // spout outside diameter where it meets the cone
stem_od   = 17;     // straight stem outside diameter (sets the smallest neck)
flare_len = 25;     // flare from the cone down to the stem
stem_len  = 30;     // straight stem length
bevel     = 30;     // tip bevel angle from horizontal

rib_n     = 4;      // vent ribs
rib_h     = 1.2;    // rib height off the spout
rib_w     = 2.0;    // rib width
rib_cone_d = 64;    // ribs continue up the cone to this outside diameter

fl_w      = 4;      // mouth flange width
fl_t      = 2.4;    // mouth flange thickness
tab_l     = 22;     // hang tab length beyond the flange
tab_w     = 20;
tab_hole  = 8;

// derived
mouth_od = mouth_id + 2*wall;
sp_top_id = sp_top_od - 2*wall;
cone_h = (mouth_id/2 - sp_top_id/2) / tan(cone_ang);
z_cone0 = rim_h;               // cone starts
z_cone1 = rim_h + cone_h;      // cone ends, spout starts
z_flare = z_cone1 + flare_len; // flare ends, straight stem starts
z_tip   = z_flare + stem_len;  // spout tip (before bevel)
stem_id = stem_od - 2*wall;

// the outer surface is the inner surface offset by wall, measured normal
// to the cone; along Z that is wall/sin(cone_ang) horizontally = wall/cos
cone_off = wall / cos(cone_ang);

module outer_solid() {
    rotate_extrude()
        polygon([
            [0, 0],
            [mouth_od/2, 0],
            [mouth_od/2, z_cone0],
            [sp_top_id/2 + cone_off, z_cone1],
            [sp_top_od/2, z_cone1],
            [stem_od/2, z_flare],
            [stem_od/2, z_tip],
            [0, z_tip]
        ]);
}

module inner_void() {
    rotate_extrude()
        polygon([
            [0, -1],
            [mouth_id/2, -1],
            [mouth_id/2, z_cone0],
            [sp_top_id/2, z_cone1],
            [stem_id/2, z_flare],
            [stem_id/2, z_tip + 1],
            [0, z_tip + 1]
        ]);
}

// one vent rib: a strip lying on the spout and lower cone outer surface
// radius of the outer surface at height z
function r_out(z) =
    z >= z_flare ? stem_od/2 :
    z >= z_cone1 ? sp_top_od/2 + (stem_od/2 - sp_top_od/2) * (z - z_cone1) / flare_len
                 : sp_top_id/2 + cone_off + (z_cone1 - z) * tan(cone_ang);

module rib() {
    z_rib0 = z_cone1 - (rib_cone_d/2 - sp_top_id/2 - cone_off) / tan(cone_ang);
    pts = [
        [r_out(z_rib0) - 1,      z_rib0],
        [r_out(z_rib0) + rib_h,  z_rib0],
        [r_out(z_cone1) + rib_h, z_cone1],
        [r_out(z_flare) + rib_h, z_flare],
        [r_out(z_tip) + rib_h,   z_tip],
        [r_out(z_tip) - 1,       z_tip],
        [r_out(z_flare) - 1,     z_flare],
        [r_out(z_cone1) - 1,     z_cone1]
    ];
    rotate([90, 0, 0])
        linear_extrude(height = rib_w, center = true)
            polygon(pts);
}

module flange() {
    difference() {
        union() {
            cylinder(d = mouth_od + 2*fl_w, h = fl_t);
            // hang tab
            hull() {
                translate([mouth_od/2, -tab_w/2, 0]) cube([1, tab_w, fl_t]);
                translate([mouth_od/2 + fl_w + tab_l - tab_w/2, 0, 0])
                    cylinder(d = tab_w, h = fl_t);
            }
        }
        translate([mouth_od/2 + fl_w + tab_l - tab_w/2, 0, -1])
            cylinder(d = tab_hole, h = fl_t + 2);
        translate([0, 0, -1]) cylinder(d = mouth_id, h = fl_t + 2);
    }
}

// bevel: cut the tip with a plane rising at `bevel` degrees
// (limited to the spout so the plane cannot reach the cone)
module bevel_cut() {
    intersection() {
        translate([0, 0, z_tip - (stem_od/2 + rib_h) * tan(bevel)])
            rotate([0, -bevel, 0])
                translate([-100, -100, 0]) cube([200, 200, 100]);
        translate([0, 0, z_cone1 + 10]) cylinder(r = sp_top_od/2 + rib_h + 2, h = 100);
    }
}

module funnel() {
    difference() {
        union() {
            outer_solid();
            for (i = [0 : rib_n - 1])
                rotate([0, 0, 45 + i * 360 / rib_n]) rib();
            flange();
        }
        inner_void();
        bevel_cut();
    }
}

if (part == "funnel") funnel();
if (part == "section") difference() { funnel(); translate([-200, 0, -1]) cube([400, 200, 400]); }

// report
// insertion depth for a neck of inside diameter d: how far below the tip the
// ribs first touch the neck (0 = does not fit)
function z_touch(d) =
    d < stem_od + 2*rib_h ? z_tip + 1 :
    d - 2*rib_h <= sp_top_od
        ? z_flare - (d - 2*rib_h - stem_od) / (sp_top_od - stem_od) * flare_len
        : z_cone1 - (d/2 - rib_h - sp_top_id/2 - cone_off) / tan(cone_ang);
function depth(d) = max(0, z_tip - z_touch(d));
cap_rim  = PI * pow(mouth_id/2, 2) * rim_h / 1000;
cap_cone = PI * cone_h / 3 * (pow(mouth_id/2, 2) + mouth_id/2 * sp_top_id/2 + pow(sp_top_id/2, 2)) / 1000;
echo(str("REPORT total_h=", z_tip, " capacity_mL=", cap_rim + cap_cone,
         " stem_od=", stem_od, " stem_od_ribs=", stem_od + 2*rib_h,
         " top_od_ribs=", sp_top_od + 2*rib_h, " bore=", stem_id,
         " max_vented_neck=", rib_cone_d + 2*rib_h));
echo(str("REPORT insertion_mm neck22=", depth(22), " neck25=", depth(25),
         " neck30=", depth(30), " neck38=", depth(38), " neck50=", depth(50)));
