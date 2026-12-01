# Smoker Pipe Cap

Parametric OpenSCAD geometry for a simple cap for a pipe with a 100 mm inner
diameter. The default assembly contains three separate solids for a dual-nozzle
multi-material print:

- one PETG cap body
- one upper TPU seal
- one lower TPU seal

## Design Goals

- provide a parametric fit for a 100 mm pipe inner diameter
- use an 8 mm nominal PETG side wall and 5 mm floor and flange
- provide two independently modeled TPU seals with spherical outer beads
- reinforce the inside of the floor with eight curved radial PETG ribs
- place rectangular TPU Beam Interlock inserts in rectangular PETG pockets
- keep the cap body and seals as separate top-level bodies for slicer material assignment

## Usage

1. Edit `smoker_pipe_cap.scad` as a text file; never control the OpenSCAD GUI directly.
2. Review and adjust the dimensions and printing tolerances in the parameter section.
3. Use the OpenSCAD command-line interface for previews and final rendering/export.
4. Leave `part = "assembly"` for the three-body preview and dual-material workflow.
5. Set `part` to `body`, `seal_upper`, or `seal_lower` to export an individual STL.
6. Set `part = "fit_coupon"` to export a compact radial fit test.

## 3D Printing Notes

The intended baseline is a Bambu Lab X2D with a 0.4 mm nozzle and 0.20 mm layer
height. Print the cap with its flat flange face on the build plate. The seals
remain in their functional positions around the PETG skirt for the dual-nozzle
assembly. The geometry is designed to be support-free in this orientation.
Eight 2.4 mm thick radial ribs rise 3 mm above the floor at the center and
14 mm at the wall, with a smooth parabolic profile. The maximum slope is about
27 degrees from horizontal for the default dimensions.
The rib thickness, count, heights, and joining overlaps are SCAD parameters.
The ribs reduce clearance inside the pipe: check the physical pipe and its
contents before printing. Inspect the rib roots, ramps, and material transitions
in the slicer layer preview. The design has not been physically load-tested.

TPU 90A is the recommended starting material for the seals. It provides more
compliance than TPU 95A while retaining better insertion stability than TPU
85A. Use the exact filament manufacturer's profile and dry the TPU according
to its spool documentation. Verify the printed seal before changing hardness;
the Shore grade alone does not validate sealing, temperature resistance, or
long-term compression recovery.

The PETG body uses a 0.40 mm radial insertion clearance from the 100 mm pipe ID.
The PETG side wall is nominally 8 mm thick, while the flange and floor are
5 mm thick. The nominal skirt inner diameter is 83.2 mm. These dimensions are
exposed as independent parameters in the SCAD file.
The exposed upper and lower flange rim and both edges of the skirt opening
have 0.8 mm chamfers at 45 degrees to the horizontal. The `edge_chamfer`
parameter controls both the radial and axial setback. The seal pockets and
curved rib profiles retain their functional shapes. Check the chamfered lip
and flange in the slicer preview and validate the printed fit.
The TPU seal beads have a nominal 100.8 mm outside diameter and therefore
provide 0.40 mm radial compression against the pipe. The outer TPU bead is
spherical in section with a 3.5 mm radius. Behind the bead, TPU transitions to
a 6 mm-high rectangular annular Beam Interlock insert with a nominal radial
depth of 2.0 mm, reduced by 1.5 mm from the previous revision.
The insert fits into a 6.4 mm-high rectangular pocket, leaving a 6.0 mm PETG
back wall and 0.20 mm axial clearance on each side. The previous insert was
10 mm high and the previous back wall was only 0.60 mm thick.
Only the spherical crown outside the skirt is retained; the embedded TPU
section is rectangular to match the reduced pocket without extra material
overlap around a complete circle. The outside bead contour is unchanged.
The pocket is open only toward the outside so that the spherical bead can seal
against the pipe. A 0.20 mm radial overlap at the pocket back is intentional
for the slicer's `Beam Interlock` method; confirm the resulting material map in
the slicer preview.

In the slicer, import or assign the three bodies as separate objects, assign
PETG to the cap and TPU to both seals, and enable the slicer's `Beam Interlock`
method for the overlapping seal/body regions. Confirm in the layer preview
that the rectangular TPU pocket inserts, spherical bead surfaces, the pocket
back wall, the underside of the flange, the open skirt end, and all material
changes are correctly generated.
Inspect the first print for insertion force, seal compression, and TPU
retention before relying on the cap in service.

If the slicer does not preserve separate bodies from the assembly preview,
export `body`, `seal_upper`, and `seal_lower` separately and load the three STL
files at their original coordinates. Do not use a boolean-unioned STL when
assigning PETG and TPU materials.

The fit coupon should be printed first when the pipe, filament, or printer is
not already calibrated. Adjust `pipe_clearance_radial`,
`seal_outer_diameter`, `seal_bead_radius`, `seal_beam_depth`, `seal_beam_height`, and
`pocket_interlock_overlap` only after checking the printed coupon. A successful
OpenSCAD render is not a physical fit, strength, or temperature validation.

## Status

The first cap geometry is implemented in `smoker_pipe_cap.scad`. Physical fit,
TPU/PETG interlock behavior, and long-term sealing performance still require
print validation.
