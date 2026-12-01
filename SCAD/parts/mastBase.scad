include<../modules/mast_coords.scad>;

// Base of the yarn tension mast. It stands on the table behind the middle
// needlebed and is screwed to the back face of that needlebed with two M3
// screws into heat-set inserts (needlebedMast.scad). The square tube goes
// down into the socket and is held by an M3 set screw in an insert at the
// back. Assembly coordinates; print as it is (plate face down is also fine).

mastBase();

mastSetScrewBoss = 10;      // diameter
// the set screw needs insertLength of plastic: the wall plus a boss
function mastSetScrewBossLength() = max(0, insertLength + 0.5 - mastSocketWall);

module mastBase() {
    s = mastSocketOut();
    y0 = mastSocketFrontY();
    z0 = mastBaseZ();
    h = mastBaseFloor + mastBaseSocketDepth;
    plateW = mastBaseScrewSpacing + screwHeadDiamSm + 6;
    plateH = mastBasePlateTopZ() - z0;
    difference() {
        union() {
            // plate against the needlebed, with rounded ends
            translate([mastX(), 0, z0])
            hull() for (sgn = [-1, 1])
                translate([sgn * (plateW/2 - plateH/2), 0, plateH/2]) rotate([-90, 0, 0])
                    cylinder(h = mastBasePlate, d = plateH, $fn = 40);
            // tube socket, behind the carriage, braced to the plate below it
            translate([mastX() - s/2, y0, z0]) cube([s, s, h]);
            hull() {
                translate([mastX() - s/2, y0, z0]) cube([s, s, plateH]);
                translate([mastX() - plateW/2 + plateH, 0, z0])
                    cube([plateW - 2*plateH, mastBasePlate, plateH]);
            }
            // set screw boss
            translate([mastX(), y0 + s, z0 + mastBaseFloor + mastBaseSocketDepth/2])
            rotate([-90, 0, 0])
            cylinder(h = mastSetScrewBossLength(), d = mastSetScrewBoss, $fn = 40);
        }
        // tube
        translate([mastX() - mastSocketIn()/2, mastAxisY() - mastSocketIn()/2, mastTubeBottomZ()])
            cube([mastSocketIn(), mastSocketIn(), h]);
        // needlebed screws: clearance holes, heads on the back of the plate
        for (p = mastBaseScrewsXY())
            translate([p[0], -1, mastBaseScrewZ()]) rotate([-90, 0, 0])
                cylinder(h = mastBasePlate + 2, d = screwDiamSm, $fn = 30);
        // set screw insert, from the back
        translate([mastX(), y0 + s + mastSetScrewBossLength(), z0 + mastBaseFloor + mastBaseSocketDepth/2])
        rotate([-90, 0, 0]) {
            insertHole(0, -1);
            translate([0, 0, -mastSocketWall - mastSetScrewBossLength() - 1])
                cylinder(h = mastSocketWall + mastSetScrewBossLength() + 1, d = screwDiamSm, $fn = 30);
        }
    }
}

// inserts in the back face of the needlebed, for needlebedMast.scad
module mastBaseInserts() {
    for (p = mastBaseScrewsXY())
        translate([p[0], 0, mastBaseScrewZ()]) rotate([90, 0, 0]) insertHole(0, 1);
}
