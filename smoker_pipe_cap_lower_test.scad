// Full-circumference lower cap fit test, derived from the main model.
// Print the flange face on the build plate. Assign body to PETG and seal
// to TPU in the slicer; retain their original shared coordinates.
include <smoker_pipe_cap.scad>

render_main = false;
test_part = "assembly"; // [assembly, body, seal]
test_wall_fraction = 0.5;
test_floor_hole_diameter = 80.0;
test_cut_z = (seal_upper_z + seal_lower_z) / 2;
test_wall = cap_wall * test_wall_fraction;
test_inner_radius = skirt_outer_diameter / 2 - test_wall;
test_epsilon = 0.1;

assert(test_wall_fraction > 0 && test_wall_fraction <= 1,
       "Test wall fraction must be in (0, 1].");
assert(test_wall - seal_beam_depth >= 0.8,
       "Test pocket back wall must be at least two nominal nozzle widths.");
assert(test_cut_z > seal_upper_z + pocket_height / 2 &&
       test_cut_z < seal_lower_z - pocket_height / 2,
       "Cut plane must lie between the two seal pockets.");
assert(test_cut_z > flange_thickness && test_inner_radius > 0,
       "Test geometry must have a positive skirt and bore.");
assert(test_floor_hole_diameter > 0 && test_floor_hole_diameter < 2 * test_inner_radius,
       "The floor opening must leave a continuous floor ring inside the skirt.");

module lower_test_body() {
    // Reconstruct the lower body without radial ribs. The external dimensions,
    // lower pocket, flange and floor are inherited from the main model.
    difference() {
        union() {
            cylinder(d = flange_diameter, h = flange_thickness);
            translate([0, 0, flange_thickness])
                cylinder(d = skirt_outer_diameter,
                         h = test_cut_z - flange_thickness);
        }
        translate([0, 0, cap_floor_thickness])
            cylinder(r = test_inner_radius,
                     h = test_cut_z - cap_floor_thickness + test_epsilon);
        translate([0, 0, -test_epsilon])
            cylinder(d = test_floor_hole_diameter,
                     h = cap_floor_thickness + 2 * test_epsilon);
        seal_pocket(seal_upper_z);
        exposed_edge_chamfers();
    }
}

module lower_test_seal() {
    seal_upper();
}

if (test_part == "assembly") {
    color("lightgray") lower_test_body();
    color("black") lower_test_seal();
} else if (test_part == "body") {
    lower_test_body();
} else if (test_part == "seal") {
    lower_test_seal();
} else {
    assert(false, "Unknown test part selector.");
}
