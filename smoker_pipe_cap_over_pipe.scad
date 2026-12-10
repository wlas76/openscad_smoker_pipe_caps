// Parametric single-material over-pipe cap for a pipe with a 101.5 mm
// outside diameter.
//
// The cap slips over the outside of the pipe. It is intentionally a single
// printable PETG body: the previous TPU seals and radial floor braces are not
// part of this design.

// ------------------------------
// Export and display configuration
// ------------------------------

part = "cap"; // [cap, fit_coupon, nut_socket_coupon]
render_main = true; // Set false by derived models that include this file.
$fn = 128;

// ------------------------------
// Functional dimensions (mm)
// ------------------------------

pipe_outer_diameter = 101.5;
pipe_clearance_radial = 0.40; // Starting value; validate on a printed coupon.

// Nominal PETG wall, floor, and flange thicknesses (mm).
cap_wall = 6.0;
cap_floor_thickness = 5.0;
flange_thickness = 5.0;
flange_overhang_radial = 6.0;
body_overlap = 0.20; // Overlap between flange and skirt to keep one body.
center_thickened_floor_diameter = 41.0;
center_thickened_floor_thickness = 8.0;
center_floor_overlap = 0.20; // Overlap into the floor to keep one connected body.
center_hole_diameter = 25.8;

// Nut dimensions interpreted from the attached photograph. The 32.00 mm
// measurement is treated as the nut's across-flats dimension.
nut_across_flats = 32.0;
nut_socket_clearance = 0.30; // Radial starting clearance on each flat.
nut_socket_height = 5.0; // Exact height above the reinforced center surface.
nut_socket_base_overlap = 0.20; // Overlap into the reinforced center.
nut_socket_inner_across_flats = nut_across_flats + 2 * nut_socket_clearance;
nut_socket_outer_diameter = center_thickened_floor_diameter;
skirt_length = 32.0;
edge_chamfer = 0.8; // Equal radial and axial setbacks: 45 degrees.

// The pipe enters the open skirt. The flange diameter is derived from the
// skirt so that the flange always remains wider than the over-pipe wall.
skirt_inner_diameter = pipe_outer_diameter + 2 * pipe_clearance_radial;
skirt_outer_diameter = skirt_inner_diameter + 2 * cap_wall;
flange_diameter = skirt_outer_diameter + 2 * flange_overhang_radial;

// Fit-coupon dimensions. The coupon is exported only when selected.
coupon_length = 12.0;

// ------------------------------
// Validation
// ------------------------------

assert(pipe_outer_diameter > 0, "Pipe outside diameter must be positive.");
assert(pipe_clearance_radial >= 0, "Pipe clearance must not be negative.");
assert(cap_wall >= 2 * 0.4, "The PETG wall should be at least two nozzle widths.");
assert(cap_floor_thickness > 0 && flange_thickness > 0 &&
       cap_floor_thickness <= flange_thickness,
       "Floor and flange thicknesses must be positive, with the floor inside the flange.");
assert(skirt_inner_diameter > pipe_outer_diameter,
       "The skirt must have positive clearance over the pipe outside diameter.");
assert(skirt_outer_diameter > skirt_inner_diameter,
       "The skirt wall must have positive thickness.");
assert(flange_diameter > skirt_outer_diameter,
       "The flange must extend beyond the skirt outer diameter.");
assert(body_overlap > 0 && body_overlap < flange_thickness,
       "The flange-to-skirt overlap must be positive and smaller than the flange thickness.");
assert(center_thickened_floor_diameter > 0 &&
       center_thickened_floor_diameter < skirt_inner_diameter &&
       center_thickened_floor_thickness >= max(cap_floor_thickness, flange_thickness),
       "The thickened center must fit inside the skirt bore and be at least as thick as the floor.");
assert(center_floor_overlap > 0 && center_floor_overlap < cap_floor_thickness,
       "The center-floor overlap must be positive and smaller than the floor thickness.");
assert(center_hole_diameter > 0 &&
       center_hole_diameter < center_thickened_floor_diameter,
       "The center hole must fit inside the thickened center.");
assert(nut_across_flats > 0 && nut_socket_clearance >= 0,
       "The nut size must be positive and socket clearance must not be negative.");
assert(nut_socket_height == 5.0,
       "The nut socket height must remain exactly 5 mm.");
assert(nut_socket_base_overlap > 0 && nut_socket_base_overlap < center_thickened_floor_thickness,
       "The nut socket base overlap must be positive and smaller than the reinforced center height.");
assert(nut_socket_inner_across_flats > nut_across_flats,
       "The nut socket must be larger than the measured nut across-flats dimension.");
assert(nut_socket_outer_diameter >= center_thickened_floor_diameter &&
       nut_socket_outer_diameter > nut_socket_inner_across_flats / cos(30),
       "The full-surface nut socket must fit the reinforced center and contain the nut pocket.");
assert(edge_chamfer > 0 &&
       2 * edge_chamfer < min(cap_wall, flange_thickness) &&
       flange_diameter / 2 - skirt_outer_diameter / 2 > edge_chamfer,
       "Chamfers must fit the wall and flange.");
assert(skirt_length > 0 && skirt_length > edge_chamfer,
       "The skirt length must be positive and longer than the lip chamfer.");
assert(coupon_length > 0 && coupon_length <= skirt_length,
       "The fit coupon length must be positive and fit within the skirt.");

// ------------------------------
// Printable geometry
// ------------------------------

module cap_body() {
    // The closed flange face is the recommended build-plate face. In use,
    // turn the printed part over so the open skirt faces the pipe.
    union() {
        difference() {
            union() {
                cylinder(d = flange_diameter, h = flange_thickness);
                translate([0, 0, flange_thickness - body_overlap])
                    cylinder(d = skirt_outer_diameter,
                             h = skirt_length + body_overlap);
            }

            // The cavity is open at the far end of the skirt and leaves the
            // parameterized floor at the flange side.
            translate([0, 0, cap_floor_thickness])
                cylinder(
                    d = skirt_inner_diameter,
                    h = skirt_length + flange_thickness + 0.2
                );

            // Through-hole in the center of the lid floor.
            translate([0, 0, -0.1])
                cylinder(d = center_hole_diameter,
                         h = cap_floor_thickness + 0.2);

            exposed_edge_chamfers();
        }

        // Add the thicker central annulus with its own through-hole. The
        // lower overlap makes the annulus part of the floor instead of a
        // separate body.
        translate([0, 0, cap_floor_thickness - center_floor_overlap])
            difference() {
                cylinder(
                    d = center_thickened_floor_diameter,
                    h = center_thickened_floor_thickness -
                        cap_floor_thickness + center_floor_overlap
                );
                cylinder(
                    d = center_hole_diameter,
                    h = center_thickened_floor_thickness -
                        cap_floor_thickness + center_floor_overlap + 0.2
                );
            }

        nut_socket();
    }
}

module hex_prism(across_flats, height) {
    // For a regular hexagon, the circumcircle diameter is AF / cos(30 deg).
    cylinder(d = across_flats / cos(30), h = height, $fn = 6);
}

module nut_socket() {
    // The socket is a solid circular boss with a hexagonal nut pocket rather
    // than a thin hexagonal outline. Its top is exactly 5 mm above the top of
    // the reinforced center. The small lower overlap prevents a coplanar seam.
    socket_base_z = center_thickened_floor_thickness - nut_socket_base_overlap;
    difference() {
        translate([0, 0, socket_base_z])
            cylinder(d = nut_socket_outer_diameter,
                     h = nut_socket_height + nut_socket_base_overlap);
        translate([0, 0, socket_base_z - 0.1])
            hex_prism(nut_socket_inner_across_flats,
                      nut_socket_height + nut_socket_base_overlap + 0.2);
    }
}

module exposed_edge_chamfers() {
    flange_r = flange_diameter / 2;
    inner_r = skirt_inner_diameter / 2;
    outer_r = skirt_outer_diameter / 2;
    top_z = flange_thickness + skirt_length;

    // Triangular revolved cutters at the flange rim and both skirt lip edges.
    rotate_extrude(convexity = 10)
        for (profile = [
            [[flange_r - edge_chamfer, 0],
             [flange_r, edge_chamfer],
             [flange_r, 0]],
            [[flange_r - edge_chamfer, flange_thickness],
             [flange_r, flange_thickness - edge_chamfer],
             [flange_r, flange_thickness]],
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
            cylinder(d = skirt_inner_diameter, h = coupon_length + 0.2);
        }
        cube([skirt_outer_diameter / 2 + 1,
              skirt_outer_diameter / 2 + 1,
              coupon_length + 0.2]);
    }
}

module nut_socket_coupon() {
    // A quarter section tests the nut pocket and its support surface without
    // requiring a complete cap or a full-size reinforced center.
    intersection() {
        union() {
            difference() {
                cylinder(d = center_thickened_floor_diameter,
                         h = center_thickened_floor_thickness);
                cylinder(d = center_hole_diameter,
                         h = center_thickened_floor_thickness + 0.2);
            }
            nut_socket();
        }
        cube([center_thickened_floor_diameter / 2 + 1,
              center_thickened_floor_diameter / 2 + 1,
              center_thickened_floor_thickness + nut_socket_height + 0.2]);
    }
}

// ------------------------------
// Export selector
// ------------------------------

if (render_main) {
    if (part == "cap") {
        cap_body();
    } else if (part == "fit_coupon") {
        fit_coupon();
    } else if (part == "nut_socket_coupon") {
        nut_socket_coupon();
    } else {
        assert(false, "Unknown part selector.");
    }
}
