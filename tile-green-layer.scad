// Green tree design layer - thin layer at the same bottom as tile
main_cube = [28.5, 28.5, 2.6];
tree_thickness = 0.4; // Thin visible layer

// Match the tile's rotation and position (top becomes bottom after rotation)
rotate([0, 180, 0])
translate([0, 0, main_cube[2] / 2 - tree_thickness / 2])
linear_extrude(height = tree_thickness, center = true)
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