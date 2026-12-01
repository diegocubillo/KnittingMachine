include<../modules/mast_coords.scad>;

// Head of the yarn tension mast (two yarn paths, mirror images of each
// other). It slides onto the top of the tube and is held by an M3 set screw
// at the back. Head frame (see mast_coords.scad), print as it is: the tube
// socket opens on the bed.
//
// For each path:
// - tension unit: an M3 x tensionStudLength socket head screw from below
//   into an insert pressed in from the top of the pedestal; on it, two
//   washers, the spring and the knob (tensionKnob.scad);
// - rear and front guides: a wire leg in each hole, bent at the end into a
//   horizontal loop (guideLoopID inside) centred on the yarn line, beside
//   the boss;
// - take-up spring: a music wire rod in the hole at the front corner, held by
//   an M3 set screw in an insert from the outer side.

mastHead();

mastHeadSetScrewBoss = 10;

module mastHead() {
    difference() {
        union() {
            mastHeadBody();
            for (m = [0, 1]) mirror([m, 0, 0]) mastHeadSide();
            // set screw boss at the back of the socket
            translate([0, mastSocketOut()/2, -mastHeadSocketDepth/2])
            rotate([-90, 0, 0])
            cylinder(h = max(0, insertLength + 0.5 - mastSocketWall), d = mastHeadSetScrewBoss, $fn = 40);
        }
        // tube
        translate([-mastSocketIn()/2, -mastSocketIn()/2, -mastHeadSocketDepth - 1])
            cube([mastSocketIn(), mastSocketIn(), mastHeadSocketDepth + 1]);
        // set screw
        bl = max(0, insertLength + 0.5 - mastSocketWall);
        translate([0, mastSocketOut()/2 + bl, -mastHeadSocketDepth/2])
        rotate([-90, 0, 0]) {
            insertHole(0, -1);
            translate([0, 0, -mastSocketWall - bl - 1])
                cylinder(h = mastSocketWall + bl + 1, d = screwDiamSm, $fn = 30);
        }
        for (m = [0, 1]) mirror([m, 0, 0]) mastHeadSideCuts();
    }
}

module mastHeadBody() {
    s = mastSocketOut();
    w = mastHeadHalfWidth();
    y = mastGuideOuterY();
    r = 3;
    a = mastAntennaBaseXY();
    hull() {
        translate([-s/2, -s/2, -mastHeadSocketDepth]) cube([s, s, mastHeadSocketDepth + mastHeadDeck]);
        for (sx = [-1, 1], sy = [-1, 1])
            translate([sx * (w - r), sy * (y - r), 0]) cylinder(h = mastHeadDeck, r = r, $fn = 30);
        for (sx = [-1, 1])
            translate([sx * a[0], a[1], 0]) cylinder(h = mastHeadDeck, d = mastAntennaBoss, $fn = 50);
    }
}

// right side, added
module mastHeadSide() {
    // pedestal under the washers
    translate([tensionStudX(), 0, mastHeadDeck - 0.01])
        cylinder(h = mastHeadPedestal + 0.01, d = tensionWasherFlatDiam(), $fn = 50);
    // guide bosses, rear and front
    for (sy = [-1, 1])
        translate([mastGuideLegX() - mastGuideBossWidth/2, sy > 0 ? mastGuideInnerY() : -mastGuideOuterY(), mastHeadDeck - 0.01])
        cube([mastGuideBossWidth, mastGuideBoss, mastYarnZ() + guideWireDiam/2 + 1.6 - mastHeadDeck]);
    // take-up spring socket
    mastAntennaFrame()
        cylinder(h = mastAntennaSocket + 3, d = mastAntennaBoss, $fn = 50);
}

// right side, removed
module mastHeadSideCuts() {
    // stud: insert from the pedestal top, screw head under the plate
    translate([tensionStudX(), 0, 0]) {
        insertHole(mastPedestalTopZ(), -1);
        translate([0, 0, -1]) cylinder(h = mastPedestalTopZ(), d = screwDiamSm, $fn = 30);
        translate([0, 0, tensionStudHeadZ() - mastHeadSocketDepth - 1])
            cylinder(h = mastHeadSocketDepth + 1, d = screwHeadDiamSm + 1, $fn = 40);
    }
    // guide holes, blind
    for (sy = [-1, 1])
        translate([mastGuideLegX(), sy * (mastGuideOuterY() + 0.01), mastYarnZ()])
        rotate([sy * 90, 0, 0])
        cylinder(h = mastGuideBoss - 2, d = guideWireDiam + 0.3, $fn = 24);
    // take-up spring: rod hole and set screw insert from the outer side
    mastAntennaFrame() {
        translate([0, 0, -0.01])
            cylinder(h = mastAntennaSocket + 3.1, d = antennaWireDiam + 0.3, $fn = 20);
        translate([0, 0, mastAntennaSocket - 6])
            rotate([0, 90, 0]) insertHole(mastAntennaBoss/2, -1);
    }
}
