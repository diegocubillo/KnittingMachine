include<../modules/mast_coords.scad>;

// Tension knob of the yarn tension mast (print 2). An M3 heat-set insert,
// pressed in from the top face, threads it on the stud; the spring sits in
// the recess underneath. Turning it clockwise (seen from above) pushes it
// down and squeezes the yarn harder: 0.5 mm of spring per turn. The notch on
// the top edge helps to count turns. Print as it is (recess down).

tensionKnobNotches = 12;

tensionKnob();

module tensionKnob() {
    d = tensionKnobDiam;
    h = tensionKnobHeight;
    c = 0.8;
    difference() {
        hull() {
            translate([0, 0, c]) cylinder(h = h - 2*c, d = d, $fn = 60);
            cylinder(h = h, d = d - 2*c, $fn = 60);
        }
        // grip
        for (i = [0:tensionKnobNotches - 1])
            rotate([0, 0, i * 360 / tensionKnobNotches])
            translate([d/2 + 0.6, 0, -1]) cylinder(h = h + 2, d = 2.5, $fn = 20);
        // spring seat
        translate([0, 0, -0.01]) cylinder(h = tensionKnobRecess + 0.01, d = tensionSpringOD + 0.6, $fn = 40);
        // stud
        translate([0, 0, -1]) cylinder(h = h + 2, d = screwDiamSm, $fn = 30);
        insertHole(h, -1);
        // turn mark
        translate([0, d/2 - 2.5, h - 1]) rotate([0, 0, 45]) cube([1.5, 1.5, 2], center = false);
    }
}
