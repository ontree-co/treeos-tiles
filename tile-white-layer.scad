// White background circle layer - same height as tile
main_cube = [28.5, 28.5, 2.6];

// Full tile height, same Z range as base
translate([0, 0, 0])
rotate([0, 180, 0])
linear_extrude(height = main_cube[2], center = true)
circle(d = 70, $fn = 100);