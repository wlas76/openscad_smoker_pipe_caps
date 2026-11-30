# Smoker Pipe Caps

Parametric OpenSCAD models for 3D-printable caps for a thin-walled stainless
steel pipe mounted to a smoker.

## Project Scope

This project will contain three independent OpenSCAD files. Each file defines
a separate cap and will be designed, parameterized, and validated in its own
dedicated chat.

The exact filenames, dimensions, and variants will be added as the individual
designs are defined.

## Design Goals

- provide a precise fit for the thin-walled stainless steel pipe
- use parametric dimensions so pipe and printing tolerances can be adjusted easily
- provide geometry suitable for FDM 3D printing
- keep the three cap variants in separate `.scad` files

## Usage

1. Open the desired `.scad` file in [OpenSCAD](https://openscad.org/).
2. Review and adjust the dimensions and printing tolerances in the parameter section.
3. Render the model with **F6** and check fit and printability.
4. Export the model as an STL file and prepare it for 3D printing in the slicer.

## 3D Printing Notes

The final orientation, layer height, wall thickness, and material depend on the
specific cap variant and printer. Before printing the complete part, verify the
fit with a small test piece.

## Status

The project is under development. The three caps will be added step by step in
separate design chats.
