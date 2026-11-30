# Smoker Pipe Cap

Parametric OpenSCAD geometry for a simple cap for a pipe with a 100 mm inner
diameter. The default assembly contains three separate solids for a dual-nozzle
multi-material print:

- one PETG cap body
- one upper TPU seal
- one lower TPU seal

## Design Goals

- provide a parametric fit for a 100 mm pipe inner diameter
- use a 4 mm PETG cap wall, twice the assumed 2 mm reference wall
- provide two independently modeled TPU torus seals
- keep the cap body and seals as separate top-level bodies for slicer material assignment

## Usage

1. Open `smoker_pipe_cap.scad` in [OpenSCAD](https://openscad.org/).
2. Review and adjust the dimensions and printing tolerances in the parameter section.
3. Use **F5** for preview and **F6** for the final render.
4. Leave `part = "assembly"` for the three-body preview and dual-material workflow.
5. Set `part` to `body`, `seal_upper`, or `seal_lower` to export an individual STL.
6. Set `part = "fit_coupon"` to export a compact radial fit test.

## 3D Printing Notes

The intended baseline is a Bambu Lab X2D with a 0.4 mm nozzle and 0.20 mm layer
height. Print the cap with its flat flange face on the build plate. The seals
remain in their functional positions around the PETG skirt for the dual-nozzle
assembly. The geometry is designed to be support-free in this orientation.

The PETG body uses a 0.40 mm radial insertion clearance from the 100 mm pipe ID.
The TPU seals have a nominal 100.4 mm outside diameter and therefore require
compression against the pipe. These are starting values and must be calibrated
on the actual printer, materials, and nozzle combination.

In the slicer, import or assign the three bodies as separate objects, assign
PETG to the cap and TPU to both seals, and enable the slicer's interlock method
for the overlapping seal/body regions. Confirm in the layer preview that the
seal grooves, the underside of the flange, the open skirt end, and all material
changes are correctly generated. Inspect the first print for insertion force,
seal compression, and TPU retention before relying on the cap in service.

If the slicer does not preserve separate bodies from the assembly preview,
export `body`, `seal_upper`, and `seal_lower` separately and load the three STL
files at their original coordinates. Do not use a boolean-unioned STL when
assigning PETG and TPU materials.

The fit coupon should be printed first when the pipe, filament, or printer is
not already calibrated. Adjust `pipe_clearance_radial`,
`seal_radial_interference`, and `groove_depth` only after checking the printed
coupon. A successful OpenSCAD render is not a physical fit, strength, or
temperature validation.

## Status

The first cap geometry is implemented in `smoker_pipe_cap.scad`. Physical fit,
TPU/PETG interlock behavior, and long-term sealing performance still require
print validation.
