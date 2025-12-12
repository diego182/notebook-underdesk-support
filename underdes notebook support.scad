// ==========================================
// GENERAL SETTINGS
// ==========================================

// --- LAPTOP COUNT (NEW) ---
Laptop_Count    = 2;    // Change to 3, 4, 5... as many as you need!

// --- MAIN DIMENSIONS ---
Base_Width      = 50;   // Total width of the base (mm)
Depth           = 80;  // Total depth (mm)

// --- PARAMETRIC OFFSET ---
Top_Offset      = 10;    // The top block will be narrower by this amount (mm)

// --- STYLE ---
Front_Radius    = 3;    // Rounded front corners
Back_Radius     = 1;    // Flat back corners (set > 0 for rounded)

// --- INTERNAL DIMENSIONS ---
Side_Wall       = 7.5;  // Solid spine thickness (X axis)
Front_Back_Wall = 10;  // Solid column thickness (Y axis)
Shelf_Thickness = 5;    // Thickness of the dividers/shelves
Slot_Height     = 25;   // Height/Space for each laptop (Thickness of the device)

// --- TOP BLOCK ---
Top_Block_Height= 60;   // Height of the solid block above the slots

// --- MOUNTING HOLES ---
Hole_Pos_X      = 28;   // X position of the screw hole
Hole_Pos_Y      = 20;   // Y position of the screw hole (from edges)

// --- SCREWS ---
Tool_Diameter   = 14;   // Diameter for the screwdriver/tool access
Screw_Diameter  = 4.5;  // Diameter for the screw shank
Grip_Thickness  = 10;    // Solid layer thickness for the screw head to grip

$fn = 60; // Resolution for curves

// ==========================================
// AUTOMATIC CALCULATIONS
// ==========================================

// Base Structure Height: (Count * Slot) + ( (Count + 1) * Shelves )
// Ex: 2 Laptops = 2*16 + 3*5 = 32 + 15 = 47mm
H_Base_Structure = (Laptop_Count * Slot_Height) + ((Laptop_Count + 1) * Shelf_Thickness);

// Total Part Height
H_Total = H_Base_Structure + Top_Block_Height;

// Top Width (Narrower)
Top_Width = Base_Width - Top_Offset;

// Side Window (Cable Management)
Window_Start = Front_Back_Wall;
Window_Size  = Depth - (Front_Back_Wall * 2);

// ==========================================
// AUXILIARY MODULES
// ==========================================

module Custom_Block(width, depth, height) {
    hull() {
        // Left Side (X=0) -> Flat/Back
        translate([max(0.1, Back_Radius), max(0.1, Back_Radius), 0])
            Corner(Back_Radius, height);
        translate([max(0.1, Back_Radius), depth - max(0.1, Back_Radius), 0])
            Corner(Back_Radius, height);

        // Right Side (X=width) -> Rounded/Front
        translate([width - max(0.1, Front_Radius), max(0.1, Front_Radius), 0])
            Corner(Front_Radius, height);
        translate([width - max(0.1, Front_Radius), depth - max(0.1, Front_Radius), 0])
            Corner(Front_Radius, height);
    }
}

module Corner(r, h) {
    if (r > 0) cylinder(r=r, h=h);
    else translate([-0.05, -0.05, 0]) cube([0.1, 0.1, h]);
}

// ==========================================
// MAIN MODULE
// ==========================================

module Parametric_Multi_Stand() {
    
    difference() {
        union() {
            // 1. FULL BASE (Grows with the number of laptops)
            Custom_Block(Base_Width, Depth, H_Base_Structure);

            // 2. RECESSED TOP BLOCK (Always sits on top of the base structure)
            translate([0, 0, H_Base_Structure])
                Custom_Block(Top_Width, Depth, Top_Block_Height);
        }

        // LOOP TO GENERATE SLOTS AND WINDOWS
        // Iterates from 0 to (Laptop_Count - 1)
        for (i = [0 : Laptop_Count - 1]) {
            
            // Calculate Z position for current slot
            // Bottom shelf + (slot height + shelf) * index
            Z_Pos = Shelf_Thickness + (i * (Slot_Height + Shelf_Thickness));
            
            // 3. CUT FRONTAL SLOT (Laptop entry)
            translate([Side_Wall, -1, Z_Pos])
                cube([Base_Width + 1, Depth + 2, Slot_Height]);
            
            // 4. CUT SIDE WINDOW (Cable management / Airflow)
            // Cuts only at Z_Pos with Slot_Height, preserving the shelves
            translate([-1, Window_Start, Z_Pos])
                cube([Side_Wall + 2, Window_Size, Slot_Height]);
        }

        // 5. MOUNTING HOLES (Goes through everything)
        for (y = [Hole_Pos_Y, Depth - Hole_Pos_Y]) {
            // Wide Hole (Tool Access)
            translate([Hole_Pos_X, y, -1])
                cylinder(h = H_Total - Grip_Thickness + 1, r = Tool_Diameter/2);
            
            // Narrow Hole (Screw Shank)
            translate([Hole_Pos_X, y, H_Total - Grip_Thickness - 0.1])
                cylinder(h = Grip_Thickness + 2, r = Screw_Diameter/2);
        }
    }
}

// ==========================================
// RENDER
// ==========================================

// Rotated for printing orientation
rotate([0, -90, 0])
    Parametric_Multi_Stand();