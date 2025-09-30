# TreeOS Framework Desktop Tiles

Custom 3D-printable tiles for the Framework Desktop modular computer case system, featuring the TreeOS logo.

## About

This repository contains OpenSCAD files and tooling to generate custom decorative tiles that fit into the Framework Desktop case. The tiles feature the TreeOS tree logo in a multi-color design suitable for multi-material 3D printing.

### Framework Desktop

The [Framework Desktop](https://frame.work/) is a modular desktop computer with customizable panels. These tiles are designed to fit into the standard tile grid system (28.5mm × 28.5mm per tile).

### TreeOS

TreeOS is represented by a minimalist tree logo design, printed in green on a grey tile base.

## Features

- **Parametric design**: Adjustable tile dimensions (1×1 up to 7×3)
- **Multi-color printing**: Separate color regions for multi-material printing
- **Framework compatible**: Includes mounting hooks and constraints
- **Print-ready**: Generates 3MF files with embedded color information

## Files

### OpenSCAD Files
- `tile-generator.scad` - Base parametric tile generator (single color)
- `tile-base-with-cutout.scad` - Multi-color base tile with logo cutout
- `tile-green-layer.scad` - Green tree logo layer
- `tile-white-layer.scad` - White background layer (optional)

### Scripts
- `stl_to_3mf.py` - Python script to combine STL files into multi-color 3MF
- `create_multicolor_3mf.py` - Alternative 3MF generator (legacy)

### Documentation
- `AGENTS.md` - Technical guide for multi-color 3D print generation
- `tree0.png` - TreeOS logo source image

## Usage

### Quick Start

Generate a 3×3 multi-color tile with the tree logo:

```bash
# Generate STL files
openscad -o tile-base.stl tile-base-with-cutout.scad
openscad -o tile-green-layer.stl tile-green-layer.scad

# Create multi-color 3MF
python3 stl_to_3mf.py
```

This creates `tile-3x3-tree-multicolor.3mf` ready for slicing.

### Customization

Edit the SCAD files to change:
- **Tile size**: Modify `rows_input` and `cols_input` (line 2-4 in each file)
- **Logo size**: Adjust circle diameter and tree dimensions in `tile-green-layer.scad`
- **Layer thickness**: Change `tree_thickness` variable (currently 0.4mm)

### Printing

1. Open the generated 3MF in your slicer (Bambu Studio, PrusaSlicer, OrcaSlicer, etc.)
2. Assign filament colors to each part:
   - Base Tile: Grey PLA
   - Green Tree: Green PLA
3. Slice and print with 0.2mm layer height

**Print settings:**
- Layer height: 0.2mm
- Infill: 20%+
- Supports: Not required
- Orientation: Print with logo side up (as oriented in 3MF)

## Technical Details

- **Tile dimensions**: 28.5mm × 28.5mm × 2.6mm (single tile)
- **Current configuration**: 3×3 grid (85.5mm × 85.5mm)
- **Logo thickness**: 0.4mm (2 layers at 0.2mm layer height)
- **File format**: 3MF with embedded material definitions

## Requirements

- OpenSCAD (for generating STL files)
- Python 3.x (for 3MF generation)
- Multi-material 3D printer or manual filament changes

## Contributing

This is a TreeOS project for creating custom Framework Desktop tiles. Feel free to:
- Create variants with different logos
- Optimize the design
- Add new color combinations
- Improve documentation

## License

This project is open source. The Framework Desktop tile specifications are based on the [Framework Desktop Tile Generator](https://www.printables.com/model/1050296-framework-desktop-tile-generator) by Framework.

## Links

- [Framework Desktop](https://frame.work/)
- [TreeOS](https://ontree.co)
- [Original Tile Generator](https://www.printables.com/model/1050296-framework-desktop-tile-generator)

---

Made with ❤️ for the Framework and TreeOS communities