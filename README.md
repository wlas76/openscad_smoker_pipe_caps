# Smoker Pipe Cap

Parametric OpenSCAD geometry for a simple cap for a pipe with a 101.8 mm inner
diameter. The default assembly contains three separate solids for a dual-nozzle
multi-material print:

- one PETG cap body
- one upper TPU seal
- one lower TPU seal

## Design Goals

- provide a parametric fit for a 101.8 mm pipe inner diameter
- use a 6 mm nominal PETG side wall and 5 mm floor and flange
- provide two independently modeled TPU seals with spherical outer beads
- reinforce the inside of the floor with eight curved radial PETG ribs
- place rectangular TPU Beam Interlock inserts in rectangular PETG pockets
- keep the cap body and seals as separate top-level bodies for slicer material assignment

## Usage

The existing `smoker_pipe_cap.3mf` and `smoker_pipe_cap_drawings.pdf` were
generated for the previous 100.0 mm pipe and must be regenerated before use.

1. Edit `smoker_pipe_cap.scad` as a text file; never control the OpenSCAD GUI directly.
2. Review and adjust the dimensions and printing tolerances in the parameter section.
3. Use the OpenSCAD command-line interface for previews and final rendering/export.
4. Leave `part = "assembly"` for the three-body preview and dual-material workflow.
5. Set `part` to `body`, `seal_upper`, or `seal_lower` to export an individual STL.
6. Set `part = "fit_coupon"` to export a compact radial fit test.

## 3D Printing Notes

### Lower-cap fit test

`smoker_pipe_cap_lower_test.scad` includes the main model and produces the
lower cap section, cut halfway between the seal centers. It contains the
lower TPU seal, the flange, a floor ring with an 80 mm central through-hole,
and no ribs. Its PETG wall is half the main
wall thickness (3 mm with the default parameters), so the pocket back wall is
only 1 mm before slicer interlocking. The outside fit and seal shape remain
the same as the main model, but the thinner back wall may flex differently.
The opening reduces print time, so this test cannot assess whether the cap seals
across the floor or retains pressure. The opening is controlled by
`test_floor_hole_diameter`.

Set `test_part` to `body` and `seal` to export the PETG and TPU meshes
individually without moving their coordinates. Import them as parts of one
object and assign their materials; configure `Use beam interlocking` and check
its layer preview. Place the flat flange face on the bed; intended orientation is
support-free, subject to slicer inspection of the pocket shoulder and seal
crown. Print a coupon before the complete cap, then check insertion force,
sealing contact, and TPU retention. Adjust `pipe_clearance_radial` and
`seal_radial_interference` in the main model based on the physical test.

`smoker_pipe_cap_lower_test.3mf` contains both parts in their shared position.
It does not include printer profiles or filament assignments: assign the body
to PETG and the seal to TPU in Bambu Studio before slicing.

### Full cap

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

The PETG body uses a 0.40 mm radial insertion clearance from the 101.8 mm pipe ID.
The PETG side wall is nominally 6 mm thick, while the flange and floor are
5 mm thick. The nominal skirt inner diameter is 89.0 mm. These dimensions are
exposed as independent parameters in the SCAD file.
The skirt is 32 mm long, making the overall height 37 mm. Measured from the
bottom of the flange, the lower and upper seal centers are at Z = 16 mm and
Z = 30 mm respectively.
The exposed upper and lower flange rim and both edges of the skirt opening
have 0.8 mm chamfers at 45 degrees to the horizontal. The `edge_chamfer`
parameter controls both the radial and axial setback. The seal pockets and
curved rib profiles retain their functional shapes. Check the chamfered lip
and flange in the slicer preview and validate the printed fit.
The TPU seal beads have a nominal 102.6 mm outside diameter and therefore
provide 0.40 mm radial compression against the pipe. The outer TPU bead is
a circular arc across the full 6.0 mm insert height, with a nominal radius of
6.025 mm and a 0.8 mm radial crown. Behind the bead, TPU transitions to
a 6 mm-high rectangular annular Beam Interlock insert with a nominal radial
depth of 2.0 mm, reduced by 1.5 mm from the previous revision.
The insert fits into a 6.4 mm-high rectangular pocket, leaving a 4.0 mm PETG
back wall and 0.20 mm axial clearance on each side. The previous insert was
10 mm high and the previous back wall was only 0.60 mm thick.
Only the spherical crown outside the skirt is retained; the embedded TPU
section is rectangular to match the reduced pocket without extra material
overlap around a complete circle. The crown meets the insert at its upper and
lower outside edges, while retaining the specified maximum seal diameter.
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
`seal_radial_interference`, `seal_beam_depth`, `seal_beam_height`, and
`pocket_interlock_overlap` only after checking the printed coupon. A successful
OpenSCAD render is not a physical fit, strength, or temperature validation.

## Status

The first cap geometry is implemented in `smoker_pipe_cap.scad`. Physical fit,
TPU/PETG interlock behavior, and long-term sealing performance still require
print validation.

## Third design: over-pipe single-material cap

`smoker_pipe_cap_over_pipe.scad` is a separate third design based on the latest
cap geometry. It mounts over a pipe with a 101.5 mm outside diameter rather
than inside the pipe. The default skirt inner diameter is 102.3 mm, using
0.40 mm radial clearance as a starting value. The wall, floor, center hole,
and thickened center annulus remain parametric; the TPU seals and all radial
floor braces are removed. The result is one PETG body for a single-material
print.

Set `part` to `cap` for the complete cap or `fit_coupon` for a compact
quarter-ring fit test. The complete cap is exported with the open skirt rim on
the build plate, as requested. In this orientation the cap floor spans the
large cavity and the flange projects outward at the top. They are unsupported
without slicer-generated support; inspect the layer preview and add suitable
support for the floor, flange and nut pocket while protecting fit surfaces.
The socket coupon is exported in its own orientation. Validate the 102.3 mm
starting bore on a coupon before printing the complete cap; adjust
`pipe_clearance_radial` for the actual pipe surface, printer, material, and
print orientation.

The cap also includes a raised hexagonal nut socket on the reinforced center.
The attached 32.00 mm measurement is interpreted as the nut's across-flats
dimension. The default socket uses 0.30 mm radial clearance per flat, an
inner across-flats dimension of 32.60 mm, and a 5.00 mm deep pocket whose
top is flush with the inner floor. The reinforced center diameter is 44.0 mm;
the material beneath the nut pocket around the through-hole is 3.6 mm thick.
The
socket is a full-surface circular boss across this area with a hexagonal nut
pocket, not a thin hexagonal outer contour. Set `part` to `nut_socket_coupon`
to print a quarter-section fit test before printing the complete cap. Confirm
that the metal nut seats fully, does not rotate unintentionally, and does not
crack or split the PETG wall; adjust `nut_socket_clearance` only after a
physical test with the actual nut and print profile.

Set `part` to `xz_section` to export a half-model XZ cut through the center
axis for inspection. The cut is a visual section only and is not intended as
a printable part.
