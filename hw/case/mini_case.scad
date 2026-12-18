// Mini case: the slide-in case cut down to hold only a bare ESP32-C3 or ESP32-C6
// SuperMini, for small projects with no other modules. One print fits both boards
// (two lids: the C3's has a block that fills the gap behind it, see board below). Same parts as slide_in_case.scad, just closer together:
//   - The board tilts in USB-C first and snaps down past bumps on flexing side
//     ribs (the rib design from PR #23), on two floor rails inboard of its pin
//     rows, with gutters under the pins so solder tails touch nothing.
//   - RESET is pressed through a flex tab in the lid, with a plunger under its
//     round end. With no antenna strip to dodge, the tab sits right over the button.
//   - LED window: the lid thinned from inside over the RGB LED (translucent lid).
//   - Optional magnet mount: two 10 x 3 mm discs in the floor under the board.
//   - Lid: skirts inside the long walls, a wedge on each skirt clicks into a divot.
//
// Taking the board out: the tray's rear end wall stops the board 0.3 mm behind it,
// but the middle of that wall is a notch down to the floor, and the lid has a plug
// that fills it. With the lid off, put a fingernail or a small flat screwdriver into
// the notch, under the board's rear edge (it sits 3.2 mm above the floor), and lift:
// the board pops up past the bumps and pivots out of the USB hole. The wall either
// side of the notch still stops the board when a cable is pushed in. So getting the
// board out costs no extra length.
//
// Render (from this folder):
//   openscad -o mini_tray.stl -D 'part="tray"' mini_case.scad
//   openscad -o mini_lid.stl  -D 'part="lid"'  mini_case.scad    (flipped, top on the bed)
//   openscad -o mini_tray_magnets.stl -D 'part="tray"' -D magnets=true mini_case.scad
//   openscad -o mini_lid_for_c3.stl -D 'part="lid"' mini_case.scad
//   openscad -o mini_lid_for_c6.stl -D 'part="lid"' -D 'fit_board="c6"' mini_case.scad
//   add -D 'board="c3"' for the short C3-only tray and lid.
//   part="both" (default) is a preview with a stand-in board, "fit" the tray with
//   the board, "tilt" the board half way in, "closed", "section" a cut along the
//   centre line, "tilt_section" the tilt cut the same way, "snap_section" a cut across the ribs. The "clash_*" parts must
//   have zero volume: run ./check_case.sh mini_case.scad after any change.
//
// Coordinates: x along the case from the USB end, y across, z up from the tray
// floor's top surface, all in the cavity ("inner") unless at_inner() is left off.

part = "both";
// "both" (default): one tray and lid for either board. It is the C6's length; a C3
// sits at the USB end as usual, and its lid (fit_board = "c3") has a block that
// comes down behind it to fill the 2.8 mm the C6 needs. The C6 lid has none.
// "c3": the short case for the C3 alone. "c6": the C6 alone.
board = "both";
fit_board = "c3";            // "both": which board the lid is for (and the previews and clash checks show)
tilt_deg = 12;               // for part="tilt"
$fn = 40;

// ======================= BOARD (measure yours) =======================
// ESP32-C3 SuperMini, Brad's micrometer 2026-11-22: 22.7 x 17.7.
// ESP32-C6 SuperMini: 25.5 x 18 nominal (10 pins a side instead of 8, so ~2.8 mm
// longer); the C3 measured 0.3 under its nominal 18, so the width is set between.
// NOT MEASURED YET: check the C6's length, width, RESET and LED before printing.
c3_l = 22.7; c3_w = 17.7;
c6_l = 25.5; c6_w = 17.9;
case_l = board == "c3" ? c3_l : c6_l;                 // board length the cavity is sized for
case_w = board == "c3" ? c3_w : board == "c6" ? c6_w : 17.8;   // "both": between the two
sup_l = board == "c6" ? c6_l : c3_l;                  // floor rails and magnets: under the shorter board
shown = board == "both" ? fit_board : board;          // the stand-in board
esp_l = shown == "c6" ? c6_l : c3_l;
esp_w = shown == "c6" ? c6_w : c3_w;
filler = board == "both" && shown == "c3";   // the lid for a C3 in the one-print tray
esp_t = 1.0;
esp_tails = 1.0;             // solder under the board
usb_w = 9; usb_h = 3.2;      // USB-C receptacle on top, at the front edge
usb_overhang = 0.8;
usb_len = 7.5;
usb_margin = 0.4;
usb_port_w = usb_w + 1;
// RESET centre (not BOOT: the firmware's double-press reopens the Wi-Fi portal),
// from the USB end and from one long edge. C6 values are the C3's until measured.
btn_from_front = 8.8; btn_from_edge = 5.9;
// RGB LED centre, same edge as RESET
led_from_front = 13.9; led_from_edge = 3.7;
btn_top = 2;
esp_parts_h = 1.6;
pad_d = 1.6;                 // pin pad across

// Magnet mount (optional), as slide_in_case.scad
magnets = false;
mag_d = 10; mag_t = 3;
mag_hole_d = mag_d + 0.15;   // press fit; mag_d + 0.3 to glue loose
mag_depth = mag_t + 0.2;
mag_skin = 0.6;
mag_chamfer = 0.4;

// ======================= SHELL =======================
wall = 2; floor_t = !magnets ? 2 : mag_skin + mag_depth; lid_t = 2; corner_r = 2;
in_h = 10;                   // cavity height: USB-C top is 7.4, and the lid's wedges need the rest

// Board support (as slide_in_case.scad, unchanged so the ribs flex the same)
esp_z = 3.2;
esp_rail_off = 5.6; esp_rail_w = 0.8;
guide_gap = 0.3; guide_h = 1.3;
front_gap = 0.2;
rear_gap = 0.3;              // board's rear edge to the rear wall
rib_x = [10, 19];
snap_t = 1.2; snap_slot = 0.5; snap_over = 0.35; snap_lift = 0.05; snap_skin = 0.4;

// Rear notch (the way in for a fingernail) and the lid's plug that fills it
notch_w = 8;
plug_clr = 0.2;              // round the plug, sides and bottom

// Reset tab (as slide_in_case.scad)
tab_pad_d = 3.6; tab_w = 3; tab_len = 12; tab_t = 1.2; tab_ramp = 2.5;
tab_slot = 0.6; tab_chamfer = 0.5;
plunger_d = 2.4; btn_gap = 0.5;

// Skirts and wedges (as slide_in_case.scad; set 0.3 lower so the case is 1 mm lower)
skirt_t = 1.6; skirt_gap = 0.2;
skirt_end_gap = 0.05;        // skirt ends to the end walls (0.2 let the lid slide ~0.4 mm)
skirt_z0 = 6.2;
pad_w = 8; pad_t = 1;
detent = 0.4; detent_clr = 0.1;
bump_p = skirt_gap + detent;
bump_ang = 35; bump_flat = 0.4; bump_round = 0.2;
bump_w = pad_w - 2; seat_w = bump_w + 1;
bump_zc = skirt_z0 + 1.6;

// Pry slot for the lid: notch in the top of the USB end wall, above the port
pry_w = 8; pry_d = 1.0;

vent_hole_d = 2.6; vent_pitch = 4.2; vent_row = 3.6; vent_chamfer = 0.4; vent_margin = 0.8;
led_window = true; led_win_d = 4; led_win_skin = 0.6;

// ======================= DERIVED =======================
guide_w = guide_gap + snap_t + snap_slot;   // board edge to the wall: the rib's slot is the wall face
in_w = case_w + 2 * guide_w;
in_l = front_gap + case_l + rear_gap;
esp_x0 = front_gap; esp_x1 = esp_x0 + esp_l; sup_x1 = esp_x0 + sup_l;
cy0 = guide_w; cy1 = cy0 + case_w;                    // the guides' board edges
esp_y0 = (in_w - esp_w) / 2; esp_y1 = esp_y0 + esp_w; // the stand-in board
esp_top = esp_z + esp_t;
guide_top = esp_top + guide_h;
snap_sink = floor_t - snap_skin;
usb_y = in_w / 2;
usb_z0 = esp_top - usb_margin; usb_z1 = esp_top + usb_h + usb_margin;
btn_xy = [esp_x0 + btn_from_front, cy0 + btn_from_edge];
led_xy = [esp_x0 + led_from_front, cy0 + led_from_edge];
tab_xy = btn_xy;
tabs = [tab_xy];
plunger_z0 = esp_top + btn_top + btn_gap;
sk_in0 = skirt_gap + skirt_t; sk_in1 = in_w - skirt_gap - skirt_t;
led_win_y1 = tab_xy[1] - tab_w / 2 - tab_slot - 0.4;
snap_x = [pad_w / 2 + 1.5, in_l - pad_w / 2 - 1.5];
notch_y0 = (in_w - notch_w) / 2;
out_l = in_l + 2 * wall; out_w = in_w + 2 * wall; out_h = floor_t + in_h + lid_t;
mag_xy = magnets ? [for (x = [mag_hole_d / 2 + mag_chamfer, sup_x1 - mag_hole_d / 2 - mag_chamfer - 0.3]) [x, in_w / 2]] : [];

echo(str("mini case (", board, ") outside ", out_l, " x ", out_w, " x ", out_h,
         " mm; cavity ", in_l, " x ", in_w, " x ", in_h));
echo(str("removal: notch ", notch_w, " mm wide, board edge ", rear_gap, " mm in from the wall, ", esp_z, " mm above the floor; wall stops ",
         notch_y0 - cy0, " mm of each rear corner"));
assert(esp_rail_off + esp_rail_w <= min(c3_w, case_w) / 2 - 1.38 - pad_d / 2 - 0.2, "rails run under the pin pads");
assert(esp_x0 + rib_x[1] + snap_slot <= sup_x1, "snap ribs run off the board");
assert(guide_top + 0.5 <= skirt_z0, "skirts reach down onto the side guides");
assert(usb_z1 + 0.8 <= in_h - pry_d, "pry slot too close to the USB hole");
assert(tab_xy[1] - tab_pad_d / 2 - tab_slot - tab_chamfer >= sk_in0 + 0.3, "reset tab cut runs into the skirt");
assert(btn_xy[0] + tab_len + tab_slot <= in_l - 0.5, "reset tab root past the rear wall");
assert(notch_y0 - cy0 >= 3, "rear wall left too little to stop the board's corners");
if (magnets) {
  r = mag_hole_d / 2 + mag_chamfer;
  assert(mag_xy[1][0] - mag_xy[0][0] >= mag_hole_d + 0.7, "magnet pockets overlap");
  assert(r + 0.1 <= esp_rail_off, "magnet pockets cut the rails");
}

module rbox(l, w, h, r) translate([r, r, 0]) linear_extrude(h) offset(r) square([l - 2 * r, w - 2 * r]);
module at_inner() translate([wall, wall, floor_t]) children();
module box(a, b) translate(a) cube(b - a);

module usb_port_cutter() at_inner() {
  r = (usb_z1 - usb_z0) / 2;
  translate([-wall - 1, usb_y, (usb_z0 + usb_z1) / 2]) hull()
    for (s = [-1, 1]) translate([0, s * (usb_port_w / 2 - r), 0]) rotate([0, 90, 0]) cylinder(r = r, h = wall + 2);
}

// =============== TRAY ===============
module tray() {
  difference() {
    union() {
      difference() {
        rbox(out_l, out_w, floor_t + in_h, corner_r);
        at_inner() cube([in_l, in_w, in_h + 1]);
      }
      at_inner() for (side = [0, 1]) {
        e = side ? cy1 : cy0; s = side ? 1 : -1; wy = side ? in_w : 0;
        ry = in_w / 2 + s * esp_rail_off;
        box([0.5, min(ry, ry + s * esp_rail_w), 0], [sup_x1 - 0.5, max(ry, ry + s * esp_rail_w), esp_z]);
        box([0, min(wy, e + s * guide_gap), 0], [in_l, max(wy, e + s * guide_gap), guide_top]);
        p = guide_gap + snap_over; zb = esp_top + snap_lift;
        translate([esp_x0 + rib_x[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(rib_x[1] - rib_x[0])
          translate([e + s * guide_gap, 0]) scale([-s, 1])
            polygon([[-0.01, zb - guide_gap], [guide_gap, zb], [p, zb + snap_over], [p, zb + snap_over + 0.2], [-0.01, min(guide_top, zb + snap_over + 0.2 + p)]]);
      }
    }
    usb_port_cutter();
    translate([-1, out_w / 2 - pry_w / 2, floor_t + in_h - pry_d]) cube([wall + 2, pry_w, pry_d + 1]);
    // rear notch, down to the floor
    at_inner() box([in_l - 0.01, notch_y0, 0], [in_l + wall + 1, notch_y0 + notch_w, in_h + 1]);
    at_inner() for (x = snap_x, side = [0, 1]) detent_seat(x, side);
    magnet_pockets();
    // snap ribs cut free behind (the slot runs along the wall's face), at both
    // ends and in front below the floor, down into the floor
    at_inner() for (side = [0, 1]) {
      e = side ? cy1 : cy0; s = side ? 1 : -1;
      f = e + s * guide_gap; b = f + s * snap_t;
      x0 = esp_x0 + rib_x[0]; x1 = esp_x0 + rib_x[1];
      box([x0, min(b, b + s * snap_slot), -snap_sink], [x1, max(b, b + s * snap_slot), guide_top + 1]);
      for (xx = [[x0 - snap_slot, x0], [x1, x1 + snap_slot]])
        box([xx[0], min(f - s * snap_slot, b + s * snap_slot), -snap_sink], [xx[1], max(f - s * snap_slot, b + s * snap_slot), guide_top + 1]);
      box([x0, min(f, f - s * snap_slot), -snap_sink], [x1, max(f, f - s * snap_slot), 0.01]);
    }
  }
}

module magnet_pockets() at_inner() for (m = mag_xy) translate([m[0], m[1], 0]) {
  translate([0, 0, -mag_depth]) cylinder(d = mag_hole_d, h = mag_depth + 0.01, $fn = 64);
  translate([0, 0, -mag_chamfer]) cylinder(d1 = mag_hole_d, d2 = mag_hole_d + 2 * mag_chamfer + 0.02, h = mag_chamfer + 0.01, $fn = 64);
}

// =============== WEDGES (as slide_in_case.scad) ===============
module bump_profile(grow = 0) {
  run = bump_p / tan(bump_ang);
  offset(delta = grow) offset(r = bump_round) offset(delta = -bump_round)
    polygon([[-0.4, bump_zc - bump_flat / 2 - run - 0.4], [0, bump_zc - bump_flat / 2 - run],
             [bump_p, bump_zc - bump_flat / 2], [bump_p, bump_zc + bump_flat / 2],
             [0, bump_zc + bump_flat / 2 + run], [-0.4, bump_zc + bump_flat / 2 + run + 0.4]]);
}
module on_side(x, side, w) {
  translate([x - w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(w)
    if (side) translate([in_w - skirt_gap, 0]) children(); else translate([skirt_gap, 0]) mirror([1, 0]) children();
}
module detent_bump(x, side) on_side(x, side, bump_w) intersection() {
  bump_profile();
  translate([-0.3, 0]) square([10, 100]);
}
module detent_seat(x, side) on_side(x, side, seat_w) bump_profile(detent_clr);

module skirt(side) {
  y0 = side ? sk_in1 : skirt_gap;
  difference() {
    translate([skirt_end_gap, y0, skirt_z0]) cube([in_l - 2 * skirt_end_gap, skirt_t, in_h - skirt_z0 + 0.01]);
    for (x = snap_x)
      translate([x - pad_w / 2, side ? y0 - 1 : y0 + pad_t, skirt_z0 - 1])
        cube([pad_w, skirt_t - pad_t + 1, in_h - skirt_z0 + 1]);
  }
  for (x = snap_x) intersection() {
    detent_bump(x, side);
    translate([0, -5, skirt_z0]) cube([in_l, in_w + 10, in_h]);
  }
}

// =============== LID (modelled in place; flipped for printing) ===============
module lid() {
  difference() {
    union() {
      translate([0, 0, floor_t + in_h]) rbox(out_l, out_w, lid_t, corner_r);
      if (filler) c3_filler();
      at_inner() {
        for (side = [0, 1]) skirt(side);
        // plug filling the rear notch, flush with the wall inside and out
        box([in_l, notch_y0 + plug_clr, plug_clr], [in_l + wall, notch_y0 + notch_w - plug_clr, in_h + 0.01]);
      }
    }
    at_inner() for (tab_xy = tabs) {
      root_x = tab_xy[0] + tab_len;
      translate([0, 0, in_h - 1]) linear_extrude(lid_t + 2) tab_slot_2d(tab_xy);
      translate([0, 0, in_h + lid_t - tab_chamfer]) minkowski() {
        linear_extrude(0.01) tab_slot_2d(tab_xy);
        cylinder(r1 = 0, r2 = tab_chamfer + 0.01, h = tab_chamfer + 0.01, $fn = 12);
      }
      thin = lid_t - tab_t;
      translate([0, 0, in_h - 0.01]) linear_extrude(thin + 0.01) intersection() {
        tab_outline(tab_xy);
        translate([0, -50]) square([root_x - tab_ramp, 100]);
      }
      hull() {
        translate([root_x - tab_ramp - 0.01, tab_xy[1] - tab_w / 2, in_h - 0.01]) cube([0.01, tab_w, thin + 0.01]);
        translate([root_x - 0.01, tab_xy[1] - tab_w / 2, in_h - 0.01]) cube([0.01, tab_w, 0.01]);
      }
    }
    if (led_window) at_inner() intersection() {
      translate([led_xy[0], led_xy[1], in_h - 0.01]) cylinder(d = led_win_d, h = lid_t - led_win_skin + 0.01, $fn = 32);
      box([led_xy[0] - led_win_d, sk_in0 + 0.3, in_h - 1], [led_xy[0] + led_win_d, led_win_y1, in_h + lid_t]);
    }
    vents();
  }
  at_inner() for (t = tabs) translate([t[0], t[1], plunger_z0]) cylinder(d = plunger_d, h = in_h + lid_t - tab_t - plunger_z0 + 0.01);
}
module tab_slot_2d(tab_xy) {
  root_x = tab_xy[0] + tab_len;
  difference() {
    offset(delta = tab_slot) tab_outline(tab_xy);
    tab_outline(tab_xy);
    translate([root_x, tab_xy[1] - tab_w / 2 - tab_slot - 1]) square([tab_slot + 1, tab_w + 2 * tab_slot + 2]);
  }
}
module tab_outline(tab_xy) {
  translate(tab_xy) circle(d = tab_pad_d);
  translate([tab_xy[0], tab_xy[1] - tab_w / 2]) square([tab_len, tab_w]);
}

// Vents: the slide-in lid's holes, as a tidy block centred in the band between
// the reset tab and the far skirt.
module vents() at_inner() {
  m = vent_margin + vent_hole_d / 2;
  keep_out = [
    for (t = tabs) [t[0] - tab_pad_d / 2 - tab_slot, t[1] - tab_pad_d / 2 - tab_slot, t[0] + tab_len + tab_slot, t[1] + tab_pad_d / 2 + tab_slot],
    if (led_window) [led_xy[0] - led_win_d / 2, led_xy[1] - led_win_d / 2, led_xy[0] + led_win_d / 2, led_win_y1]];
  lo = tab_xy[1] + tab_pad_d / 2 + tab_slot + m;
  hi = sk_in1 - m;
  rows = floor((hi - lo) / vent_row) + 1;
  y0 = (lo + hi - (rows - 1) * vent_row) / 2;
  n = floor((in_l - 2 * m) / vent_pitch) + 1;
  x0 = (in_l - (n - 1) * vent_pitch) / 2;
  for (jr = [0 : rows - 1], i = [0 : n - 1]) {
    x = x0 + i * vent_pitch; y = y0 + jr * vent_row;
    hits = [for (r = keep_out) if (x > r[0] - m && x < r[2] + m && y > r[1] - m && y < r[3] + m) 1];
    if (len(hits) == 0) translate([x, y, in_h - 1]) {
      cylinder(d = vent_hole_d, h = lid_t + 2, $fn = 24);
      translate([0, 0, 1 + lid_t - vent_chamfer]) cylinder(d1 = vent_hole_d, d2 = vent_hole_d + 2 * vent_chamfer + 0.02, h = vent_chamfer + 0.01, $fn = 24);
    }
  }
}

// =============== C3 FILLER (board = "both", lid for a C3) ===============
// The C3 lid carries a block that comes down behind the C3 in the C6-length tray,
// between the side guides, so the board's rear edge has the same 0.3 mm stop as in
// the short case. Its back face sits 0.15 off the rear wall (the plug joins it in
// the middle), so a cable pushed in drives the board into the block and the block
// straight into the wall: it isn't a post that can bend off the lid. Take the lid
// off and the gap behind the board is open for a fingernail, as is the notch.
fl_x0 = front_gap + c3_l + rear_gap; fl_x1 = in_l - 0.15;
fl_clr = 0.15;
module c3_filler() at_inner() {
  box([fl_x0, cy0 - guide_gap + fl_clr, plug_clr], [fl_x1, cy1 + guide_gap - fl_clr, skirt_z0 - 0.3]);
  box([fl_x0, sk_in0 + 0.3, plug_clr], [fl_x1, sk_in1 - 0.3, in_h + 0.01]);
  box([fl_x1 - 0.01, notch_y0 + plug_clr, plug_clr], [in_l + 0.01, notch_y0 + notch_w - plug_clr, in_h + 0.01]);
}
assert(board != "both" || fl_x1 - fl_x0 >= 2, "C3 filler too thin");

// =============== stand-in parts (preview and clash check) ===============
module esp_dummy() at_inner() {
  color("royalblue") box([esp_x0, esp_y0, esp_z], [esp_x1, esp_y1, esp_top]);
  color("dimgray") box([esp_x0 + 11, esp_y0 + 4, esp_top], [esp_x1 - 1, esp_y1 - 4, esp_top + esp_parts_h]);
  color("gold") for (e = [esp_y0 + 1.38, esp_y1 - 1.38])
    box([esp_x0 + 1.5, e - pad_d / 2, esp_z - esp_tails], [esp_x1 - 1.5, e + pad_d / 2, esp_z]);
  color("white") for (by = [btn_xy[1], esp_y1 - btn_from_edge])
    box([btn_xy[0] - 1.5, by - 1.75, esp_top], [btn_xy[0] + 1.5, by + 1.75, esp_top + btn_top]);
  color("lime") translate([led_xy[0], led_xy[1], esp_top]) cube([1.6, 1.6, 0.6], center = false);
  color("silver") translate([esp_x0 - usb_overhang, usb_y, esp_top + usb_h / 2]) hull()
    for (s = [-1, 1]) translate([0, s * (usb_w / 2 - usb_h / 2), 0]) rotate([0, 90, 0]) cylinder(d = usb_h, h = usb_len);
}
module magnet_dummy() color("silver") at_inner() for (m = mag_xy)
  translate([m[0], m[1], -mag_depth]) cylinder(d = mag_d, h = mag_t, $fn = 64);
module everything_else() { esp_dummy(); magnet_dummy(); }
module slice_x(x, c) color(c) intersection() { children(); translate([x - 0.5, -10, -10]) cube([1, 100, 60]); }

// Laid out with RESET at low y; mirrored so that, looking down with USB-C to the
// left, RESET is on the far side (as slide_in_case.scad).
module reset_side_up() translate([0, out_w, 0]) mirror([0, 1, 0]) children();

reset_side_up() {
  if (part == "tray") tray();
  else if (part == "lid") translate([0, out_w, out_h]) rotate([180, 0, 0]) lid();
  else if (part == "clash_lid_tray") intersection() { tray(); lid(); }
  else if (part == "clash_lid_parts") intersection() { lid(); everything_else(); }
  else if (part == "clash_tray_parts") intersection() { tray(); everything_else(); }
  else if (part == "closed") { color("steelblue") tray(); color("lightgray") lid(); }
  else if (part == "fit") { tray(); esp_dummy(); magnet_dummy(); if (filler) color("orange") c3_filler(); }
  else if (part == "tilt") {
    tray(); magnet_dummy();
    at_inner() translate([esp_x0, 0, esp_z]) rotate([0, -tilt_deg, 0]) translate([-esp_x0, 0, -esp_z]) translate([-wall, -wall, -floor_t]) esp_dummy();
  }
  else if (part == "tilt_section") intersection() {   // "tilt", cut along the centre line
    union() {
      color("steelblue") tray(); magnet_dummy();
      at_inner() translate([esp_x0, 0, esp_z]) rotate([0, -tilt_deg, 0]) translate([-esp_x0, 0, -esp_z]) translate([-wall, -wall, -floor_t]) esp_dummy();
    }
    translate([-5, wall + usb_y, -10]) cube([200, 50, 60]);
  }
  else if (part == "snap_section") {
    slice_x(wall + esp_x0 + (rib_x[0] + rib_x[1]) / 2, "lightsteelblue") tray();
    slice_x(wall + esp_x0 + (rib_x[0] + rib_x[1]) / 2, "royalblue") esp_dummy();
    slice_x(wall + esp_x0 + (rib_x[0] + rib_x[1]) / 2, "silver") magnet_dummy();
  }
  else if (part == "section") intersection() {
    union() { color("steelblue") tray(); color("lightgray") lid(); everything_else(); }
    translate([-5, wall + usb_y, -10]) cube([200, 50, 60]);
  }
  else { color("steelblue") tray(); color("white", 0.35) lid(); everything_else(); }
}
