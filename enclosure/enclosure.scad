// P1 interface enclosure - final printable sliding dovetail lid edition

$fn = 48;
part = "assembled"; // "base", "lid", "both", or "assembled"

// ---------- Main dimensions (mm) ----------
pcb_x = 32.72;
pcb_y = 52.70;
pcb_t = 1.60;             // measured approx. 1.5-2.0
clearance = 0.45;
wall = 2.4;               // leaves 1.3 mm solid outer wall behind the groove
floor_t = 2.0;
lid_t = 2.4;              // lid thickness; rear short wall is lower by this exact amount
inner_x = pcb_x + 2 * clearance;
inner_y = pcb_y + 2 * clearance;
outer_x = inner_x + 2 * wall;
outer_y = inner_y + 2 * wall;
base_h = 36.0;            // lid underside plane; preserves 10 mm above the 20 mm tall J2+cable
total_h = base_h + lid_t; // overall closed enclosure height
pcb_z = 6.0;              // PCB underside height from outside bottom (4.0 mm above inner floor)
support_ledge = 1.30;     // continuous internal PCB support ledge width from inner wall

// ---------- Sliding lid & groove geometry ----------
groove_depth = 1.1;                                // horizontal cut depth into left, right, and front walls
top_flat = 0.40;                                   // vertical top edge on rail to avoid a curling 45 deg knife-edge
groove_base_h = lid_t - groove_depth - top_flat;   // lower vertical rail section (0.90 mm)
slide_clearance = 0.25;                            // horizontal clearance per side (~0.25 mm normal on 45 deg slope)
front_stop_clearance = 0.35;                       // front stop clearance along Y
bottom_chamfer = 0.25;                             // elephant's foot relief chamfer on lid sliding edges

// Safe center-rear snap detent (leaves 0.15 mm vertical play in the 45 deg groove)
enable_detent = true;
detent_w = 8.0;                                    // bump width along X
detent_h = 0.20;                                   // single 0.20 mm layer height above rear wall top
detent_y_center = outer_y - wall + 0.8;            // centered inside the rear wall (leaves ~0.95 mm rear lid margin)
detent_flat_len = 0.7;                             // flat top length along Y (45 deg ramps on both sides)
detent_pocket_depth = 0.40;                        // recessed pocket depth on lid underside

// ---------- RJ socket aperture ----------
// User measured socket envelope: 12 mm wide, 16 mm high including PCB thickness.
// Aperture is intentionally generous to clear the plug latch; position is still
// a first-fit estimate from the J1 footprint and must be checked with the real plug.
port_w = 14.0;
port_h = 10.0;
port_x_from_pcb_left = 18.66;
port_center_x = wall + clearance + port_x_from_pcb_left;
port_center_z = 14.0;

// ---------- Engraved marking ----------
engrave_depth = 0.60;
label_main_size = 4.5;
label_small_size = 3.8;
label_font = "Liberation Sans:style=Bold";

// ---------- Helpers ----------
module hollow_shell(h) {
    difference() {
        cube([outer_x, outer_y, h]);
        translate([wall, wall, floor_t])
            cube([inner_x, inner_y, h - floor_t + 0.02]);
    }
}

module pcb_supports() {
    // Continuous internal perimeter ledge fused cleanly into all four inner walls and floor.
    overlap = 0.20;
    ledge_h = (pcb_z - floor_t) + overlap;

    // Left and right support rails
    translate([wall - overlap, wall - overlap, floor_t - overlap])
        cube([support_ledge + overlap, inner_y + 2 * overlap, ledge_h]);
    translate([wall + inner_x - support_ledge, wall - overlap, floor_t - overlap])
        cube([support_ledge + overlap, inner_y + 2 * overlap, ledge_h]);

    // Front and rear support rails
    translate([wall - overlap, wall - overlap, floor_t - overlap])
        cube([inner_x + 2 * overlap, support_ledge + overlap, ledge_h]);
    translate([wall - overlap, wall + inner_y - support_ledge, floor_t - overlap])
        cube([inner_x + 2 * overlap, support_ledge + overlap, ledge_h]);
}

module sliding_groove_cutout() {
    // Three-stage support-free dovetail channel:
    // 1) vertical lower pocket, 2) 45-degree slope, 3) vertical upper exit.
    // Opens straight through the rear short wall (y = outer_y).
    eps = 0.01;
    z_slope_bot = base_h + groove_base_h;
    z_slope_top = total_h - top_flat;

    union() {
        // Lower vertical groove
        translate([wall - groove_depth, wall - groove_depth, base_h])
            cube([inner_x + 2 * groove_depth,
                  inner_y + groove_depth + wall + 1.0,
                  groove_base_h]);

        // 45-degree dovetail transition
        hull() {
            translate([wall - groove_depth, wall - groove_depth, z_slope_bot - eps])
                cube([inner_x + 2 * groove_depth,
                      inner_y + groove_depth + wall + 1.0,
                      eps]);
            translate([wall, wall, z_slope_top - eps])
                cube([inner_x,
                      inner_y + wall + 1.0,
                      eps]);
        }

        // Upper vertical clearance to avoid a fragile 45-degree knife-edge
        translate([wall, wall, z_slope_top - eps])
            cube([inner_x,
                  inner_y + wall + 1.0,
                  top_flat + eps + 0.05]);
    }
}

module base_rear_detent_bump() {
    // Low-profile 45-degree ramped ridge centered on top of the lowered rear short wall.
    base_len = detent_flat_len + 2 * detent_h;
    eps = 0.01;
    hull() {
        translate([outer_x / 2 - detent_w / 2, detent_y_center - base_len / 2, base_h - 0.05])
            cube([detent_w, base_len, 0.05]);
        translate([outer_x / 2 - detent_w / 2, detent_y_center - detent_flat_len / 2, base_h + detent_h - eps])
            cube([detent_w, detent_flat_len, eps]);
    }
}

module base() {
    union() {
        difference() {
            union() {
                hollow_shell(total_h);
                pcb_supports();
            }

            // Sliding lid groove and lowered rear entry wall.
            sliding_groove_cutout();

            // RJ11/RJ12 cable opening through the short front wall.
            translate([port_center_x - port_w / 2, -0.02, port_center_z - port_h / 2])
                cube([port_w, wall + 0.05, port_h]);

            // Evenly spaced ventilation slots on BOTH long side walls.
            for (z = [7, 11, 15, 19, 23])
                for (i = [-4.5 : 1 : 4.5]) {
                    yy = outer_y / 2 + i * 4.4 - 1.3;
                    translate([-0.02, yy, z])
                        cube([wall + 0.05, 2.6, 1.25]);
                    translate([outer_x - wall - 0.03, yy, z])
                        cube([wall + 0.05, 2.6, 1.25]);
                }

            // Centered ventilation slots at the rear short wall.
            for (i = [-2.5 : 1 : 2.5]) {
                xx = outer_x / 2 + i * 4.5 - 1.25;
                translate([xx, outer_y - wall - 0.02, 8])
                    cube([2.5, wall + 0.05, 2.0]);
            }

            // Recessed, three-line project marking on the OUTSIDE BOTTOM face.
            // Centered on the broad face parallel to the PCB and oriented
            // to read normally when the enclosure is turned over.
            translate([outer_x / 2, outer_y / 2, -0.01])
                mirror([0, 1, 0]) {
                    linear_extrude(height = engrave_depth + 0.02)
                        translate([0, 4.8, 0])
                        text("P1 interface", size = label_main_size, font = label_font,
                             halign = "center", valign = "center", spacing = 1.1);
                    linear_extrude(height = engrave_depth + 0.02)
                        text("v1.0", size = label_small_size, font = label_font,
                             halign = "center", valign = "center");
                    linear_extrude(height = engrave_depth + 0.02)
                        translate([0, -4.8, 0])
                        text("halacs.hu", size = label_small_size, font = label_font,
                             halign = "center", valign = "center");
                }
        }

        if (enable_detent) {
            base_rear_detent_bump();
        }
    }
}

module lid_body() {
    // Matching dovetail sliding lid with bottom elephant's-foot chamfer on sliding edges
    // and a vertical flush rear edge. Prints flat on Z=0 with zero overhangs.
    eps = 0.01;
    z_slope_bot = groove_base_h;
    z_slope_top = lid_t - top_flat;

    x0_ch  = wall - groove_depth + slide_clearance + bottom_chamfer;
    w_ch   = inner_x + 2 * (groove_depth - slide_clearance - bottom_chamfer);
    y0_ch  = wall - groove_depth + front_stop_clearance + bottom_chamfer;
    len_ch = outer_y - y0_ch;

    x0_bot  = wall - groove_depth + slide_clearance;
    w_bot   = inner_x + 2 * (groove_depth - slide_clearance);
    y0_bot  = wall - groove_depth + front_stop_clearance;
    len_bot = outer_y - y0_bot;

    x0_top  = wall + slide_clearance;
    w_top   = inner_x - 2 * slide_clearance;
    y0_top  = wall + front_stop_clearance;
    len_top = outer_y - y0_top;

    union() {
        // Bottom chamfer + lower vertical rail section
        hull() {
            translate([x0_ch, y0_ch, 0])
                cube([w_ch, len_ch, eps]);
            translate([x0_bot, y0_bot, bottom_chamfer])
                cube([w_bot, len_bot, z_slope_bot - bottom_chamfer]);
        }

        // 45-degree dovetail slope
        hull() {
            translate([x0_bot, y0_bot, z_slope_bot - eps])
                cube([w_bot, len_bot, eps]);
            translate([x0_top, y0_top, z_slope_top - eps])
                cube([w_top, len_top, eps]);
        }

        // Upper vertical flush section
        translate([x0_top, y0_top, z_slope_top - eps])
            cube([w_top, len_top, top_flat + eps]);
    }
}

module lid_detent_pocket() {
    pocket_w = detent_w + 1.0;
    pocket_len = detent_flat_len + 2 * detent_h + 0.2;
    translate([outer_x / 2 - pocket_w / 2, detent_y_center - pocket_len / 2, -0.02])
        cube([pocket_w, pocket_len, detent_pocket_depth + 0.02]);
}

module lid() {
    difference() {
        lid_body();

        if (enable_detent) {
            lid_detent_pocket();
        }

        // Centered top ventilation slots.
        for (i = [-2.5 : 1 : 2.5])
            translate([outer_x / 2 + i * 4.5, outer_y / 2, lid_t / 2])
                cube([2.0, inner_y - 16.0, lid_t + 0.2], center = true);

        // Recessed thumb grip ridges near the rear sliding edge.
        for (dy = [3.6, 5.6, 7.6])
            translate([outer_x / 2, outer_y - dy, lid_t - 0.45 / 2 + 0.01])
                cube([14.0, 0.9, 0.45 + 0.02], center = true);
    }
}

// ---------- Output selector ----------
if (part == "base") {
    base();
} else if (part == "lid") {
    lid();
} else if (part == "assembled") {
    base();
    color("SteelBlue", 0.85)
        translate([0, 0, base_h])
        lid();
} else {
    base();
    translate([outer_x + 6, 0, 0])
        lid();
}