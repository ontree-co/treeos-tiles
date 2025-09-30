// Base tile with tree cutout
rows_input = 3;
cols_input = 3;

/* [Hidden] */
// Base tile dimensions
main_cube = [28.5, 28.5, 2.6];
hook_cube = [3.0, 1.0, 2.0];
tree_thickness = 0.4;

// Bounds for rows and columns
rows = max(1, min(rows_input, 7));
cols = max(1, min(cols_input, 3));

// Grid dimensions
grid_width = cols * main_cube[0];
grid_height = rows * main_cube[1];

// Bevel and notch parameters
inset_padding = 0.55;
hook_offset = 5.5;
inset_corner_depth = 0.3;

// Tree shape to subtract
module tree_shape() {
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

module tile_base() {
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

        // Cut out tree shape from top (which becomes bottom after rotation)
        translate([0, 0, main_cube[2] / 2 - tree_thickness / 2])
        linear_extrude(height = tree_thickness, center = true)
        tree_shape();
    }
}

module hook_with_clip(position, angle) {
    translate(position)
        translate([0.0, 0.0, -hook_cube[2] / 2])
        rotate([0, 0, angle]) {
                union() {
                    cube(hook_cube, center = true);
                    translate([-hook_cube[0] / 2, hook_cube[1] / 2, 0])
                        rotate([0, 90, 0])
                        linear_extrude(height = hook_cube[0])
                        polygon(points = [
                            [hook_cube[2] / 2, 0],
                            [0.5, 0],
                            [0.5, 0.5]
                        ]);
                }
        }
}

module add_hooks() {
    vertical_offset = -main_cube[2] / 2 + inset_corner_depth;
    hook_with_clip([grid_width / 2 - hook_offset, grid_height / 2 - hook_offset, vertical_offset], -45);
    hook_with_clip([-grid_width / 2 + hook_offset, grid_height / 2 - hook_offset, vertical_offset], 45);
    hook_with_clip([grid_width / 2 - hook_offset, -grid_height / 2 + hook_offset, vertical_offset], -135);
    hook_with_clip([-grid_width / 2 + hook_offset, -grid_height / 2 + hook_offset, vertical_offset], 135);
}

module constraint(position) {
    constraint_cube = [3.1, 0.7, 1.7];
    translate(position) {
    translate([0.0, 0.0, -constraint_cube[2] / 2]) {
            cube(constraint_cube, center = true);
            translate([0, -constraint_cube[1], 0])
                cube([constraint_cube[0] / 4, constraint_cube[1], constraint_cube[2]], center = true);
        }
    }
}

module add_constraints(rows, cols) {
    for (row = [0 : rows - 1]) {
        rotate([0, 0, 90]) {
            constraint([
                -grid_height / 2 + main_cube[1] * (row + 0.5),
                grid_width / 2 - inset_padding * 2,
                -main_cube[2] / 2
            ]);
        }
    }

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

module parametric_tile(rows, cols) {
    tile_base();
    add_hooks();
    add_constraints(rows, cols);
}

rotate([0, 180, 0])
parametric_tile(rows, cols);