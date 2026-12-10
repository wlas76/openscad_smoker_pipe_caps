// Parametric three-body cap for a pipe with a 101.8 mm inner diameter.
//
// The default assembly contains three independent solids:
//   1. PETG cap body
//   2. TPU upper seal
//   3. TPU lower seal
//
// Use the part selector to export individual bodies when the slicer requires
// one STL per material/object. The assembly selector is intended for a
// multi-material workflow with the slicer's Beam Interlock method enabled.

// ------------------------------
// Export and display configuration
// ------------------------------

part = "assembly"; // [assembly, body, seal_upper, seal_lower, fit_coupon]
render_main = true; // Set false by derived models that include this file.
$fn = 128;

// ------------------------------
// Functional dimensions (mm)
// ------------------------------

pipe_inner_diameter = 101.8;
pipe_clearance_radial = 0.40;

// Nominal PETG wall, floor, and flange thicknesses (mm).
cap_wall = 6.0;
cap_floor_thickness = 5.0;
flange_diameter = pipe_inner_diameter + 12.0;
flange_thickness = 5.0;
center_thickened_floor_diameter = 43.0;
center_thickened_floor_thickness = 8.0;
center_hole_diameter = 25.8;
skirt_length = 32.0;
edge_chamfer = 0.8; // Equal radial and axial setbacks: 45 degrees.

// Eight radial braces reinforce the 5 mm floor zone between the center ring
// and the skirt wall without covering the center hole.
rib_count = 8;
rib_thickness = 2.4;
rib_start_height = 3.0;
rib_wall_height = 14.0;
rib_profile_segments = 32;
rib_wall_overlap = 0.30;
rib_floor_overlap = 0.20;
rib_center_overlap = 0.30;

skirt_outer_diameter = pipe_inner_diameter - 2 * pipe_clearance_radial;
skirt_inner_diameter = skirt_outer_diameter - 2 * cap_wall;

seal_upper_z = 16.0;
seal_lower_z = 30.0;

// Each TPU seal consists of a continuous spherical bead and a rectangular
// annular Beam Interlock insert. The insert fits into a rectangular pocket in
// the PETG skirt; only the bead is intentionally exposed to the pipe.
seal_radial_interference = 0.4;
seal_outer_diameter = pipe_inner_diameter + 2 * seal_radial_interference;
// Approximate the marked pocket reduction: a shallow, shorter outer insert.
seal_beam_depth = 2.00; // Radial depth below the outside skirt surface.
seal_beam_height = 6.0;
seal_join_overlap = 0.02; // Boolean join between the insert and exposed crown.
pocket_inner_wall = cap_wall - seal_beam_depth;
pocket_axial_clearance = 0.20;
pocket_interlock_overlap = 0.20;
pocket_inner_radius = skirt_inner_diameter / 2 + pocket_inner_wall;
pocket_outer_radius = skirt_outer_diameter / 2 + pocket_interlock_overlap;
pocket_height = seal_beam_height + 2 * pocket_axial_clearance;
seal_beam_inner_radius = pocket_inner_radius - pocket_interlock_overlap;
seal_beam_outer_radius = skirt_outer_diameter / 2;
// Circular arc through the insert's outer corners and the specified maximum
// seal diameter. Arc height is the entire insert height in the axial direction.
seal_bead_sagitta = seal_outer_diameter / 2 - seal_beam_outer_radius;
seal_bead_radius = (pow(seal_beam_height / 2, 2) + pow(seal_bead_sagitta, 2)) / (2 * seal_bead_sagitta);
seal_bead_center_radius = seal_outer_diameter / 2 - seal_bead_radius;

// Fit-coupon dimensions. The coupon is exported only when selected.
coupon_length = 12.0;

// ------------------------------
// Validation
// ------------------------------

assert(pipe_inner_diameter > 0, "Pipe inner diameter must be positive.");
assert(pipe_clearance_radial >= 0, "Pipe clearance must not be negative.");
assert(cap_wall >= 2 * 0.4, "The PETG wall should be at least two nozzle widths.");
assert(cap_floor_thickness > 0 && flange_thickness > 0 &&
       cap_floor_thickness <= flange_thickness,
       "Floor and flange thicknesses must be positive, with the floor inside the flange.");
assert(center_thickened_floor_diameter > 0 &&
       center_thickened_floor_diameter < skirt_inner_diameter &&
       center_thickened_floor_thickness >= max(cap_floor_thickness, flange_thickness),
       "The thickened center must fit inside the skirt bore and be at least as thick as the floor.");
assert(center_hole_diameter > 0 && center_hole_diameter < center_thickened_floor_diameter,
       "The center hole must fit inside the thickened center.");
assert(rib_count >= 3 && rib_count == floor(rib_count),
       "Use at least three radial braces.");
assert(rib_thickness >= 0.8 && rib_thickness < skirt_inner_diameter / 2,
       "Brace thickness must be at least two nominal nozzle widths and fit the cavity.");
assert(rib_start_height > 0 && rib_wall_height >= rib_start_height &&
       rib_wall_height < skirt_length && rib_profile_segments >= 4 &&
       rib_profile_segments == floor(rib_profile_segments),
       "Brace heights and profile resolution must be valid.");
assert(rib_wall_overlap > 0 && rib_floor_overlap > 0 &&
       rib_center_overlap > 0 &&
       center_thickened_floor_diameter / 2 < skirt_inner_diameter / 2,
       "Brace overlaps and radial span must be valid.");
assert(skirt_outer_diameter < pipe_inner_diameter,
       "The PETG skirt must be smaller than the pipe inner diameter.");
assert(skirt_inner_diameter > 0, "The PETG wall is too thick for the skirt.");
assert(edge_chamfer > 0 && 2 * edge_chamfer < min(cap_wall, flange_thickness) &&
       flange_diameter / 2 - skirt_outer_diameter / 2 > edge_chamfer &&
       seal_lower_z + pocket_height / 2 <
           flange_thickness + skirt_length - edge_chamfer,
       "Chamfers must fit the wall and flange and clear the upper seal.");
assert(seal_bead_sagitta > 0 && seal_bead_sagitta < seal_beam_height / 2,
       "Seal crown protrusion must be positive and less than half the insert height.");
assert(seal_radial_interference > 0 && seal_outer_diameter > pipe_inner_diameter,
       "The seal must be larger than the pipe ID before compression.");
assert(pocket_inner_wall > 0 && pocket_inner_wall < cap_wall,
       "The pocket must leave a positive PETG back wall.");
assert(seal_beam_depth > pocket_interlock_overlap && seal_beam_depth < cap_wall,
       "The seal insert depth must leave a PETG back wall and room for overlap.");
assert(seal_beam_height > 0 && pocket_axial_clearance > 0 &&
       pocket_interlock_overlap >= 0,
       "Insert height and axial clearance must be positive; overlap must not be negative.");
assert(pocket_height > seal_beam_height,
       "The rectangular pocket needs positive axial clearance.");
assert(seal_beam_inner_radius >= skirt_inner_diameter / 2 &&
       seal_beam_outer_radius <= skirt_outer_diameter / 2,
       "The TPU insert must fit within the PETG wall boundaries.");
assert(seal_beam_outer_radius > seal_bead_center_radius - seal_bead_radius &&
       seal_beam_inner_radius < seal_bead_center_radius + seal_bead_radius,
       "The TPU beam must intersect the spherical bead.");
assert(seal_join_overlap > 0 && seal_join_overlap < seal_beam_depth &&
       abs(seal_beam_outer_radius - seal_join_overlap - seal_bead_center_radius) < seal_bead_radius,
       "The spherical crown must intersect the rectangular insert.");
assert(seal_upper_z > seal_beam_height / 2 &&
       seal_lower_z > seal_upper_z + seal_beam_height &&
       seal_lower_z < skirt_length + flange_thickness - seal_beam_height / 2,
       "Seal positions must fit inside the skirt.");
assert(seal_upper_z - pocket_height / 2 > max(flange_thickness, cap_floor_thickness) &&
       seal_lower_z - seal_upper_z > pocket_height &&
       seal_lower_z + pocket_height / 2 < skirt_length + flange_thickness,
       "Pockets must leave PETG shoulders above the floor, between seals, and at the rim.");

// ------------------------------
// Reusable geometry
// ------------------------------

// ------------------------------
// The three printable bodies
// ------------------------------

module cap_body() {
    // A closed PETG floor and a hollow insertion skirt. The flange face at
    // z=0 is the recommended build-plate face.
    union() {
        difference() {
            union() {
                cylinder(d = flange_diameter, h = flange_thickness);
                translate([0, 0, flange_thickness])
                    cylinder(d = skirt_outer_diameter, h = skirt_length);
            }

            // The cavity is open at the far end of the skirt and leaves the
            // parameterized 5 mm floor at the flange side.
            translate([0, 0, cap_floor_thickness])
                cylinder(
                    d = skirt_inner_diameter,
                    h = skirt_length + flange_thickness + 0.2
                );

            // Through-hole in the center of the lid floor.
            translate([0, 0, -0.1])
                cylinder(d = center_hole_diameter,
                         h = cap_floor_thickness + 0.2);

            seal_pocket(seal_upper_z);
            seal_pocket(seal_lower_z);
            exposed_edge_chamfers();
        }

        // Add the thicker central annulus while preserving the through-hole.
        translate([0, 0, flange_thickness])
            difference() {
                cylinder(d = center_thickened_floor_diameter,
                         h = center_thickened_floor_thickness - flange_thickness);
                cylinder(d = center_hole_diameter,
                         h = center_thickened_floor_thickness - flange_thickness + 0.2);
            }

        radial_floor_ribs();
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
            [[flange_r-edge_chamfer,0],[flange_r,edge_chamfer],[flange_r,0]],
            [[flange_r-edge_chamfer,flange_thickness],[flange_r,flange_thickness-edge_chamfer],[flange_r,flange_thickness]],
            [[outer_r-edge_chamfer,top_z],[outer_r,top_z-edge_chamfer],[outer_r,top_z]],
            [[inner_r+edge_chamfer,top_z],[inner_r,top_z-edge_chamfer],[inner_r,top_z]]
        ]) polygon(points = profile);
}

module radial_floor_ribs() {
    inner_radius = skirt_inner_diameter / 2;
    brace_start_radius = center_thickened_floor_diameter / 2 - rib_center_overlap;
    brace_end_radius = inner_radius + rib_wall_overlap;
    // The ribs start at the 5 mm floor and meet the top of the 8 mm center
    // ring with a 3 mm rise, then continue upward toward the skirt wall.
    intersection() {
        translate([0, 0, cap_floor_thickness - rib_floor_overlap])
            cylinder(r = brace_end_radius,
                     h = rib_wall_height + rib_floor_overlap);
        for (i = [0 : rib_count - 1])
            rotate([0, 0, i * 360 / rib_count])
                rotate([90, 0, 0])
                    linear_extrude(height = rib_thickness, center = true)
                        polygon(points = concat([
                            [brace_start_radius, cap_floor_thickness - rib_floor_overlap],
                            [brace_end_radius, cap_floor_thickness - rib_floor_overlap],
                            [brace_end_radius, cap_floor_thickness + rib_wall_height]
                        ], [for (j = [rib_profile_segments : -1 : 0])
                            [brace_start_radius +
                             (inner_radius - brace_start_radius) * j / rib_profile_segments,
                             cap_floor_thickness + rib_start_height +
                             (rib_wall_height - rib_start_height) *
                             pow(j / rib_profile_segments, 2)]
                        ]));
    }
}

module seal_pocket(z_position) {
    // A rectangular annular pocket is open only at the outer PETG surface.
    // Its inner back wall and its axial shoulders remain PETG.
    rotate_extrude(convexity = 10)
        translate([pocket_inner_radius, z_position - pocket_height / 2])
            square([
                pocket_outer_radius - pocket_inner_radius,
                pocket_height
            ]);
}

module spherical_seal_bead(z_position) {
    // Clip the circular arc to the full height of the rectangular insert.
    // The overlap below the skirt surface fuses the crown to the TPU insert.
    rotate_extrude(convexity = 10)
        intersection() {
            translate([seal_bead_center_radius, z_position])
                circle(r = seal_bead_radius);
            translate([seal_beam_outer_radius - seal_join_overlap, z_position - seal_beam_height / 2])
                square([seal_bead_sagitta + 2 * seal_join_overlap, seal_beam_height]);
        }
}

module seal_interlock_beam(z_position) {
    rotate_extrude(convexity = 10)
        translate([seal_beam_inner_radius, z_position - seal_beam_height / 2])
            square([
                seal_beam_outer_radius - seal_beam_inner_radius,
                seal_beam_height
            ]);
}

module seal_body(z_position) {
    // The bead is the only exposed TPU surface. The rectangular annular insert
    // occupies the PETG pocket and has a small controlled overlap for the
    // slicer's Beam Interlock geometry.
    union() {
        spherical_seal_bead(z_position);
        seal_interlock_beam(z_position);
    }
}

module seal_upper() {
    seal_body(seal_upper_z);
}

module seal_lower() {
    seal_body(seal_lower_z);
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
            seal_body(coupon_length / 2);
        }
        cube([skirt_outer_diameter / 2 + 1, skirt_outer_diameter / 2 + 1,
              coupon_length + 0.2]);
    }
}

// ------------------------------
// Export selector
// ------------------------------

if (render_main) {
if (part == "assembly") {
    // Keep these as separate top-level calls. They intentionally interlock
    // at the embedded seal cores and remain independently selectable in a slicer
    // that supports multi-material object assignment.
    color("lightgray") cap_body();
    color("black") seal_upper();
    color("black") seal_lower();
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
}
