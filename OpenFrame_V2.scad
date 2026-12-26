// OpenFrame V2 | mm | +Y vorne | Prototyp. Kontaktmasse vor Druck anpassen.
/* [Ausgabe] */
part = "frame"; // [frame:Grundrahmen,camera:Kamerahalter,gps:GPS-Halter,tray:Akkuwanne,probe:Schraubenprobe,contact:Kontaktprobe,motor_test:Motor-Lochprobe,assembly:Montagevorschau]
layout = "tandem"; // [tandem]
show_prop_disks = true;
show_wires = true; // schematisch, ohne Loetzinn

/* [Schrauben und Bohrungsdurchmesser in mm] */
// Motorbefestigung
motor_hole_d = 2.3;
// Motorwelle
motor_shaft_cut_d = 4.5;
// Flight Controller
fc_hole_d = 1.65;
// Videosender
vtx_hole_d = 1.65;
// Rahmendurchgang fuer Kamera und GPS
accessory_hole_d = 2.2;
// Kernloch in Kamera- und GPS-Halter
accessory_pilot = 1.65;
// Kamera-Schwenkachse
cam_screw_d = 2.2;
// Kernloch im Rahmen fuer Akkuwanne
tray_pilot = 1.65;
// Durchgang in Akkuwanne
tray_clear = 2.3;
// Schraubenprobe von links nach rechts
probe_ds = [1,1.1,1.15,1.2,1.3,1.5,1.6,1.65,1.7,1.8];
// Markierung am linken Rand der Probe
probe_mark_d = 1.6;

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
// Winkel in Grad ab Armachse nach aussen, positiv gegen den Uhrzeigersinn (+Z-Draufsicht).
motor_hole_angle = 45; // [0:5:90]
motor_pad_d = 15;

/* [Elektronik] */
fc_pitch = 25.5;
vtx_pitch = 25.5;
fc_y = -18.5;
vtx_y = 18.5;
fc_board = [33,33,5]; // angenommene Bauraumhuelle inkl. Steckern, vor Ort pruefen
vtx_board = [30,30,5.5];
board_standoff = 4; // integrierte Sockel
stack_spacing = 11;
// USB-Zugaenglichkeit individuell pruefen

/* [Modulare Halter] */
accessory_pitch = 20;
accessory_base_t = 3.2;
cam_width = 14;
cam_clearance = 0.5;
cam_depth = 17;
cam_height = 14;
cam_wall = 2.3;
cam_pivot_y = 7;
cam_pivot_z = 10;
gps_w = 17;
gps_l = 12;
gps_h = 5;
gps_clearance = 0.6;
gps_wall = 1.6;
gps_base_t = 3.2;

/* [Akku und Gurte] */
battery_d = 18.6;
battery_l = 65.5;
battery_clearance = 0.6;
mount_x=15;
mount_y=18.5;
strap_width=12.5;
// Freie Hoehe des Ausschnitts in beiden Laengsholmen
strap_cut_h=2.2;
floor_t=2;
wall=1.6;
// Kupferband innen am Pol beginnen, ueber die Rundung nach aussen kleben.
// Am Pluspol Band auf die erhabene Flaeche begrenzen. Kabel mit Spiel verlegen.
tape_w=6; // Pluspol
wire_d=2; // Aussendurchmesser inkl. Isolierung
tape_t=0.07; // inkl. Kleber
minus_tape_w=8; // Band am Minuspol
spring_t=1.6;
// Mindesthoehe je Federarm an der breitesten Stelle des Fensters
spring_arm_h=6.4;
// Vorspannung bei Nennlaenge in mm
preload=2; // [0:0.1:2.4]
// Federlaenge in Y zwischen den Mittellinien von erstem und letztem Schenkel
spring_length=12; // [11:0.1:16]
/* [Hidden] */
$fn = $preview ? 40 : 72;
eps = 0.02;
rx = fc_pitch/2;
arm_root_y = 28;
my = motor_span_y/2;
mx = motor_span_x/2;
function motor_pts() = [for(sx=[-1,1], sy=[-1,1]) [sx*mx,sy*my]];
function holes(pitch,y) = [for(sx=[-1,1],sy=[-1,1]) [sx*pitch/2,y+sy*pitch/2]];
fc_pts = holes(fc_pitch,layout=="stack"?0:fc_y);
vtx_pts = holes(vtx_pitch,vtx_y);
board_pts = layout=="tandem" ? concat(fc_pts,vtx_pts) : fc_pts;
module bar(a,b,d1,d2=0) { hull(){translate(a) circle(d=d1); translate(b) circle(d=d2==0?d1:d2);} }
module rounded_rect(w,l,r=2) { offset(r=r) square([w-2*r,l-2*r],center=true); }
module drill(pt,d) { translate(pt) circle(d=d); }
module motor_holes() {
 assert(motor_pad_d>motor_bcd+motor_hole_d,"Motorbohrung durchbricht den Aussenrand");
    circle(d=motor_shaft_cut_d);
    for(a=[0:90:270]) rotate(a+motor_hole_angle) translate([motor_bcd/2,0]) circle(d=motor_hole_d);
}
module frame_outline() {
    // Laengstraeger, End- und Mittelquerstreben, verstaerkte Armwurzeln.
    for(sx=[-1,1]) bar([sx*rx,-end_y],[sx*rx,end_y],rail_w);
    for(sy=[-1,1]) {
        bar([-rx,sy*end_y],[rx,sy*end_y],end_bridge_w);
        for(sx=[-1,1]) {
            // Aufweitung am Ansatz, konstante Breite am Armende.
            hull(){ translate([sx*rx,sy*arm_root_y]) circle(d=arm_root_w); translate([sx*mx,sy*my]) circle(d=arm_w); }
            translate([sx*mx,sy*my]) circle(d=motor_pad_d);
            translate([sx*accessory_pitch/2,sy*end_y]) circle(d=7);
            bar([sx*rx,sy*mount_y],[sx*mount_x,sy*mount_y],7);
        }
        bar([-rx,sy*arm_root_y],[rx,sy*arm_root_y],4.7);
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
        for(p=motor_pts()) {
            root = [sign(p[0])*rx, sign(p[1])*arm_root_y];
            arm = p - root;
            translate(p) rotate(atan2(arm[1], arm[0])) motor_holes();
        }
        for(p=fc_pts) drill(p,fc_hole_d);
        if(layout=="tandem") for(p=vtx_pts) drill(p,vtx_hole_d);
        for(sx=[-1,1],sy=[-1,1]) {
            drill([sx*accessory_pitch/2,sy*end_y],accessory_hole_d);
            drill([sx*mount_x,sy*mount_y],tray_pilot);
        }
        // Je eine zentrale Kabelbinder-Oeffnung vorne und hinten.
        for(sy=[-1,1]) translate([0,sy*end_y]) rounded_rect(4.5,2.4,0.6);
    }
}
module frame() {
 assert(layout=="tandem" || layout=="stack","Unbekanntes Platinenlayout");
 assert(layout!="stack" || fc_pitch==vtx_pitch,"Gemeinsame Sockel erfordern gleiche Lochbilder");
 assert(frame_t>0 && arm_w>0,"Rahmen und Arme brauchen positive Abmessungen");
 assert(board_pad_d>max(fc_hole_d,vtx_hole_d),"Platinenbohrung entfernt das gesamte Auge");
 linear_extrude(frame_t,convexity=10) frame_2d();
 for(p=board_pts) translate([p[0],p[1],frame_t-eps])
 linear_extrude(board_standoff+eps) difference(){
 circle(d=5);circle(d=p[1]>0?vtx_hole_d:fc_hole_d);}
}

module accessory_base_2d(extend_y=0) {
    hull(){for(s=[-1,1]) translate([s*accessory_pitch/2,0]) circle(d=6.5);}
    if(extend_y!=0) hull(){
        for(s=[-1,1]) translate([s*(accessory_pitch/2-2),0]) circle(d=6);
        translate([0,extend_y]) rounded_rect(accessory_pitch,5,1.5);
    }
}
module accessory_holes(t) { for(s=[-1,1]) translate([s*accessory_pitch/2,0,-eps]) cylinder(h=t+2*eps,d=accessory_pilot); }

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
// Wanne liegt beim Druck flach, im Betrieb mit der Oeffnung nach unten.
R=(battery_d+battery_clearance)/2;
Z=floor_t+R;
reach=1.8;
L=battery_l+2*reach;
W=2*(R+wall);
// S-Feder in der XY-Ebene, links hinten eingespannt. Freier Boden unter
// allen drei Schenkeln. Die Vorschau zeigt eine angenaeherte Auslenkung.
// Abstand von der Kontaktflaeche zur Mitte des ersten Schenkels.
head_depth=2.38;
spring_origin=-reach+tape_t+head_depth;
module spring_end(travel=0){
 translate([0,spring_origin-preload,0]) spring_shape(travel);
}
module spring_shape(travel){
 pad=minus_tape_w+1;
 H=2*Z;
 front=travel;
 rear=spring_length;
 // Gleiche Biegeradien auch bei ausgelenkter Feder.
 middle=(front+rear)/2;
 assert(W/2>R,"Federfuss hat keine Breite");
 assert(pad>0,"Kontaktkopf hat keine Breite");
 assert(spring_t>0 && min(middle-front,rear-middle)>spring_t,
        "Federboegen brauchen einen positiven Innenradius");
 face=front-head_depth;
 module bend(x,a,b,side){
   r=(b-a)/2;
   translate([x,(a+b)/2]) scale([side,1])
     intersection(){
       difference(){ circle(r=r+spring_t/2); circle(r=r-spring_t/2); }
       translate([-eps,-r-1]) square([r+2,2*r+2]);
     }
 }
 // Beide Arme spiegelbildlich zur Polmitte. Die gemeinsamen Boegen
 // und der Fuss laufen vom Druckbett bis zur Oberkante durch.
 module spring_window(left,right,y){
   half_gap=Z-spring_arm_h;
   ramp=min(half_gap,(right-left)/2);
   assert(half_gap>0 && spring_arm_h>0 && right>left,
          "Federfenster und Federarme brauchen positive Abmessungen");
   // XZ-Profil mit 45-Grad-Dach, keine frei beginnenden oberen Boegen.
   translate([0,y,Z]) rotate([90,0,0])
     linear_extrude(spring_t+2*eps,center=true)
       hull() for(x=[left+ramp,right-ramp],z=[-half_gap+ramp,half_gap-ramp])
         translate([x,z]) polygon([[-ramp,0],[0,ramp],[ramp,0],[0,-ramp]]);
 }
 difference(){
   linear_extrude(H){
     translate([-W/2,-4]) square([W/2-R,rear+5]);
     translate([-W/2,rear-spring_t/2]) square([W/2+6,spring_t]);
     bend(6,middle,rear,1);
     translate([-4,middle-spring_t/2]) square([10,spring_t]);
     bend(-4,front,middle,-1);
     translate([-4,front-spring_t/2]) square([8.5,spring_t]);
   }
   spring_window(-8.6,5.6,rear);
   spring_window(-3.6,5.6,middle);
 }
 // Verstaerkter Kopf mit flacher Polflaeche und Einfuehrschraege
 back=front+spring_t/2;
 module strip(y,z){ translate([-pad/2,y,z]) cube([pad,back-y,eps]); }
 hull(){
   strip(front-spring_t/2,0);
   strip(face,Z-4);
   strip(face,Z+4);
   translate([0,back-1,H-1]) rotate([0,90,0]) cylinder(d=2,h=pad,center=true);
 }
 translate([-W/2+2,rear+spring_t/2,spring_arm_h/2]) cube([3,.65,.7],center=true);
}
module endwall(sign=1,loaded=false){
 if(sign<0) spring_end(loaded?preload:0);
 else fixed_end();
}
module fixed_end(){
 width=tape_w+0.6;
 thick=2.4;
 y=-0.6;
 face=-reach+tape_t;
 assert(width>0 && width<W,"Pluskontakt muss zwischen die Seitenpfosten passen");
 assert(face<y+eps,"Kontaktbuckel hat keine positive Tiefe");
 H=Z+6;
 translate([-W/2,-reach-1,0]) cube([W,reach+3,floor_t]);
 for(k=[-1,1]) translate([k*(W+width)/4,0.7,H/2])
   cube([(W-width)/2,2.6,H],center=true);
 // Kontaktbuckel mit 45-Grad-Anlauf und gerundeter Umlenkkante.
 module section(w,a,b,z){
   translate([-w/2,a,z]) cube([w,b-a,eps]);
 }
 hull(){
   section(width,y,y+thick,0);
   translate([0,y+thick/2,H-thick/2]) rotate([0,90,0])
     cylinder(h=width,d=thick,center=true);
 }
 pad=tape_w+0.6;
 hull(){
   section(pad,y,y+eps,Z-3-(y-face));
   section(pad,face,y+eps,Z-3);
   section(pad,face,y+eps,Z+3);
   section(pad,y,y+eps,Z+3+(y-face));
 }
 translate([-W/2+2,2,H-3]){
   cube([3,.65,.7],center=true);
   cube([.7,.65,3],center=true);
 }
}
module tray(loaded=false){
 difference(){
 union(){
 // Zwei Querstege an den Schrauben, freie Mitte fuer den Gurt.
 for(k=[-1,1]){
   translate([k*(W/2-2),0.9,3.5]) cube([4,L-2.2,7],center=true);
   translate([0,k*mount_y,floor_t/2]) cube([W,7,floor_t],center=true);
   for(j=[-1,1]) linear_extrude(2.6)
     bar([k*(W/2-2),j*mount_y],[k*mount_x,j*mount_y],6.6);
 }
 }
 translate([0,0,Z]) rotate([90,0,0]) cylinder(h=L+4,r=R,center=true);
 // Durchgehender Gurtweg quer zur Zelle, zum Rahmen hin offen.
 translate([0,0,(strap_cut_h-eps)/2])
   cube([W+2*eps,strap_width+1,strap_cut_h+eps],center=true);
 for(k=[-1,1]){
 for(j=[-1,1]) translate([k*mount_x,j*mount_y,-1]) cylinder(h=10,d=tray_clear);
 }
 }
 for(k=[-1,1]) translate([0,k*L/2,0]) rotate([0,0,k==1?0:180]) endwall(k,loaded);
}
module probe(){
 linear_extrude(frame_t+board_standoff) difference(){
 translate([27,0]) rounded_rect(62,8,2);
 for(i=[0:9]) translate([6*i,0]) circle(d=probe_ds[i]);
 translate([-4,0])circle(d=probe_mark_d);}
}
module motor_test(){linear_extrude(2) difference(){circle(d=motor_pad_d);motor_holes();}}

module dummy_board(w,l,h){cube([w,l,h],center=true);}
module prop_disc(){color([0.25,0.55,0.85,0.12]) cylinder(h=0.25,d=prop_d);}
// Schematischer Verlauf bis unter die Platinen, ohne Anschlussstecker.
module wires(){
 for(side=[-1,1]) color(side>0?"FireBrick":"DimGray")
   rotate([0,0,side>0?0:180]){
     start=L/2+(side>0?1.8:spring_origin+spring_t/2)+wire_d/2+0.55;
     // Direkt durch die aeusseren Rahmenfenster, dann unter die Platinen.
     level=frame_t+board_standoff/2;
     path=concat([[start,-Z-2]],
       [for(a=[0:15:90]) [start-3+3*cos(a),level-3+3*sin(a)]],
       [[mount_y+1,level]]);
     for(i=[1:len(path)-1]) hull()
       for(j=[i-1,i]) translate([0,path[j][0],path[j][1]]) sphere(d=wire_d,$fn=16);
   }
}
module assembly(){
 assert(layout!="tandem" || abs(fc_y-vtx_y)>=(fc_board[1]+vtx_board[1])/2,
        "Platinen ueberlappen sich");
    if(show_wires) wires();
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
    color("orange") rotate([0,180,0]) tray(true);
    color("SeaGreen") translate([0,0,-Z]) rotate([90,0,0]) cylinder(h=battery_l,d=battery_d,center=true);
    for(p=motor_pts()) {
        color([0.23,0.23,0.26]) translate([p[0],p[1],frame_t]) cylinder(h=11,d=15);
        if(show_prop_disks) translate([p[0],p[1],frame_t+12]) prop_disc();
    }
}
if(part=="frame") frame();
else if(part=="camera") camera_mount();
else if(part=="gps") gps_mount();
else if(part=="tray") tray();
else if(part=="probe") probe();
else if(part=="contact") endwall(-1);
else if(part=="motor_test") motor_test();
else if(part=="assembly") assembly();
else assert(false,"Unbekannter Part");
