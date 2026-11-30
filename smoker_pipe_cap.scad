// Parametric three-body cap for a pipe with a 100 mm inner diameter.
//
// The default assembly contains three independent solids:
//   1. PETG cap body
//   2. TPU upper seal
//   3. TPU lower seal
//
// Use the part selector to export individual bodies when the slicer requires
// one STL per material/object. The assembly selector is intended for a
// multi-material workflow with interlocking objects enabled in the slicer.

// ------------------------------
// Export and display configuration
// ------------------------------

part = "assembly"; // [assembly, body, seal_upper, seal_lower, fit_coupon]
$fn = 128;

// ------------------------------
// Functional dimensions (mm)
// ------------------------------

pipe_inner_diameter = 100.0;
pipe_clearance_radial = 0.40;

// The reference sketch is treated as having a 2 mm wall. This project uses
// twice that value for the PETG cap wall.
cap_wall = 4.0;
cap_floor_thickness = 4.0;
flange_diameter = 112.0;
flange_thickness = 4.0;
skirt_length = 30.0;

skirt_outer_diameter = pipe_inner_diameter - 2 * pipe_clearance_radial;
skirt_inner_diameter = skirt_outer_diameter - 2 * cap_wall;

// Circumferential seal reliefs in the PETG skirt.
groove_depth = 1.20;
groove_width = 5.60;
seal_upper_z = 12.0;
seal_lower_z = 25.0;

// TPU seals are dimensioned as torus bodies. Their nominal outside diameter
// is slightly larger than the pipe ID to provide radial compression.
seal_cross_section = 2.50;
seal_radial_interference = 0.20;
seal_outer_diameter = pipe_inner_diameter + 2 * seal_radial_interference;
seal_major_radius = seal_outer_diameter / 2 - seal_cross_section;

// Fit-coupon dimensions. The coupon is exported only when selected.
coupon_length = 12.0;

// ------------------------------
// Validation
// ------------------------------

assert(pipe_inner_diameter > 0, "Pipe inner diameter must be positive.");
assert(pipe_clearance_radial >= 0, "Pipe clearance must not be negative.");
assert(cap_wall >= 2 * 0.4, "The PETG wall should be at least two nozzle widths.");
assert(skirt_outer_diameter < pipe_inner_diameter,
       "The PETG skirt must be smaller than the pipe inner diameter.");
assert(skirt_inner_diameter > 0, "The PETG wall is too thick for the skirt.");
assert(groove_depth > 0 && groove_depth < cap_wall,
       "Groove depth must be smaller than the PETG wall.");
assert(groove_width > 2 * seal_cross_section,
       "Groove width must exceed the seal diameter in the axial direction.");
assert(seal_cross_section > 0, "Seal cross-section must be positive.");
assert(seal_outer_diameter > pipe_inner_diameter,
       "The seal must be larger than the pipe ID before compression.");
assert(seal_upper_z > seal_cross_section &&
       seal_lower_z > seal_upper_z + 2 * seal_cross_section &&
       seal_lower_z < skirt_length - seal_cross_section,
       "Seal positions must fit inside the skirt.");

// ------------------------------
// Reusable geometry
// ------------------------------

module torus(major_radius, minor_radius, z_position) {
    translate([0, 0, z_position])
        rotate_extrude(convexity = 10)
            translate([major_radius, 0, 0])
                circle(r = minor_radius);
}

module groove_cutter(z_position) {
    translate([0, 0, z_position - groove_width / 2])
        cylinder(
            h = groove_width,
            d = skirt_outer_diameter - 2 * groove_depth
        );
}

// ------------------------------
// The three printable bodies
// ------------------------------

module cap_body() {
    // A closed PETG floor and a hollow insertion skirt. The flange face at
    // z=0 is the recommended build-plate face.
    difference() {
        union() {
            cylinder(d = flange_diameter, h = flange_thickness);
            translate([0, 0, flange_thickness])
                cylinder(d = skirt_outer_diameter, h = skirt_length);
        }

        // The cavity is open at the far end of the skirt and leaves the
        // parameterized cap floor at the flange side.
        translate([0, 0, cap_floor_thickness])
            cylinder(
                d = skirt_inner_diameter,
                h = skirt_length + flange_thickness + 0.2
            );

        groove_cutter(seal_upper_z);
        groove_cutter(seal_lower_z);
    }
}

module seal_upper() {
    torus(seal_major_radius, seal_cross_section, seal_upper_z);
}

module seal_lower() {
    torus(seal_major_radius, seal_cross_section, seal_lower_z);
}

module fit_coupon() {
    // A quarter-ring section keeps the coupon compact while preserving the
    // actual radial fit relationship between the PETG skirt and TPU seal.
    intersection() {
        union() {
            difference() {
                cylinder(d = skirt_outer_diameter, h = coupon_length);
                cylinder(d = skirt_inner_diameter, h = coupon_length + 0.2);
            }
            torus(seal_major_radius, seal_cross_section, coupon_length / 2);
        }
        cube([skirt_outer_diameter / 2 + 1, skirt_outer_diameter / 2 + 1,
              coupon_length + 0.2]);
    }
}

// ------------------------------
// Export selector
// ------------------------------

if (part == "assembly") {
    // Keep these as separate top-level calls. They intentionally interlock
    // at the seal grooves and remain independently selectable in a slicer
    // that supports multi-material object assignment.
    color("lightgray") cap_body();
    color("orange") seal_upper();
    color("orange") seal_lower();
} else if (part == "body") {
    cap_body();
} else if (part == "seal_upper") {
    seal_upper();
} else if (part == "seal_lower") {
    seal_lower();
} else if (part == "fit_coupon") {
    fit_coupon();
} else {
    assert(false, "Unknown part selector.");
}
