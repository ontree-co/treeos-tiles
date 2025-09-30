// Desired number of rows (maximum of 7).
rows_input = 3;
// Desired number of columns (maximum of 3).
cols_input = 3;

/* [Hidden] */
// Base tile dimensions
main_cube = [28.5, 28.5, 2.6]; // Width, height, thickness of a single tile
hook_cube = [3.0, 1.0, 2.0];   // Dimensions of the notches

// Bounds for rows and columns
rows = max(1, min(rows_input, 7)); // Allow between 1 and 7 rows
cols = max(1, min(cols_input, 3)); // Allow between 1 and 3 columns

// Grid dimensions
grid_width = cols * main_cube[0];
grid_height = rows * main_cube[1];

// Bevel and notch parameters
inset_padding = 0.55;              // Size of the inset bevel
hook_offset = 5.5;               // Distance of notches from edges
inset_corner_depth = 0.3;         // The inset depth of the corners of the tile

// General module for rounding corners
module round_corners(obj, corner_radius, $fn = 32) {
    minkowski() {
        children();
        sphere(corner_radius, $fn = $fn); // Adds rounded corners
    }
}

// Module to add tree logo on top - simplified tree design
module add_tree_logo() {
    logo_height = 0.6; // Height of the embossed logo (green layer)
    base_height = 0.2; // White background layer height

    // White background circle
    color([1, 1, 1]) // White
    translate([0, 0, main_cube[2] / 2 + base_height / 2])
    linear_extrude(height = base_height, center = true)
    circle(d = 70, $fn = 100);

    // Green tree design
    color([0.0, 0.5, 0.0]) // Dark green
    translate([0, 0, main_cube[2] / 2 + base_height + logo_height / 2])
    linear_extrude(height = logo_height, center = true)
    union() {
        // Circle outline (ring)
        difference() {
            circle(d = 70, $fn = 100);
            circle(d = 64, $fn = 100);
        }

        // Tree trunk
        translate([0, -14, 0])
        square([5, 28], center = true);

        // Tree branches
        // Main vertical branch
        translate([0, 3, 0])
        square([5, 34], center = true);

        // Left branch
        rotate([0, 0, 45])
        translate([-8, 8, 0])
        square([5, 17], center = true);

        // Right branch
        rotate([0, 0, -45])
        translate([8, 8, 0])
        square([5, 17], center = true);
    }
}

// Module for the base of the grid tile
module tile_base() {
    // Base grid cube
    difference() {
        inset_cube = [main_cube[0] - inset_padding, main_cube[1] - inset_padding, main_cube[2]];

        union() {
            translate([inset_padding / 2, inset_padding / 2, 0])
            cube([cols * inset_cube[0], rows * inset_cube[1], inset_cube[2]], center = true);

            translate([-grid_width / 2 + inset_corner_depth / 2, -grid_height / 2 + inset_corner_depth / 2, inset_cube[2] / 2 - 1])
            cube([grid_width, grid_height, 1]);
        }
        
        hook_depth = 0.3;
        corner_cutout = [9, 9, inset_corner_depth];

        // Bottom left
        translate([-grid_width / 2, -grid_height / 2 , -inset_cube[2] / 2])
        cube(corner_cutout);
        
        // Bottom right
        translate([-grid_width / 2, grid_height / 2 - corner_cutout[1],  -inset_cube[2] / 2])
        cube(corner_cutout);
        
        // Top left
        translate([grid_width / 2 - corner_cutout[0], -grid_height / 2,  -inset_cube[2] / 2])
        cube(corner_cutout);
        
        // Top right
        translate([grid_width / 2 - corner_cutout[0], grid_height / 2 - corner_cutout[1], -inset_cube[2] / 2])
        cube(corner_cutout);
    }        
}

// Inset notches with angle and clip
module hook_with_clip(position, angle) {
    translate(position)
        translate([0.0, 0.0, -hook_cube[2] / 2])
        rotate([0, 0, angle]) { // Rotate the notch at a 45-degree angle
//            round_corners(corner_radius = 0.15) {
                union() {
                    // Base notch cube
                    cube(hook_cube, center = true);

                    // Triangular clip
                    translate([-hook_cube[0] / 2, hook_cube[1] / 2, 0]) // Position triangle at top of the notch
                        rotate([0, 90, 0])
                        linear_extrude(height = hook_cube[0])
                        polygon(points = [
                            [hook_cube[2] / 2, 0],  // Top of triangle
                            [0.5, 0],                  // Bottom-right of the triangle
                            [0.5, 0.5]                 // Bottom-left of the triangle
                        ]);
                }
//            }
        }
}

// Module to add corner notches with clips
module add_hooks() {
    vertical_offset = -main_cube[2] / 2 + inset_corner_depth;

    // Top-right corner
    hook_with_clip([grid_width / 2 - hook_offset, grid_height / 2 - hook_offset, vertical_offset], -45);

    // Top-left corner
    hook_with_clip([-grid_width / 2 + hook_offset, grid_height / 2 - hook_offset, vertical_offset], 45);

    // Bottom-right corner
    hook_with_clip([grid_width / 2 - hook_offset, -grid_height / 2 + hook_offset, vertical_offset], -135);

    // Bottom-left corner
    hook_with_clip([-grid_width / 2 + hook_offset, -grid_height / 2 + hook_offset, vertical_offset], 135);
}

// Module to create a T-shaped notch
module constraint(position) {
    constraint_cube = [3.1, 0.7, 1.7];
    translate(position) {
    translate([0.0, 0.0, -constraint_cube[2] / 2]) {
            // Base notch cube
            cube(constraint_cube, center = true);

            // Perpendicular cube for T-shape
            translate([0, -constraint_cube[1], 0])
                cube([constraint_cube[0] / 4, constraint_cube[1], constraint_cube[2]], center = true);
        }
    }
}

// Add notches to the edges of the grid
module add_constraints(rows, cols) {
    // Left edge
    for (row = [0 : rows - 1]) {
        rotate([0, 0, 90]) {
            constraint([
                -grid_height / 2 + main_cube[1] * (row + 0.5),
                grid_width / 2 - inset_padding * 2,
                -main_cube[2] / 2
            ]);
        }
    }

    // Right edge
    for (row = [0 : rows - 1]) {
        rotate([0, 0, -90]) {
            constraint([
                -grid_height / 2 + main_cube[1] * (row + 0.5),
                grid_width / 2 - inset_padding,
                -main_cube[2] / 2
            ]);
        }
    }
}

// Main parametric tile with bounds
module parametric_tile(rows, cols) {
    // Base of the grid with tree logo
    union() {
        tile_base();
        add_tree_logo();
    }

    // Add notches
    add_hooks();
    add_constraints(rows, cols);
}

rotate([0, 180, 0]) // Rotate for printing
parametric_tile(rows, cols); // Render the parametric tile
