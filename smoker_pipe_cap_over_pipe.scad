// Parametric single-material over-pipe cap for a pipe with a 101.5 mm
// outside diameter.
//
// The cap slips over the outside of the pipe. It is intentionally a single
// printable PETG body: the previous TPU seals and radial floor braces are not
// part of this design.

// ------------------------------
// Export and display configuration
// ------------------------------

part = "cap"; // [cap, fit_coupon, taper_fit_coupon, nut_socket_coupon, nut_socket_full_coupon, xz_section]
render_main = true; // Set false by derived models that include this file.
$fn = 128;

// ------------------------------
// Functional dimensions (mm)
// ------------------------------

pipe_outer_diameter = 101.5;
pipe_clearance_radial = 0.40; // Starting value; validate on a printed coupon.
pipe_contact_fraction = 0.90; // Nominal contact measured from the open rim.

// Nominal PETG wall and reference floor dimensions (mm).
cap_wall = 6.0;
cap_floor_thickness = 5.0;
cone_vertical_thickness = 8.0; // Thickness measured parallel to the print axis.
flange_thickness = 5.0; // Construction datum; no outer flange is modeled.
body_overlap = 0.20; // Overlap between the cone and skirt to keep one body.
center_thickened_floor_diameter = 44.0;
center_thickened_floor_thickness = 3.6; // Material below the nut pocket.
center_hole_diameter = 25.8;

// Nut dimensions interpreted from the attached photograph. The 32.00 mm
// measurement is treated as the nut's across-flats dimension.
nut_across_flats = 32.0;
nut_socket_clearance = 0.225; // Clearance per flat; reduced after a loose fit test.
nut_socket_height = 5.0; // Pocket depth, ending flush with the inner cap floor.
nut_socket_inner_across_flats = nut_across_flats + 2 * nut_socket_clearance;
nut_socket_outer_diameter = center_thickened_floor_diameter;
skirt_length = 32.0;
edge_chamfer = 0.8; // Equal radial and axial setbacks: 45 degrees.
cone_angle = 50; // Degrees above horizontal in print orientation.

// Vertical grip beads grow directly from the build plate with the skirt.
grip_count = 16;
grip_diameter = 6.0;
grip_center_offset = 0.25; // Bead center outside the nominal skirt radius.
grip_cone_run = 10.0; // Radial distance traveled toward the center on the cone.
grip_tip_diameter = 0.4; // Small rounded end at the cone-side taper tip.

// The pipe enters the open skirt; there is no outward flange.
skirt_inner_diameter = pipe_outer_diameter + 2 * pipe_clearance_radial;
// Linear taper: nominal pipe contact occurs at the specified insertion fraction.
skirt_inner_top_diameter = pipe_outer_diameter -
    (skirt_inner_diameter - pipe_outer_diameter) *
    (1 - pipe_contact_fraction) / pipe_contact_fraction;
skirt_outer_diameter = skirt_inner_diameter + 2 * cap_wall;
cone_rise = (skirt_outer_diameter / 2 - center_thickened_floor_diameter / 2) * tan(cone_angle);

// Construction Z increases from the cone end (flange_thickness) toward the rim.
function skirt_bore_diameter(z) = skirt_inner_top_diameter +
    (skirt_inner_diameter - skirt_inner_top_diameter) *
    (z - flange_thickness) / skirt_length;

// Fit-coupon dimensions. The coupon is exported only when selected.
coupon_length = 12.0;

// ------------------------------
// Validation
// ------------------------------

assert(pipe_outer_diameter > 0, "Pipe outside diameter must be positive.");
assert(pipe_clearance_radial >= 0, "Pipe clearance must not be negative.");
assert(pipe_contact_fraction >= 0.8 && pipe_contact_fraction < 1,
       "Nominal contact must be within the upper fifth of the insertion depth.");
assert(skirt_inner_top_diameter > 0 && skirt_inner_top_diameter < pipe_outer_diameter,
       "The cone-end bore must be positive and smaller than the pipe outside diameter.");
assert(cap_wall >= 2 * 0.4, "The PETG wall should be at least two nozzle widths.");
assert(cap_floor_thickness > 0 && flange_thickness > 0 &&
       cap_floor_thickness <= flange_thickness,
       "Floor and flange thicknesses must be positive, with the floor inside the flange.");
assert(skirt_inner_diameter > pipe_outer_diameter,
       "The skirt must have positive clearance over the pipe outside diameter.");
assert(skirt_outer_diameter > skirt_inner_diameter,
       "The skirt wall must have positive thickness.");
assert(cone_vertical_thickness > cap_floor_thickness,
       "The cone must be thicker than the former floor starting value.");
assert(body_overlap > 0 && body_overlap < flange_thickness,
       "The flange-to-skirt overlap must be positive and smaller than the flange thickness.");
assert(center_thickened_floor_diameter > 0 &&
       center_thickened_floor_diameter < skirt_inner_diameter &&
       center_thickened_floor_thickness > 0 && nut_socket_height <= cap_floor_thickness,
       "The center must fit inside the skirt and the socket must fit within the floor.");
assert(center_hole_diameter > 0 &&
       center_hole_diameter < center_thickened_floor_diameter,
       "The center hole must fit inside the thickened center.");
assert(nut_across_flats > 0 && nut_socket_clearance >= 0,
       "The nut size must be positive and socket clearance must not be negative.");
assert(nut_socket_height == 5.0,
       "The nut socket height must remain exactly 5 mm.");
assert(nut_socket_inner_across_flats > nut_across_flats,
       "The nut socket must be larger than the measured nut across-flats dimension.");
assert(nut_socket_outer_diameter >= center_thickened_floor_diameter &&
       nut_socket_outer_diameter > nut_socket_inner_across_flats / cos(30),
       "The full-surface nut socket must fit the reinforced center and contain the nut pocket.");
assert(edge_chamfer > 0 && 2 * edge_chamfer < cap_wall,
       "Chamfers must fit the skirt wall.");
assert(skirt_length > 0 && skirt_length > edge_chamfer,
       "The skirt length must be positive and longer than the lip chamfer.");
assert(coupon_length > 0 && coupon_length <= skirt_length,
       "The fit coupon length must be positive and fit within the skirt.");
assert(cone_angle >= 45 && cone_angle < 90, "Cone angle must be at least 45 degrees and below 90 degrees from horizontal.");
assert(grip_count >= 3 && grip_count == floor(grip_count), "Grip count must be an integer of at least three.");
assert(grip_diameter >= 0.8 && grip_center_offset >= 0 &&
       grip_diameter / 2 - grip_center_offset > edge_chamfer &&
       grip_diameter / 2 - grip_center_offset < cap_wall,
       "Grip beads must join the chamfered lip without reaching the bore.");
assert(grip_cone_run > 0 &&
       grip_cone_run < (skirt_outer_diameter - center_thickened_floor_diameter) / 2 &&
       grip_tip_diameter > 0 && grip_tip_diameter < grip_diameter,
       "The grip taper must fit on the cone and have a smaller positive tip.");

// ------------------------------
// Printable geometry
// ------------------------------

module cap_body(include_grips = true) {
    // Construction coordinates: the open skirt points toward positive Z.
    union() {
        difference() {
            union() {
                translate([0, 0, flange_thickness - body_overlap])
                    cylinder(d = skirt_outer_diameter,
                             h = skirt_length + body_overlap);
                // Increase thickness toward the outer face, leaving the inner slope unchanged.
                rotate_extrude(convexity = 10)
                    polygon(points = [
                        [center_thickened_floor_diameter/2 - body_overlap, cap_floor_thickness - cone_rise],
                        [skirt_outer_diameter/2, cap_floor_thickness],
                        [skirt_outer_diameter/2, cap_floor_thickness - cone_vertical_thickness],
                        [center_thickened_floor_diameter/2 - body_overlap, cap_floor_thickness - cone_rise - cone_vertical_thickness]
                    ]);
                // Fill the complete skirt-to-cone junction without bridging
                // the pipe opening. The triangle lies within the skirt wall.
                rotate_extrude(convexity = 10)
                    polygon(points = [
                        [skirt_inner_diameter/2, cap_floor_thickness],
                        [skirt_outer_diameter/2, cap_floor_thickness],
                        [skirt_inner_diameter/2,
                         cap_floor_thickness - cap_wall * tan(cone_angle) - body_overlap]
                    ]);
                translate([0, 0, -cone_rise])
                    cylinder(d = center_thickened_floor_diameter, h = cap_floor_thickness + body_overlap);
            }

            // The cavity is open at the far end of the skirt and leaves the
            // parameterized floor at the flange side.
            // Start the cutter at the bottom of the overlap, not above it:
            // otherwise the solid skirt cylinder leaves a membrane in the bore.
            translate([0, 0, flange_thickness - body_overlap - 0.01])
                cylinder(
                    d1 = skirt_bore_diameter(flange_thickness - body_overlap - 0.01),
                    d2 = skirt_bore_diameter(flange_thickness + skirt_length + 0.1),
                    h = skirt_length + body_overlap + 0.11
                );

            // The nut pocket opens flush at the inner floor surface.
            translate([0, 0, cap_floor_thickness - nut_socket_height - cone_rise])
                hex_prism(nut_socket_inner_across_flats, nut_socket_height + 0.2);

            exposed_edge_chamfers();
        }

        // Add the thicker central annulus with its own through-hole. The
        // lower overlap makes the annulus part of the floor instead of a
        // separate body.
        translate([0, 0, cap_floor_thickness - nut_socket_height - center_thickened_floor_thickness - cone_rise])
            difference() {
                cylinder(
                    d = center_thickened_floor_diameter,
                    h = center_thickened_floor_thickness + 0.2
                );
                translate([0, 0, -0.1])
                    cylinder(d = center_hole_diameter,
                             h = center_thickened_floor_thickness + 0.4);
                // Preserve the full pocket depth within the joining overlap.
                translate([0, 0, center_thickened_floor_thickness])
                    hex_prism(nut_socket_inner_across_flats, 0.3);
            }

        if (include_grips) grip_beads();
    }
}

module grip_beads() {
    // Each bead starts on the build plate, continues to the outer cone bend,
    // then follows the outer cone slope and tapers toward the center.
    wall_r = skirt_outer_diameter / 2;
    bend_z = cap_floor_thickness - cone_vertical_thickness;
    rim_z = flange_thickness + skirt_length;
    cone_slope = cone_rise /
        (wall_r - (center_thickened_floor_diameter / 2 - body_overlap));
    for (i = [0 : grip_count - 1])
        rotate([0, 0, i * 360 / grip_count])
            union() {
                translate([wall_r + grip_center_offset, 0, bend_z])
                    cylinder(d = grip_diameter, h = rim_z - bend_z, $fn = 32);
                hull() {
                    translate([wall_r + grip_center_offset, 0, bend_z])
                        sphere(d = grip_diameter, $fn = 24);
                    translate([wall_r + grip_center_offset - grip_cone_run, 0,
                               bend_z - grip_cone_run * cone_slope])
                        sphere(d = grip_tip_diameter, $fn = 16);
                }
            }
}

module print_orientation() {
    // Put the open skirt rim on the build plate and the cap floor above it.
    translate([0, 0, flange_thickness + skirt_length])
        rotate([180, 0, 0]) children();
}

module xz_section() {
    // Keep the positive-Y half so the cut plane at Y=0 exposes the complete
    // center section through the pipe axis, reinforced center, and nut socket.
    intersection() {
        cap_body();
        translate([-200, 0, -100])
            cube([400, 200, 200]);
    }
}

module hex_prism(across_flats, height) {
    // For a regular hexagon, the circumcircle diameter is AF / cos(30 deg).
    cylinder(d = across_flats / cos(30), h = height, $fn = 6);
}

module exposed_edge_chamfers() {
    inner_r = skirt_inner_diameter / 2;
    outer_r = skirt_outer_diameter / 2;
    top_z = flange_thickness + skirt_length;

    // Triangular revolved cutters at both skirt lip edges.
    rotate_extrude(convexity = 10)
        for (profile = [
            [[outer_r - edge_chamfer, top_z],
             [outer_r, top_z - edge_chamfer],
             [outer_r, top_z]],
            [[inner_r + edge_chamfer, top_z],
             [inner_r, top_z - edge_chamfer],
             [inner_r, top_z]]
        ]) polygon(points = profile);
}

module fit_coupon() {
    // A quarter-ring section preserves the actual over-pipe radial fit while
    // keeping the coupon compact and easy to inspect.
    intersection() {
        difference() {
            cylinder(d = skirt_outer_diameter, h = coupon_length);
            translate([0, 0, -0.1])
                cylinder(d1 = skirt_bore_diameter(flange_thickness - 0.1),
                         d2 = skirt_bore_diameter(flange_thickness + coupon_length + 0.1),
                         h = coupon_length + 0.2);
        }
        cube([skirt_outer_diameter / 2 + 1,
              skirt_outer_diameter / 2 + 1,
              coupon_length + 0.2]);
    }
}

module taper_fit_coupon() {
    // Full ring reproducing the last 12 mm of insertion nearest the cone.
    difference() {
        cylinder(d = skirt_outer_diameter, h = coupon_length);
        translate([0, 0, -0.1])
            cylinder(d1 = skirt_bore_diameter(flange_thickness - 0.1),
                     d2 = skirt_bore_diameter(flange_thickness + coupon_length + 0.1),
                     h = coupon_length + 0.2);
    }
}

module nut_socket_coupon() {
    // A quarter section tests the nut pocket and its support surface without
    // requiring a complete cap or a full-size reinforced center.
    translate([0, 0, center_thickened_floor_thickness + cone_rise])
        intersection() {
            cap_body(include_grips = false);
            translate([0, 0, -center_thickened_floor_thickness - cone_rise - 0.1])
                cube([center_thickened_floor_diameter / 2 + 1,
                      center_thickened_floor_diameter / 2 + 1,
                      center_thickened_floor_thickness + cap_floor_thickness + 0.1]);
        }
}

module nut_socket_full_coupon() {
    // Extract the complete central feature from the source geometry. The
    // underside of the reinforced annulus is placed on the build plate.
    coupon_bottom = cap_floor_thickness - nut_socket_height -
                    center_thickened_floor_thickness - cone_rise;
    translate([0, 0, -coupon_bottom])
        intersection() {
            cap_body(include_grips = false);
            translate([0, 0, coupon_bottom - 0.1])
                cylinder(d = center_thickened_floor_diameter,
                         h = center_thickened_floor_thickness +
                             nut_socket_height + body_overlap + 0.2);
        }
}

// ------------------------------
// Export selector
// ------------------------------

if (render_main) {
    if (part == "cap") {
        print_orientation() cap_body();
    } else if (part == "fit_coupon") {
        fit_coupon();
    } else if (part == "taper_fit_coupon") {
        taper_fit_coupon();
    } else if (part == "nut_socket_coupon") {
        nut_socket_coupon();
    } else if (part == "nut_socket_full_coupon") {
        nut_socket_full_coupon();
    } else if (part == "xz_section") {
        print_orientation() xz_section();
    } else {
        assert(false, "Unknown part selector.");
    }
}
