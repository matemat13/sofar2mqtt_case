$fn = 50;

// PCB parameters

pcb_width = 100;
pcb_height = 50;
pcb_thickness = 1.57;
pcb_legs_thickness = 5.0;
pcb_total_thickness = pcb_thickness + pcb_legs_thickness;

// ESP parameters

esp_width = 62.7;
esp_height = 27.3;
esp_thickness = 1.57;
esp_total_thickness = 4.5;
esp_offset_x = 7.6; // offset from the roght edge of the PCB to the right edge of the ESP
esp_offset_y = -10.9; // offset from the top edge of the PCB to the top edge of the ESP
esp_offset_z = 10.7; // offset from the top of the PCB to the bottom of the ESP

usb_width = 5.6;
usb_height = 7.8;
usb_thickness = 3;
usb_offset_x = -1.0;
usb_offset_y = 0;
usb_offset_z = 4.3-esp_thickness-usb_thickness;

disp_width = 26.7;
disp_height = 15.5;
disp_thickness = 1.7;
disp_offset_x = -8.9;
disp_offset_y = -4;
disp_offset_z = 0;

chip_width = 15;
chip_height = 12;
chip_thickness = 3.2;
chip_offset_x = 7.8;
chip_offset_y = -8;
chip_offset_z = 0;

// RS485 module parameters

rs485_width = 14.7;
rs485_height = 44.2;
rs485_thickness = 1.57;
rs485_offset_x = 2.0; // offset from the left edge of the PCB to the right edge of the module
rs485_offset_y = -3.3; // offset from the top edge of the PCB to the top edge of the module
rs485_offset_z = 3.2; // offset from the top of the PCB to the bottom of the module

conn_width = 10.0;
conn_height = 7.7;
conn_thickness = 10.1;
conn_offset_x = -1.5;
conn_offset_y = -5.9;
conn_offset_z = 0;

// case parameters

total_width = pcb_width + esp_offset_x + rs485_offset_x;
total_height = pcb_height;
total_thickness = pcb_thickness+pcb_legs_thickness+esp_offset_z+esp_total_thickness;

wall_thickness = 1.2;
outer_radius = 2.0;
inner_tolerance = 2.0;
inner_radius = outer_radius-wall_thickness;

inner_width = total_width + 2*inner_tolerance;
inner_height = total_height + 2*inner_tolerance;
inner_thickness = total_thickness;

outer_width = inner_width + 2*wall_thickness;
outer_height = inner_height + 2*wall_thickness;
outer_thickness = inner_thickness + 2*wall_thickness;

bracket_height = 10;
bracket_overlap = 0.5;
stump_radius = 10;

usb_male_width = 20;
usb_male_height = 13;
usb_male_thickness = 10;

wires_cut_width = 6.5;
wires_cut_height = 30;
wires_cut_thickness = 4.0;
wires_cut_radius = 1.5;

module insides()
{

  translate([0, 0, -pcb_thickness/2])
  {
    // the PCB board
    cube([pcb_width, pcb_height, pcb_thickness], center=true);
    // legs beneath
    color("gray")
    translate([0, 0, -pcb_thickness/2-pcb_legs_thickness/2])
    cube([pcb_width, pcb_height, pcb_legs_thickness], center=true);
  }

  translate([pcb_width/2 - esp_width/2 + esp_offset_x, pcb_height/2 - esp_height/2 + esp_offset_y, esp_thickness/2 + esp_offset_z])
  {
    // the ESP board (without components)
    color("black")
    cube([esp_width, esp_height, esp_thickness], center=true);

    // the USB connector on the ESP
    color("gray")
    translate([esp_width/2 - usb_width/2 + usb_offset_x, usb_offset_y, usb_thickness/2+esp_thickness/2 + usb_offset_z])
    cube([usb_width, usb_height, usb_thickness], center=true);

    // the OLED display on the ESP
    color("blue")
    translate([esp_width/2 - disp_width/2 + disp_offset_x, esp_height/2 - disp_height/2 + disp_offset_y, disp_thickness/2+esp_thickness/2 + disp_offset_z])
    cube([disp_width, disp_height, disp_thickness], center=true);

    // the metal chip on the ESP
    color("gray")
    translate([-esp_width/2 + chip_width/2 + chip_offset_x, esp_height/2 - chip_height/2 + chip_offset_y, chip_thickness/2+esp_thickness/2 + chip_offset_z])
    cube([chip_width, chip_height, chip_thickness], center=true);
  }

  translate([-pcb_width/2 + rs485_width/2 - rs485_offset_x, pcb_height/2 - rs485_height/2 + rs485_offset_y, rs485_thickness/2 + rs485_offset_z])
  {
    // the RS485 module board (without components)
    color("blue")
    cube([rs485_width, rs485_height, rs485_thickness], center=true);

    // the conn connector on the ESP
    color("green")
    translate([rs485_width/2 - conn_width/2 + conn_offset_x, rs485_height/2 - conn_height/2 + conn_offset_y, conn_thickness/2+rs485_thickness/2 + conn_offset_z])
    cube([conn_width, conn_height, conn_thickness], center=true);
  }
}

module case_body()
{
  translate([esp_offset_x/2-rs485_offset_x/2, 0, -pcb_total_thickness-wall_thickness])
  {
    difference()
    {
      // case outer wall
      linear_extrude(outer_thickness)
      offset(r = outer_radius)
      offset(delta = -outer_radius)
      square([outer_width, outer_height], center=true);

      // case inner wall
      translate([0, 0, outer_thickness-inner_thickness])
      linear_extrude(outer_thickness)
      offset(r = inner_radius)
      offset(delta = -inner_radius)
      square([inner_width, inner_height], center=true);
    }

    // brackets to hold the PCB in

    // the left bracket
    translate([-inner_width/2, 0, wall_thickness])
    rotate([90, 0, 0])
    linear_extrude(bracket_height, center=true)
    polygon([
        [0, 0],
        [0, pcb_total_thickness+inner_tolerance],
        [inner_tolerance + rs485_offset_x, pcb_total_thickness+inner_tolerance],
        [inner_tolerance + rs485_offset_x + bracket_overlap, pcb_total_thickness],
        [inner_tolerance + rs485_offset_x, pcb_total_thickness],
        [rs485_offset_x, 0],
      ]);

    // the right bracket
    translate([inner_width/2, 0, wall_thickness])
    rotate([0, 0, 180])
    rotate([90, 0, 0])
    linear_extrude(bracket_height, center=true)
    polygon([
        [0, 0],
        [0, pcb_total_thickness+inner_tolerance],
        [inner_tolerance + esp_offset_x, pcb_total_thickness+inner_tolerance],
        [inner_tolerance + esp_offset_x + bracket_overlap, pcb_total_thickness],
        [inner_tolerance + esp_offset_x, pcb_total_thickness],
        [esp_offset_x, 0],
      ]);

    // the center stump
    translate([0, 0, wall_thickness])
    cylinder(h = pcb_legs_thickness, r = stump_radius);
  }
}

module case()
{
  color("red", 1.0)
  difference()
  {
    case_body();

    // USB male connector cutout
    translate([usb_male_width, 0, -usb_male_thickness/2+usb_thickness/2])
    translate([pcb_width/2 - esp_width/2 + esp_offset_x, pcb_height/2 - esp_height/2 + esp_offset_y, esp_thickness/2 + esp_offset_z])
    translate([esp_width/2 - usb_male_width/2 + usb_offset_x, usb_offset_y, usb_male_thickness/2+esp_thickness/2 + usb_offset_z])
    cube([usb_male_width, usb_male_height, usb_male_thickness], center=true);

    // RS485 connector cutout
    translate([-pcb_width/2 + rs485_width/2 - rs485_offset_x, pcb_height/2 - rs485_height/2 + rs485_offset_y, rs485_thickness/2 + rs485_offset_z])
    translate([rs485_width/2 - conn_width/2 + conn_offset_x, rs485_height/2 - conn_height/2 + conn_offset_y, rs485_thickness/2 + conn_offset_z])
    translate([0, 0, wires_cut_thickness/2])
    rotate([-90, 0, 0])
    linear_extrude(wires_cut_height)
    offset(r = wires_cut_radius)
    offset(delta = -wires_cut_radius)
    square([wires_cut_width, wires_cut_thickness], center=true);
  }
}

module case_top()
{
  color("green", 1.0)
  difference()
  {
    translate([esp_offset_x/2-rs485_offset_x/2, 0, -pcb_total_thickness-wall_thickness+outer_thickness])
    union()
    {
      // case outer wall
      linear_extrude(wall_thickness)
      offset(r = outer_radius)
      offset(delta = -outer_radius)
      square([outer_width, outer_height], center=true);

      // case inner wall
      translate([0, 0, -wall_thickness])
      linear_extrude(wall_thickness)
      offset(r = inner_radius)
      offset(delta = -inner_radius)
      square([inner_width, inner_height], center=true);
    }


    // stuff on the ESP board
    translate([pcb_width/2 - esp_width/2 + esp_offset_x, pcb_height/2 - esp_height/2 + esp_offset_y, esp_thickness/2 + esp_offset_z])
    {
      // USB male connector cutout
      translate([usb_male_width, 0, -usb_male_thickness/2+usb_thickness/2])
      translate([esp_width/2 - usb_male_width/2 + usb_offset_x, usb_offset_y, usb_male_thickness/2+esp_thickness/2 + usb_offset_z])
      cube([usb_male_width, usb_male_height, usb_male_thickness], center=true);

      // the OLED display on the ESP
      color("blue")
      translate([esp_width/2 - disp_width/2 + disp_offset_x, esp_height/2 - disp_height/2 + disp_offset_y, disp_thickness/2+esp_thickness/2 + disp_offset_z])
      cube([disp_width, disp_height, 100], center=true);

      // the metal chip on the ESP
      color("gray")
      translate([-esp_width/2 + chip_width/2 + chip_offset_x, esp_height/2 - chip_height/2 + chip_offset_y, chip_thickness/2+esp_thickness/2 + chip_offset_z])
      cube([chip_width+inner_tolerance, chip_height+inner_tolerance, chip_thickness+2], center=true);
    }
  }
}

//insides();

//case();

case_top();
