/*
  LionBee OpenFrame V1 - eigener parametrischer 3-Zoll-Rahmen
  Einheiten: mm. +Y = Nase, +Z = oben. OpenSCAD 2021.01+.
  V1 = ungetesteter Prototyp, vor Flug Passform, Festigkeit und Schwingungen pruefen.
  Akkuhalter nur mechanisch: isolierter, hochstromfaehiger 1S-Akku mit Anschlussleitung.
  Keine losen Batteriekontakte und keine Schrauben gegen die Zellhuelle.
  Quellen fuer Schnittstellen: BETAFPV P1 / Matrix 1S 3IN1 HD, NewBeeDrone FLOW 1202 / M10Q.
*/

/* [Ausgabe] */
part = "assembly"; // [frame:Grundrahmen,camera:Kamerahalter,gps:GPS-Halter,saddle:Akkusattel,motor_test:Motor-Lochprobe,assembly:Montagevorschau]
layout = "tandem"; // [tandem:FC hinten und VTX vorne,stack:Beide zentral im Stack]
show_prop_disks = true;

/* [Rahmen - Motorachsen und Propeller] */
motor_span_x = 105; // Abstand links/rechts
motor_span_y = 108; // Abstand vorne/hinten
prop_d = 76.2;
frame_t = 3.4; // [2.8:0.2:5.0]
arm_w = 8.5; // [7:0.5:12]
arm_root_w = 13;
rail_w = 5.4;
board_pad_d = 7.6;
end_y = 43;
end_bridge_w = 6;

/* [Motoraufnahme] */
motor_bcd = 9; // Lochkreisdurchmesser, NICHT Quadrat-Seitenlaenge! Bitte am Motor messen.
motor_hole_d = 2.1;
motor_hole_angle = 45; // [0:5:90]
motor_pad_d = 15;
motor_shaft_cut_d = 4.5;

/* [Elektronik] */
fc_pitch = 25.5;
vtx_pitch = 25.5;
fc_y = -18.5;
vtx_y = 18.5;
fc_board = [33,33,5]; // angenommene Bauraumhuelle inkl. Steckern, vor Ort pruefen
vtx_board = [30,30,5.5];
fc_hole_d = 2.1; // M2-Bohrung der gedruckten Platte, FC-Gummis pruefen
vtx_hole_d = 2.1;
board_standoff = 5;
stack_spacing = 11;
usb_side = "check"; // USB-Zugaenglichkeit in der Vorschau visuell pruefen

/* [Modulare Halter] */
accessory_pitch = 20;
accessory_hole_d = 2.2;
accessory_base_t = 2.5;
cam_width = 14;
cam_clearance = 0.5;
cam_depth = 17;
cam_height = 14;
cam_wall = 2.3;
cam_pivot_y = 7;
cam_pivot_z = 10;
cam_screw_d = 2.2;
gps_w = 17;
gps_l = 12;
gps_h = 5;
gps_clearance = 0.6;
gps_wall = 1.6;
gps_base_t = 2.3;

/* [Akku und Gurte] */
battery_d = 18.6;
battery_l = 65.5;
battery_clearance = 0.6;
strap_y = 18.5;
strap_x = 19.5;
strap_width = 10;
strap_slot_width = 2.8;
strap_slot_clearance = 1.0;
strap_wall = 2.1;
saddle_w = 25;
saddle_l = 12;
saddle_h = 6;
saddle_floor = 2.4;

/* [Hidden] */
$fn = $preview ? 40 : 72;
eps = 0.02;
rx = fc_pitch/2;
my = motor_span_y/2;
mx = motor_span_x/2;
function motor_pts() = [for(sx=[-1,1], sy=[-1,1]) [sx*mx,sy*my]];
function holes(pitch,y) = [for(sx=[-1,1],sy=[-1,1]) [sx*pitch/2,y+sy*pitch/2]];
fc_pts = holes(fc_pitch,layout=="stack"?0:fc_y);
vtx_pts = holes(vtx_pitch,vtx_y);
board_pts = layout=="tandem" ? concat(fc_pts,vtx_pts) : fc_pts;
function boxdist(p,c,b) = norm([max(abs(p[0]-c[0])-b[0]/2,0), max(abs(p[1]-c[1])-b[1]/2,0)]);
function clamp(x,a,b)=max(a,min(x,b));
function strap_outer() = [strap_slot_width+2*strap_wall,strap_width+strap_slot_clearance+2*strap_wall];

assert(layout=="tandem" || layout=="stack");
assert(motor_span_x>prop_d+3 && motor_span_y>prop_d+3,"Propellerabstand zu klein");
assert(frame_t>=2.8 && arm_w>=7,"Rahmen/Arme zu duenn fuer diesen Prototyp");
assert(motor_pad_d>=motor_bcd+motor_hole_d+3,"Zu wenig Material am Motorloch");
assert(board_pad_d>=max(fc_hole_d,vtx_hole_d)+4,"Zu wenig Material am Platinenloch");
assert(layout!="stack" || abs(fc_pitch-vtx_pitch)<0.01,"Stack erfordert gleiche Lochbilder");
assert(layout!="tandem" || abs(fc_y-vtx_y) >= (fc_board[1]+vtx_board[1])/2+2,"Platinenabstand zu klein");
for(p=motor_pts()) {
    assert(boxdist(p,[0,layout=="stack"?0:fc_y],fc_board)>prop_d/2+1,"FC in Propellerkreis");
    assert(boxdist(p,[0,layout=="stack"?0:vtx_y],vtx_board)>prop_d/2+1,"VTX in Propellerkreis");
}
for(p=board_pts) assert(abs(p[1])<end_y-4,"Platinenloch zu nah an Endaufnahme");
for(i=[0:len(board_pts)-2],j=[i+1:len(board_pts)-1])
    assert(norm(board_pts[i]-board_pts[j])>=board_pad_d+0.2,"Platinenaugen ueberschneiden sich");

module bar(a,b,d1,d2=0) { hull(){translate(a) circle(d=d1); translate(b) circle(d=d2==0?d1:d2);} }
module rounded_rect(w,l,r=2) { offset(r=r) square([w-2*r,l-2*r],center=true); }
module drill(pt,d) { translate(pt) circle(d=d); }
module motor_holes() {
    circle(d=motor_shaft_cut_d);
    for(a=[0:90:270]) rotate(a+motor_hole_angle) translate([motor_bcd/2,0]) circle(d=motor_hole_d);
}
module strap_profile() { rounded_rect(strap_outer()[0],strap_outer()[1],1.7); }
module strap_slot() { rounded_rect(strap_slot_width,strap_width+strap_slot_clearance,0.65); }

module frame_outline() {
    // Laengstraeger, End- und Mittelquerstreben, verstaerkte Armwurzeln.
    for(sx=[-1,1]) bar([sx*rx,-end_y],[sx*rx,end_y],rail_w);
    for(sy=[-1,1]) {
        bar([-rx,sy*end_y],[rx,sy*end_y],end_bridge_w);
        for(sx=[-1,1]) {
            // Aufweitung am Ansatz, konstante Breite am Armende.
            hull(){ translate([sx*rx,sy*28]) circle(d=arm_root_w); translate([sx*mx,sy*my]) circle(d=arm_w); }
            translate([sx*mx,sy*my]) circle(d=motor_pad_d);
            translate([sx*accessory_pitch/2,sy*end_y]) circle(d=7);
            // Seitliche Gurtoesen mit ausreichend Material zu den Rail- und Armwurzeln.
            translate([sx*strap_x,sy*strap_y]) strap_profile();
            hull(){ translate([sx*rx,sy*strap_y]) circle(d=rail_w); translate([sx*strap_x,sy*strap_y]) strap_profile(); }
        }
        bar([-rx,sy*28],[rx,sy*28],4.7);
    }
    bar([-rx,0],[rx,0],4.7);
    for(p=board_pts) {
        drill(p,board_pad_d);
        bar(p,[(p[0]<0?-1:1)*rx,p[1]],rail_w);
    }
}
module frame_2d() {
    difference() {
        frame_outline();
        for(p=motor_pts()) translate(p) motor_holes();
        for(p=fc_pts) drill(p,fc_hole_d);
        if(layout=="tandem") for(p=vtx_pts) drill(p,vtx_hole_d);
        for(sx=[-1,1],sy=[-1,1]) {
            drill([sx*accessory_pitch/2,sy*end_y],accessory_hole_d);
            translate([sx*strap_x,sy*strap_y]) strap_slot();
        }
        // Je eine zentrale Kabelbinder-Oeffnung vorne und hinten.
        for(sy=[-1,1]) translate([0,sy*end_y]) rounded_rect(4.5,2.4,0.6);
    }
}
module frame() { linear_extrude(frame_t,convexity=10) frame_2d(); }

module accessory_base_2d(extend_y=0) {
    hull(){for(s=[-1,1]) translate([s*accessory_pitch/2,0]) circle(d=6.5);}
    if(extend_y!=0) hull(){
        for(s=[-1,1]) translate([s*(accessory_pitch/2-2),0]) circle(d=6);
        translate([0,extend_y]) rounded_rect(accessory_pitch,5,1.5);
    }
}
module accessory_holes(t) { for(s=[-1,1]) translate([s*accessory_pitch/2,0,-eps]) cylinder(h=t+2*eps,d=accessory_hole_d); }

module camera_mount() {
    // Kamera wird mit M2-Seitenschrauben gehalten; weiche TPU-Wangen.
    gap=cam_width+cam_clearance;
    ear_x=gap/2+cam_wall/2;
    difference(){
        union(){
            linear_extrude(accessory_base_t) accessory_base_2d(cam_pivot_y+1);
            for(s=[-1,1]) hull(){
                translate([s*ear_x,cam_pivot_y,accessory_base_t-eps]) cube([cam_wall,9,0.8],center=true);
                translate([s*ear_x,cam_pivot_y,cam_pivot_z]) rotate([0,90,0]) cylinder(h=cam_wall,d=7.6,center=true);
            }
        }
        accessory_holes(accessory_base_t);
        for(s=[-1,1]) translate([s*ear_x,cam_pivot_y,cam_pivot_z]) rotate([0,90,0]) cylinder(h=cam_wall+2,d=cam_screw_d,center=true);
    }
}
module gps_mount() {
    // GPS Keramikantenne offen nach oben, Kabeldurchgang zur Nase.
    iw=gps_w+gps_clearance; il=gps_l+gps_clearance;
    ow=iw+2*gps_wall; ol=il+2*gps_wall;
    cy=-8.8;
    difference(){
        union(){
            linear_extrude(gps_base_t) union(){accessory_base_2d(-7); translate([0,cy]) rounded_rect(ow,ol,2);}
            translate([0,cy,gps_base_t-eps]) linear_extrude(3.2) difference(){
                rounded_rect(ow,ol,2); rounded_rect(iw,il,0.7);
                // Front voll offen: Anschlusskabel kann ohne Quetschen austreten.
                translate([0,il/2+gps_wall]) square([iw-2,2*gps_wall+3],center=true);
            }
        }
        accessory_holes(gps_base_t);
        // Kleiner Kabelbinder-Schlitz in der hinteren Wand, Modul separat sichern.
        translate([0,cy-ol/2+gps_wall/2,gps_base_t+0.5]) cube([3.2,2*gps_wall+1,1.4],center=true);
    }
}
module saddle() {
    // Flat side is printed on bed, then installed upside down under the frame.
    // Curved recess protects the cell wrap from screw heads. Fix with tape + BOTH straps.
    r=(battery_d+battery_clearance)/2;
    difference(){
        linear_extrude(saddle_h) rounded_rect(saddle_w,saddle_l,2);
        translate([0,0,r+saddle_floor]) rotate([90,0,0]) cylinder(h=saddle_l+2,d=2*r,center=true);
    }
}
module motor_test(){linear_extrude(2) difference(){circle(d=motor_pad_d);motor_holes();}}

module dummy_board(w,l,h){cube([w,l,h],center=true);}
module prop_disc(){color([0.25,0.55,0.85,0.12]) cylinder(h=0.25,d=prop_d);}
module assembly(){
    color([0.18,0.22,0.25]) frame();
    fcy=layout=="stack"?0:fc_y;
    vcy=layout=="stack"?0:vtx_y;
    fz=frame_t+board_standoff+fc_board[2]/2;
    vz=layout=="stack"?fz+stack_spacing:frame_t+board_standoff+vtx_board[2]/2;
    color([0.13,0.48,0.28,0.86]) translate([0,fcy,fz]) dummy_board(fc_board[0],fc_board[1],fc_board[2]);
    color([0.17,0.35,0.58,0.86]) translate([0,vcy,vz]) dummy_board(vtx_board[0],vtx_board[1],vtx_board[2]);
    color([0.8,0.5,0.15]) translate([0,end_y,frame_t]) camera_mount();
    color([0.12,0.12,0.14]) translate([0,end_y+cam_pivot_y,frame_t+cam_pivot_z]) dummy_board(cam_width,cam_depth,cam_height);
    color([0.8,0.5,0.15]) translate([0,-end_y,frame_t]) gps_mount();
    color([0.83,0.83,0.78]) translate([0,-end_y-8.8,frame_t+gps_base_t+gps_h/2]) dummy_board(gps_w,gps_l,gps_h);
    for(s=[-1,1]) color([0.8,0.5,0.15]) translate([0,s*strap_y,0]) rotate([180,0,0]) saddle();
    color([0.38,0.57,0.4]) translate([0,0,-saddle_floor-(battery_d+battery_clearance)/2]) rotate([90,0,0]) cylinder(h=battery_l,d=battery_d,center=true);
    for(p=motor_pts()) {
        color([0.23,0.23,0.26]) translate([p[0],p[1],frame_t]) cylinder(h=11,d=15);
        if(show_prop_disks) translate([p[0],p[1],frame_t+12]) prop_disc();
    }
}
if(part=="frame") frame();
else if(part=="camera") camera_mount();
else if(part=="gps") gps_mount();
else if(part=="saddle") saddle();
else if(part=="motor_test") motor_test();
else if(part=="assembly") assembly();
else assert(false,"Unbekannter Part");
