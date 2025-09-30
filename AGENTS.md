# Multi-Color 3D Print Generation Guide

This document explains how to create multi-color 3D prints for Framework Desktop tiles using OpenSCAD and Python.

## Overview

The tile generator creates multi-color 3MF files suitable for multi-material 3D printing. The key challenge is creating flat, non-overlapping geometry where different colored parts fit together perfectly.

## Key Principles

### 1. Non-Overlapping Geometry
For multi-color printing, parts **cannot overlap**. Each colored region must be a separate, non-overlapping piece:
- The base tile must have cutouts where colored parts will go
- Colored parts must fit exactly into those cutouts
- Both parts share the same surface plane (perfectly flat)

### 2. Coordinate System and Rotation
The tile uses `rotate([0, 180, 0])` for printing orientation:
- Models are built with the print surface at the "top" in model space
- The rotation flips the model for printing
- All parts (base and colored layers) must use the **same rotation**
- Cutouts and colored parts must use the **same Z-coordinates** before rotation

### 3. Positioning for Flat Surfaces
To create a flat multi-color surface on the bottom of the tile:
```scad
main_cube = [28.5, 28.5, 2.6];
tree_thickness = 0.4;

// Cutout in base tile (top before rotation = bottom after)
translate([0, 0, main_cube[2] / 2 - tree_thickness / 2])
linear_extrude(height = tree_thickness, center = true)
tree_shape();

// Colored part that fills the cutout
rotate([0, 180, 0])  // Match the base tile rotation!
translate([0, 0, main_cube[2] / 2 - tree_thickness / 2])
linear_extrude(height = tree_thickness, center = true)
tree_shape();
```

## File Structure

### Separate SCAD Files
Create separate OpenSCAD files for each color:
- `tile-base-with-cutout.scad` - Base tile with cutouts for colored parts
- `tile-green-layer.scad` - Colored design layer
- Additional layers as needed

### STL Generation
Generate STL files from each SCAD file:
```bash
openscad -o tile-base.stl tile-base-with-cutout.scad
openscad -o tile-green-layer.stl tile-green-layer.scad
```

### 3MF Assembly
Use Python script to combine STLs into a single multi-color 3MF:
```python
parts = [
    ('tile-base.stl', 'Base Tile', 0),      # material_index 0 = grey
    ('tile-green-layer.stl', 'Green Tree', 2)  # material_index 2 = green
]
create_multicolor_3mf('output.3mf', parts)
```

## Common Issues and Solutions

### Issue: Parts are embossed/floating
**Solution**: Ensure parts share the exact same Z-coordinates and thickness:
```scad
// Both cutout and insert use the same position
translate([0, 0, main_cube[2] / 2 - tree_thickness / 2])
```

### Issue: Parts overlap
**Solution**:
1. Cut out the colored region from the base tile using `difference()`
2. Create the colored part with identical geometry
3. Verify both use the same positioning

### Issue: Design on wrong side of tile
**Solution**: Position cutouts at `main_cube[2] / 2` (top before rotation):
- Top surface in model space = bottom surface after `rotate([0, 180, 0])`
- This is the smooth side opposite from the hooks

### Issue: Colors not showing in slicer
**Solution**: Ensure 3MF has proper material definitions:
```python
basematerials = SubElement(resources, 'basematerials', {'id': '1'})
SubElement(basematerials, 'base', {
    'name': 'Grey PLA',
    'displaycolor': '#808080'
})
```

And each object references the material:
```python
obj = SubElement(resources, 'object', {
    'id': str(object_id),
    'type': 'model',
    'pid': '1',           # References basematerials id
    'pindex': str(material_idx)  # Index in basematerials
})
```

## Best Practices

1. **Keep layers thin**: 0.4mm works well for surface details
2. **Match coordinate systems**: All parts must use the same rotation and coordinate system
3. **Test geometry**: Use OpenSCAD's difference() to verify parts fit exactly
4. **Material assignment**: Use clear, descriptive material names (e.g., "Grey PLA", "Green PLA")
5. **File naming**: Use descriptive names that indicate color/purpose

## Files in This Project

- `tile-generator.scad` - Original single-color generator
- `tile-base-with-cutout.scad` - Multi-color base with tree cutout
- `tile-green-layer.scad` - Green tree design layer
- `stl_to_3mf.py` - Python script to combine STLs into 3MF
- `tile-3x3-tree-multicolor.3mf` - Final multi-color output

## Example: Adding a New Color Layer

1. Create new SCAD file with the design
2. Use same positioning as existing colored layers
3. Add cutout to base tile in corresponding position
4. Generate STL
5. Add to Python script's parts list with new material index
6. Regenerate 3MF

## Technical Details

### 3MF Structure
A multi-color 3MF is a ZIP file containing:
- `[Content_Types].xml` - MIME type definitions
- `_rels/.rels` - Relationships metadata
- `3D/3dmodel.model` - XML with geometry and materials

### Material Assignment
Materials are defined in the `<basematerials>` section and referenced by objects using `pid` (parent ID) and `pindex` (index).

### Coordinate System
- X/Y: Tile plane
- Z: Height (2.6mm total tile thickness)
- Origin: Center of tile
- Z=0: Tile center
- Z=+1.3: Top surface (before rotation)
- Z=-1.3: Bottom surface (before rotation)