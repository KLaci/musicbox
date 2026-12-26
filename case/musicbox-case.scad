// Kids' RFID music player: IKEA KALLSUP speaker + power bank + inline USB switch + Pi Zero 2 W + RC522.
// Plan: a small "boombox", 167 x 78 x 99 mm, three parts, all printed without supports.
//   Tub:     power bank lies flat at the bottom, LED side down, USB end to the right. Front window for
//            the speaker grille. Back: speaker USB-C window, power bank button hole, and an open niche
//            to plug the charger into the power bank. Floor: LED window and finger room under the niche.
//   Chassis: drops in on top of the power bank. Carries the card pocket with the reader standing right
//            behind it, the Pi (screwed on, connectors down) and brackets that hold the switch up to the
//            lid. Everything can be wired on the table before it goes in the tub.
//   Lid:     two tabs hook into the left wall, three M3 screws hold the rest. Opens over the speaker
//            buttons, the rocker switch and the card slot. Traps speaker, chassis and switch.
// Coordinates: x=0, y=0 is the inner front left corner of the tub, z=0 the underside of its floor.
// The power bank's charging input is in the middle of its USB end, about 3 mm behind the USB-A plug, so
// there is no full wall between the two plugs, only a low rib below them.

$fa = 2;
$fs = 0.4;

/* [Output] */
// What to show; "ghosts" are the components, for checking the fit
part = "print"; // [print, tub, chassis, lid, assembly, ghosts, check, check_parts, check_drop]

/* [Parts to fit] */
// Speaker width, depth, height
spk = [70, 70, 72];
// USB-C port below the top of the speaker
spk_usb_down = 15;
// Power bank length, width, thickness
bank = [102, 65, 18];
// Corner radius of the power bank
bank_r = 7;
// Center of the side button, from the USB end
bank_btn = 18.6;
// Center of the USB-A port, from the long edge without the button
bank_usb_a = 16.5;
// Center of the charging input, from the same edge
bank_in = 32.5;
// Switch body length, width, height without the rocker
sw = [62, 20, 16];
// Opening for the rocker (length, width)
rocker = [34, 16];
// RFID board length, width
rc = [60, 40];
// Card width and how deep it goes in, measured from the top of the lid
card_w = 54;
card_depth = 50;
// Card slot gap (fits laminated cards or cards with stickers)
card_gap = 3.2;

/* [Case] */
wall = 2.4;
floor_t = 2.4;
deck_t = 2.4;
lid_t = 3.2;
// Outer vertical corner radius
corner_r = 8;
// Inner size of the tub
in_x = 162;
in_y = 73.4;
// Gap between chassis and tub per side
fit = 0.4;

/* [Decoration] */
// Name debossed on the front, below the speaker (empty for none)
kid_name = "";
// Music note on the front
note = true;

e = 0.01;

// Heights
deck_z = floor_t + bank[2] + 0.8;
deck_top = deck_z + deck_t;
tub_h = deck_top + spk[2] + 0.5;
total_h = tub_h + lid_t;

// Speaker
spk_x0 = 4.5;
spk_y0 = 0.4;
spk_cx = spk_x0 + spk[0] / 2;
spk_cy = spk_y0 + spk[1] / 2;

// Power bank, pushed to the back wall so its button can be reached
bank_x0 = 1;
bank_x1 = bank_x0 + bank[0];
bank_y0 = in_y - 1.5 - bank[1];

// Charging niche
niche_x = [105.5, 150.5];
niche_y = 31;
niche_top = 39;

// Partition between speaker and electronics; also the left end of card pocket and reader
prt_x = spk_x0 + spk[0] + 0.7;
prt_t = 2;
prt_x1 = prt_x + prt_t;

// Card pocket (y: front wall, gap, rear wall)
pk_y = 23.4;
pk_t = 2;
pk_gap = card_gap + 0.3;
pk_w = card_w + 3.5;
pk_cy = pk_y + pk_t + pk_gap / 2;
pk_y1 = pk_y + 2 * pk_t + pk_gap;
pk_x1 = prt_x1 + pk_w + pk_t;
pk_cx = prt_x1 + pk_w / 2;
pk_top = tub_h - 0.2;
card_z = total_h - card_depth;

// Reader, standing on its long edge behind the pocket, header to the right
rc_y = pk_y1 + 2;
rc_slot = 2;
rc_lip = 1.8;
rc_z = tub_h - 1 - rc[1];

// Pi, upright, connectors down, components to the back
pl_y = 40;
pl_t = 2.4;
pi_x0 = 92;
pi_z0 = tub_h - 2.5 - 30;
pi_stand = 4;

// Switch, rocker up
sw_cx = 119;
sw_y0 = 2.5;
sw_recess = 0.8;
sw_z = tub_h + sw_recess - sw[2] - 0.4;

// Lid screws: position and the wall corner the boss grows from
bosses = [
  [[in_x - 4.3, 4.3], [in_x, 0]],
  [[in_x - 4.3, in_y - 4.3], [in_x, in_y]],
  [[82, in_y - 3.9], [82, in_y]],
];
// Lid tabs on the left wall [y0, y1]
tabs = [[8, 26], [47, 65]];

echo(outer = [in_x + 2 * wall, in_y + 2 * wall, total_h], card_sticks_out = 85.6 - card_depth);

// ---------- helpers ----------

module plan(d = 0) {
  translate([in_x / 2, in_y / 2])
    offset(corner_r - wall + d) square([in_x - 2 * (corner_r - wall), in_y - 2 * (corner_r - wall)], center = true);
}

module box(x, y, z) translate([x[0], y[0], z[0]]) cube([x[1] - x[0], y[1] - y[0], z[1] - z[0]]);

// Extrude a 2D [x, z] shape along y from y0 to y1
module along_y(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();

// Extrude a 2D [y, z] shape along x from x0 to x1
module along_x(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();

// Opening with 45 degree top corners, c wide each: only the short flat top is a bridge
module arch(x0, x1, z0, z1, c) polygon([[x0, z0], [x1, z0], [x1, z1 - c], [x1 - c, z1], [x0 + c, z1], [x0, z1 - c]]);

module vent(c, z0, z1, w = 3) polygon([
  [c, z0], [c + w / 2, z0 + w / 2], [c + w / 2, z1 - w / 2], [c, z1], [c - w / 2, z1 - w / 2], [c - w / 2, z0 + w / 2]]);

// Wall opening along y, the (convex) 2D shape is beveled by b at the outer face y1; y0 is inside
module window(y0, y1, b = 1) {
  s = sign(y1 - y0);
  along_y(min(y0, y1 + s), max(y0, y1 + s)) children();
  hull() {
    along_y(y1 - s * b - e, y1 - s * b + e) children();
    along_y(y1 + s * 0.5 - e, y1 + s * 0.5 + e) offset(delta = b + 0.5) children();
  }
}

module rrect(size, r) offset(r) square([size[0] - 2 * r, size[1] - 2 * r], center = true);

// Plate cutter that flares out by f at the top (z = h)
module flared(size, r, h, f) {
  translate([0, 0, -1]) linear_extrude(h + 2) rrect(size, r);
  hull() {
    translate([0, 0, h - f]) linear_extrude(e) rrect(size, r);
    translate([0, 0, h + 0.5]) linear_extrude(e) rrect([size[0] + 2 * f + 1, size[1] + 2 * f + 1], r + f);
  }
}

module bank2d(d = 0) translate([bank_x0 + bank[0] / 2, bank_y0 + bank[1] / 2]) offset(d) rrect([bank[0], bank[1]], bank_r);

module note2d() {
  for (x = [-11, 13]) translate([x, -17 + (x > 0 ? 3 : 0)]) rotate(20) scale([1.3, 1]) circle(6.5);
  translate([-6.4, -16]) square([3.6, 34]);
  translate([17.6, -13]) square([3.6, 34]);
  polygon([[-6.4, 12], [21.2, 15], [21.2, 24], [-6.4, 21]]);
}

module power2d(d = 11, t = 1.6) {
  difference() {
    circle(d = d);
    circle(d = d - 2 * t);
    translate([-2.2, 0]) square([4.4, d]);
  }
  translate([-t / 2, 0]) square([t, d / 2 + 0.6]);
}

// ---------- tub ----------

module boss(p, c) {
  drop = 1.2 * (norm(p - c) + 4);
  hull() {
    translate([p[0], p[1], tub_h - 13]) cylinder(d = 7.6, h = 14);
    translate(concat(c + 0.1 * (c - p), tub_h - 13 - drop)) cylinder(d = 1, h = 13 + drop);
    // fills the wedge between a corner boss and both walls
    if (c[1] != p[1] && c[0] != p[0]) for (q = [[c[0], p[1]], [p[0], c[1]]])
      translate(concat(q + 0.1 * (q - p), tub_h - 13)) cylinder(d = 1, h = 13);
  }
}

module tub_solid() {
  difference() {
    hull() {
      linear_extrude(e) plan(wall - 0.5);
      translate([0, 0, 0.5]) linear_extrude(tub_h) plan(wall);
    }
    translate([0, 0, floor_t]) linear_extrude(tub_h + 5) plan();
  }
  intersection() {
    linear_extrude(tub_h + 1) plan(wall / 2);
    union() {
      for (b = bosses) boss(b[0], b[1]);
      // corner blocks hold the power bank and carry the chassis
      difference() {
        for (y = [[-1, bank_y0 + 6], [bank_y0 + bank[1] - 6, in_y + 1]]) {
          box([-1, 7], y, [floor_t - e, deck_z]);
          box([bank_x1 - 5, bank_x1 + 2.5], y, [floor_t - e, deck_z]);
        }
        translate([0, 0, floor_t]) linear_extrude(deck_z) bank2d(0.4);
      }
      // front ribs keep the power bank against the back wall
      for (x = [35, 70]) box([x, x + 2.4], [-1, bank_y0 - 0.4], [floor_t - e, deck_z]);
      // side walls of the charging niche
      box([bank_x1 + 1.5, niche_x[1] + 2], [niche_y - 2, niche_y], [floor_t - e, 6]);
      box([140, niche_x[1] + 2], [niche_y - 2, niche_y], [floor_t - e, deck_z]);
      box([niche_x[1], niche_x[1] + 2], [niche_y - 2, in_y + 1], [floor_t - e, deck_z]);
      box([in_x - 6, in_x + 1], [14, 16.4], [floor_t - e, deck_z]);
    }
  }
}

module tub() {
  difference() {
    tub_solid();
    translate([-50, -50, tub_h]) cube([300, 200, 50]);
    // speaker front window, open at the top, closed by the lid
    window(1, -wall) hull() {
      for (x = [spk_x0 + 4 + 6, spk_x0 + spk[0] - 4 - 6]) translate([x, deck_top + 7 + 6]) circle(6);
      translate([spk_x0 + 4, deck_top + 13]) square([spk[0] - 8, spk[2]]);
    }
    // back: speaker USB-C, power bank button, charging niche
    window(in_y - 0.3, in_y + wall) arch(spk_cx - 21, spk_cx + 21, 52, 91, 12);
    window(in_y - 0.3, in_y + wall) arch(bank_x1 - bank_btn - 12, bank_x1 - bank_btn + 12, floor_t + 1, 20, 6);
    window(in_y - 0.3, in_y + wall) arch(niche_x[0] + 3, niche_x[1] - 0.5, floor_t + 1, niche_top, 14);
    for (i = [0:5]) along_y(in_y - 1, in_y + wall + 1) vent(104 + 9 * i, 50, 84);
    // sides: air for the speaker and the Pi
    along_x(-wall - 1, 1) for (i = [0:4]) vent(in_y / 2 + 9 * (i - 2), 44, 80);
    along_x(in_x - 1, in_x + wall + 1) for (i = [0:4]) vent(in_y / 2 + 9 * (i - 2), 44, 80);
    // floor: charge LEDs, finger room below the charging plug
    translate([bank_x1 - 19.6, bank_y0 + bank[1] - 9.2, -1]) linear_extrude(floor_t + 2) rrect([16, 8], 3);
    translate([127, bank_y0 + bank_in + 6.6, -1]) linear_extrude(floor_t + 1 + e) rrect([38, 28], 6);
    // screws
    for (b = bosses) translate([b[0][0], b[0][1], tub_h - 11]) cylinder(d = 2.8, h = 12);
    // blind slots for the lid tabs
    for (t = tabs) box_tab(t, 0.4);
    // decoration
    if (note) along_y(-wall - 1, -wall + 0.8) translate([116, 50]) note2d();
    if (kid_name != "") along_y(-wall - 1, -wall + 0.8) translate([spk_cx, 16])
      text(kid_name, size = 11, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
  }
}

// Nose of a lid tab (g = 0) or its slot in the tub wall (g = clearance)
module box_tab(t, g) translate([0, t[1] + g, tub_h - 4.2]) rotate([90, 0, 0]) linear_extrude(t[1] - t[0] + 2 * g)
  polygon([[0.31, 1.4 + g], [-1.1 - g / 2, 0.8 + g], [-1.1 - g / 2, 0.2 - g], [0.31, -1.2 - g]]);

// ---------- chassis ----------

module niche2d(d = 0) offset(delta = d) arch(niche_x[0], niche_x[1], deck_z - 5, niche_top, 14);

module chassis_solid() {
  // deck
  difference() {
    translate([0, 0, deck_z]) linear_extrude(deck_t) plan(-fit);
    // cable opening above the USB-A plug
    box([107, in_x + 1], [-1, 21.5], [0, 50]);
    box([139, in_x + 1], [-1, niche_y - 2], [0, 50]);
  }
  // charging niche
  intersection() {
    along_y(niche_y - 2, in_y - fit - 0.3) niche2d(2);
    translate([0, 0, deck_z]) cube([200, 200, 100]);
  }
  // speaker stops
  for (y = [10, 52]) box([fit + 0.2, spk_x0 - 0.6], [y, y + 10], [deck_top - e, deck_top + 30]);
  for (x = [8, 57]) box([x, x + 14], [spk_y0 + spk[1] + 0.7, in_y - fit], [deck_top - e, deck_top + 20]);
  // partition
  box([prt_x, prt_x1], [1, in_y - 1.4], [deck_top - e, deck_top + 34]);
  box([prt_x, prt_x1], [pk_y, pl_y + pl_t], [deck_top - e, pk_top]);
  // card pocket
  box([prt_x, pk_x1], [pk_y, pk_y1], [deck_top - e, pk_top]);
  // reader: ledge with a 45 degree underside, spacers and lips
  lip1 = rc_y + rc_slot + rc_lip;
  box([prt_x1 - 1, pk_x1 - 0.5], [pk_y1 - 1, lip1], [rc_z - 1.5, rc_z]);
  along_x(prt_x1 - 1, pk_x1 - 0.7) polygon([[pk_y1 - 1, rc_z - 1], [lip1 - 0.1, rc_z - 1], [lip1 - 0.1, rc_z - 1.6], [pk_y1 - 1, rc_z - 2.7 - (lip1 - pk_y1)]]);
  for (y = [[pk_y1 - 1, rc_y], [lip1 - rc_lip, lip1]]) {
    box([prt_x1 - 1, prt_x1 + 34], y, [rc_z - 1, rc_z + 3]);
    box([prt_x1 - 1, prt_x1 + 3], y, [rc_z - 1, pk_top]);
  }
  box([prt_x1 + 31, prt_x1 + 34], [pk_y1 - 1, rc_y], [rc_z - 1, pk_top]);
  // Pi plate and standoffs
  box([prt_x + e, pi_x0 + 65], [pl_y, pl_y + pl_t - e], [deck_top - e, pi_z0 + 30]);
  for (p = pi_holes()) translate([p[0], pl_y + pl_t, p[1]]) hull() {
    rotate([-90, 0, 0]) cylinder(d = 6, h = pi_stand);
    translate([-3, -0.5, -3 - pi_stand]) cube([6, 0.5, 6]);
  }
  // switch brackets
  for (x = [92, 112, 131]) along_x(x, x + 3) polygon([[pk_y + e, sw_z], [sw_y0 - 0.3, sw_z], [sw_y0 - 0.3, sw_z + 3],
    [sw_y0 - 1.7, sw_z + 3], [sw_y0 - 1.7, sw_z - 1.5], [pk_y + e, sw_z - 1.5 - (pk_y - sw_y0 + 1.7)]]);
}

function pi_holes() = [for (x = [3.5, 61.5], z = [3.5, 26.5]) [pi_x0 + x, pi_z0 + z]];

module chassis() difference() {
  chassis_solid();
  // niche interior, open to the power bank and the back
  along_y(niche_y, in_y + 5) niche2d();
  // card space with a flared mouth
  along_x(prt_x1 + e, prt_x1 + pk_w) translate([pk_cy, 0]) polygon([for (s = [-1, 1], q = [[0, card_z], [0, pk_top - 1.2], [2.2, pk_top + 1]])
    [s * (pk_gap / 2 + q[0]), q[1]]], [[0, 1, 2, 5, 4, 3]]);
  // cable passages: front to back, and lightening of the pocket base
  along_y(pk_y - 1, pl_y + pl_t + 1) arch(80.5, 102.5, deck_top, card_z - 3, 10.9);
  along_y(pk_y - 1, pk_y1 - 2) arch(107, 132, deck_top, card_z - 3, 12.4);
  // jumper wires pass below the Pi
  along_y(pl_y - 1, pl_y + pl_t + 1) arch(112, 146, niche_top + 3, pi_z0 - 1, 12);
  // Pi screws, M2.5 self-tapping
  for (p = pi_holes()) translate([p[0], pl_y - 1, p[1]]) rotate([-90, 0, 0]) cylinder(d = 2.1, h = 20);
  // body of the Pi power plug
  box([pi_x0 + 5, pi_x0 + 17], [pl_y + pl_t + 1, in_y], [pi_z0 - 30, pi_z0 + 1.2]);
  // room for the screw bosses when the chassis drops in
  for (b = bosses) translate([b[0][0], b[0][1], 0]) linear_extrude(200) hull() {
    circle(d = 9.4);
    translate(1.6 * (b[1] - b[0])) circle(d = 9.4);
  }
}

// ---------- lid ----------

module lid() difference() {
  union() {
    translate([0, 0, tub_h]) hull() {
      linear_extrude(lid_t - 1.2) plan(wall);
      linear_extrude(lid_t) plan(wall - 1.2);
    }
    // frame that centers the switch below its window
    difference() {
      box([sw_cx - sw[0] / 2 - 2, sw_cx + sw[0] / 2 + 2], [0.5, pk_y - 0.4], [tub_h - 4, tub_h + e]);
      sw_space();
    }
    // tabs
    for (t = tabs) {
      box([0.3, 2.5], t, [tub_h - 5.6, tub_h + e]);
      box_tab(t, 0);
    }
  }
  sw_space();
  translate([spk_cx, spk_cy, tub_h]) flared([spk[0] - 8, spk[1] - 8], 6, lid_t, 1.2);
  translate([sw_cx, sw_y0 + sw[1] / 2, tub_h]) flared(rocker, 2, lid_t, 1.2);
  translate([pk_cx, pk_cy, tub_h]) flared([pk_w - 0.5, card_gap], 0.5, lid_t, 1.6);
  translate([91, sw_y0 + sw[1] / 2, total_h - 0.8]) linear_extrude(1) power2d();
  for (b = bosses) translate([b[0][0], b[0][1], tub_h]) {
    translate([0, 0, -1]) cylinder(d = 3.4, h = 10);
    translate([0, 0, lid_t - 1.8]) cylinder(d1 = 3.4, d2 = 7.2, h = 1.9);
  }
}

module sw_space() box([sw_cx - sw[0] / 2 - 0.4, sw_cx + sw[0] / 2 + 0.4], [sw_y0 - 0.4, sw_y0 + sw[1] + 0.4], [0, tub_h + sw_recess]);

// ---------- components, for fit checks only ----------

function at(o, a, b) = [o + a, o + b];

module ghosts() {
  translate([spk_x0, spk_y0, deck_top + 0.05]) cube(spk);
  translate([0, 0, floor_t + 0.05]) linear_extrude(bank[2]) bank2d();
  // USB-A plug with strain relief, charging plug in the niche
  box([bank_x1 + e, bank_x1 + 31], at(bank_y0 + bank_usb_a, -7.5, 7.5), [7.5, 15.5]);
  box([bank_x1 + e, bank_x1 + 35], at(bank_y0 + bank_in, -6, 6), [7.5, 15.5]);
  // switch with rocker and cable stubs
  box(at(sw_cx, -31, 31), [sw_y0, sw_y0 + sw[1]], [sw_z + 0.1, sw_z + 0.1 + sw[2]]);
  box(at(sw_cx, -12, 12), at(sw_y0 + 10, -7, 7), [sw_z + 1, sw_z + sw[2] + 4.7]);
  box(at(sw_cx, -41, 41), at(sw_y0 + 10, -2, 2), [sw_z + 6, sw_z + 10]);
  // reader, crystal, header with jumper plugs
  box(at(prt_x1 + 0.2, 0, rc[0]), [rc_y + 0.2, rc_y + 1.8], at(rc_z + 0.05, 0, rc[1]));
  box(at(prt_x1 + 0.2, 47, 57), [rc_y + 1.8, rc_y + 5.6], at(rc_z, 1, 5));
  box(at(prt_x1 + 0.2, 54, 76), [rc_y + 0.5, rc_y + 5], at(rc_z, 9, 31));
  // Pi with SD card, jumper plugs and power plug
  py = pl_y + pl_t + pi_stand + 0.05;
  box([pi_x0, pi_x0 + 67.5], [py, py + 1.5], [pi_z0, pi_z0 + 30]);
  box([pi_x0 + 7, pi_x0 + 58], [py, py + 20], [pi_z0 + 23.5, pi_z0 + 29]);
  box(at(pi_x0 + 11, -5.5, 5.5), [py - 0.5, py + 6.5], [pi_z0 - 24, pi_z0 + 1]);
  // card
  box(at(pk_cx, -27, 27), at(pk_cy, -0.4, 0.4), at(card_z + 0.05, 0, 85.6));
}

// ---------- output ----------

module lid_print() translate([0, in_y, total_h]) rotate([180, 0, 0]) lid();
module chassis_print() translate([0, 0, -deck_z]) chassis();

if (part == "tub") tub();
else if (part == "chassis") chassis_print();
else if (part == "lid") lid_print();
else if (part == "ghosts") ghosts();
else if (part == "assembly") { tub(); chassis(); lid(); }
else if (part == "check") intersection() { union() { tub(); chassis(); lid(); } ghosts(); }
else if (part == "check_parts") union() {
  intersection() { tub(); chassis(); }
  intersection() { chassis(); lid(); }
  intersection() { tub(); lid(); }
}
else if (part == "check_drop") for (dz = [2:6:90]) intersection() { tub(); translate([0, 0, dz]) { chassis(); translate([spk_x0, spk_y0, deck_top]) cube(spk); } }
else {
  step = in_y + 2 * wall + 5.5;
  translate([-in_x / 2, -in_y / 2, 0]) {
    tub();
    translate([0, step - wall, 0]) chassis_print();
    translate([0, -step, 0]) lid_print();
  }
}
