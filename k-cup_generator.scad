/* [User Parameters */
allow_half_grid_x = true;
allow_half_grid_y = true;

x_cups = 2;
y_cups = 2;

/* OR */
x_gridfinity = 0;
y_gridfinity = 0;

/* NOTE: When both provided, k-cups wins */
/* [End User Parameters */


/* DO NOT CHANGE BELOW */

/* [Setup Parameters] */
$fa = 8;
$fs = 0.5;

/* [K-Cup Specs] */
kcup_diameter = 42;
kcup_top_diameter = 51;
kcup_depth = 35;
kcup_min_padding = 2;

/* [Gridfinity Specs] -> https://stu142.com/Gridfinity-Documentation/ */
gridfinity_inner = 36.3;
gridfinity_spacing_half = 2.85;
gridfinity_xy_total = gridfinity_inner + 2 * gridfinity_spacing_half;
gridfinity_height = 1.8 + 2.15 + 0.7;

/* [Calcs & Generate] */
total_x = 0;
total_y = 0;

if (x_cups != 0 && y_cups != 0)
{
    echo("Using k_cups values");
    
    generateByKCups(x_cups, y_cups, allow_half_grid_x, allow_half_grid_y);
}
else if (x_gridfinity != 0 && y_gridfinity != 0)
{
    echo("Using gridfinity values");
    
    generateByGrids(x_gridfinity, y_gridfinity);
}
else
{
    echo("Unable to determine what to generate based on inputs. Include x_cups and y_cups values or x_gridfinity and y_gridfinity values. If all are included, k_cups is assumed");
}

module generateByKCups(x, y, supportHalfGridX, supportHalfGridY)
{
    min_x = x * (kcup_top_diameter + kcup_min_padding/2);
    min_y = y * (kcup_top_diameter + kcup_min_padding/2);
    
    x_gridfinity = supportHalfGridX ? ceil(2 * min_x / gridfinity_xy_total)/2 : ceil(min_x / gridfinity_xy_total);
    y_gridfinity = supportHalfGridY ? ceil(2 * min_y / gridfinity_xy_total)/2 : ceil(min_y / gridfinity_xy_total);
    
    x_is_half = supportHalfGridX && x_gridfinity % 1 > 0;
    y_is_half = supportHalfGridY && y_gridfinity % 1 > 0;
    
    echo("x_cups=", x, "y_cups=", y);
    echo("x_gridfinity=", x_gridfinity, "y_gridfinity=", y_gridfinity);
    echo("Total size: ", getGridLength(x_gridfinity), getGridLength(y_gridfinity));
    
    /* Calculate even spacing: distribute space evenly between cup centers */
    total_x_space = getGridLength(x_gridfinity);
    kcup_x = (total_x_space) / (x);
    kcup_x_padding = (total_x_space - (x * kcup_top_diameter)) / (x*2);
    
    total_y_space = getGridLength(y_gridfinity);
    kcup_y = (total_y_space) / (y);
    kcup_y_padding = (total_y_space - (y * kcup_top_diameter)) / (y*2);
    
    union()
    {
        translate([0,0,gridfinity_height])
        difference()
        {
            /* Create the cube */
            roundedCube(
                x = getGridLength(x_gridfinity),
                y = getGridLength(y_gridfinity),
                z = kcup_depth + kcup_min_padding,
                r = 3);
            
            /* Remove the k-cups from the cube */
            kcups(x_gridfinity, y_gridfinity);
        }
        
        /* Add the gridfinity feet */
        baseplate(x_gridfinity, y_gridfinity);
    }
}

function getGridLength(grids) = grids * gridfinity_inner + grids * gridfinity_spacing_half * 2;

module generateByGrids(x, y)
{
    x_gridfinity = x;
    y_gridfinity = y;
    
    echo("x_gridfinity=", x_gridfinity, "y_gridfinity=", y_gridfinity);
    
    union()
    {
        translate([0,0,gridfinity_height])
            difference()
            {
                /* Create the cube */
                roundedCube(
                    x = getGridLength(x_gridfinity),
                    y = getGridLength(y_gridfinity),
                    z = kcup_depth + kcup_min_padding,
                    r = 3);
                
                /* Remove the k-cups from the cube */
                kcups(x_gridfinity, y_gridfinity);
            }
        
        /* Add the gridfinity feet */
        baseplate(x_gridfinity, y_gridfinity);
    }
}

module roundedCube(x, y, z, r)
{
    cube_corner_radius = 3;
    
    hull()
    {
        translate([r,r,0])
            cylinder(r=r,h=z);
        translate([x-r,r,0])
            cylinder(r=r,h=z);
        
        translate([r,y-r,0])
            cylinder(r=r,h=z);
        translate([x-r,y-r,0])
            cylinder(r=r,h=z);
    }
}

module kcups(x_gridfinity, y_gridfinity)
{
    /* Calculate even spacing: distribute space evenly between cup centers */
    total_x_space = getGridLength(x_gridfinity);
    num_kcup_x = floor(total_x_space / kcup_top_diameter);
    kcup_x = (total_x_space) / (num_kcup_x);
    kcup_x_padding = (total_x_space - (num_kcup_x * kcup_top_diameter)) / (num_kcup_x*2);
    
    total_y_space = getGridLength(y_gridfinity);
    num_kcup_y = floor(total_y_space / kcup_top_diameter);
    kcup_y = (total_y_space) / (num_kcup_y);
    kcup_y_padding = (total_y_space - (num_kcup_y * kcup_top_diameter)) / (num_kcup_y*2);
    
    for(x_i = [0:kcup_x-1])
    {
        for(y_i = [0:kcup_y-1])
        {
            x_kcups = kcup_top_diameter / 2 + kcup_x_padding + kcup_x * x_i;
            y_kcups = kcup_top_diameter / 2 + kcup_y_padding + kcup_y * y_i;
            
            translate([x_kcups, y_kcups, kcup_min_padding + gridfinity_height+0.1])
            {
                cylinder(
                    h = kcup_depth,
                    d = kcup_diameter,
                    center = false);
            }
        }
    }
}

module baseplate(x_gridfinity, y_gridfinity)
{
    x_is_half = x_gridfinity % 1 > 0;
    y_is_half = y_gridfinity % 1 > 0;
    
    for(x = [0:ceil(x_gridfinity)-1])
    {
        for(y = [0:ceil(y_gridfinity)-1])
        {
            if (x <= x_gridfinity-1
                && y <= y_gridfinity-1)
            {
                translate([x*gridfinity_xy_total,y*gridfinity_xy_total,0])
                    baseplate_1x1();
            }
                
            // Handle x half grids
            if (x_is_half && x >= floor(x_gridfinity)
                && !(y_is_half && y >= floor(y_gridfinity)))
            {
                echo("In x-half grid, x=", x, "x_loc=", ceil(x)*gridfinity_xy_total);
                translate([x*gridfinity_xy_total,y*gridfinity_xy_total,0])
                    baseplate_1x1(0.5, 1);
            }
            
            // Handle y half grids
            if (y_is_half && y >= floor(y_gridfinity)
                && !(x_is_half && x >= floor(x_gridfinity)))
            {
                echo("In y-half grid");
                translate([x*gridfinity_xy_total,y*gridfinity_xy_total,0])
                    baseplate_1x1(1, 0.5);
            }
            
            // Handle 1/2 x 1/2 corner grid
            if (x_is_half && x >= floor(x_gridfinity)
                && y_is_half && y >= floor(y_gridfinity))
            {
                echo("In xy-half grid");
                translate([x*gridfinity_xy_total,y*gridfinity_xy_total,0])
                    baseplate_1x1(0.5, 0.5);
            }
        }
    }
}

module baseplate_1x1(x_multiplier = 1, y_multiplier = 1)
{
    // https://stu142.com/Gridfinity-Documentation/
    xy_offset = 0.7+2.15;
    x = [0, 0.7, 0.7, xy_offset];
    z = [0, 0.7, 0.7+1.8, 0.7+1.8+2.15];
    
    x_multiplier_total = (x_multiplier*gridfinity_inner)+(x_multiplier % 1 > 0 && x_multiplier % 0.5 == 0 ? 0 : xy_offset);
    y_multiplier_total = (y_multiplier*gridfinity_inner)+(y_multiplier % 1 > 0 && y_multiplier % 0.5 == 0 ? 0 : xy_offset);
    
    points = [
        // Origin
        [-x[0]+xy_offset, -x[0]+xy_offset, z[0]],
        [-x[1]+xy_offset, -x[1]+xy_offset, z[1]],
        [-x[2]+xy_offset, -x[2]+xy_offset, z[2]],
        [-x[3]+xy_offset, -x[3]+xy_offset, z[3]],
        // X+
        [x[0]+x_multiplier_total, -x[0]+xy_offset, z[0]],
        [x[1]+x_multiplier_total, -x[1]+xy_offset, z[1]],
        [x[2]+x_multiplier_total, -x[2]+xy_offset, z[2]],
        [x[3]+x_multiplier_total, -x[3]+xy_offset, z[3]],
        // XY+
        [x[0]+x_multiplier_total, x[0]+y_multiplier_total, z[0]],
        [x[1]+x_multiplier_total, x[1]+y_multiplier_total, z[1]],
        [x[2]+x_multiplier_total, x[2]+y_multiplier_total, z[2]],
        [x[3]+x_multiplier_total, x[3]+y_multiplier_total, z[3]],
        // Y+
        [-x[0]+xy_offset, x[0]+y_multiplier_total, z[0]],
        [-x[1]+xy_offset, x[1]+y_multiplier_total, z[1]],
        [-x[2]+xy_offset, x[2]+y_multiplier_total, z[2]],
        [-x[3]+xy_offset, x[3]+y_multiplier_total, z[3]]
    ];
    
    faces = [
        [12,8,4,0,12], // Bottom
        [15,11,7,3,15], // Top
        // Origin -> X+
        [5,4,0,1,5], // Bottom wall
        [6,5,1,2,6], // Middle wall
        [7,6,2,3,7], // Top wall
        // X+ -> XY+
        [9,8,4,5,9], // Bottom wall
        [10,9,5,6,10], // Middle wall
        [11,10,6,7,11], // Top wall
        // XY+ -> Y+
        [13,12,8,9,13], // Bottom wall
        [14,13,9,10,14], // Middle wall
        [15,14,10,11,15], // Top wall
        // Y+ -> Origin
        [1,0,12,13,1], // Bottom wall
        [2,1,13,14,2], // Middle wall
        [3,2,14,15,3], // Top wall
    ];
    
    polyhedron(points, faces, 10);
}

module plotList(p,c) {
    for (j = p) {
        color(c) translate(j) sphere(r=1.2,$fn=30);
    }
}