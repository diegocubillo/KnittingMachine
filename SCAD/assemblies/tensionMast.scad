include<../modules/mast_coords.scad>;
use<../parts/needlebed.scad>;
use<../parts/backCover.scad>;
use<../parts/mastBase.scad>;
use<../parts/mastHead.scad>;
use<../parts/tensionKnob.scad>;
use<../parts/antennaTip.scad>;

/*
Yarn tension mast on the middle needlebed, for layout and checking: base,
tube, head, tension units (stud, washers, spring, knob), wire guides, take-up
springs with their eyes, and the yarn paths. Hardware and yarn are shown as
ghosts. See the part files to export the models.
*/

viewSpring = tensionSpringFreeLength - 4;    // knob setting shown

// yarn
yarnDiam = 1;
coneZ = -needleBedHeight - 100;              // below the table top, behind
feederPoint = [mastX(), YARN_DEPOSIT_Y + 20, 25];

// eye centre (head frame, right side)
function eyeCentre() = let(e = antennaTipRodEnd())
    mastAntennaBase() + (antennaLength - e[1]) * mastAntennaDir();

module seg(a, b, d = yarnDiam) {
    hull() { translate(a) sphere(d = d, $fn = 8); translate(b) sphere(d = d, $fn = 8); }
}

// right side hardware, head frame
module mastSideHardware() {
    x = tensionStudX();
    // stud
    translate([x, 0, tensionStudHeadZ()]) {
        cylinder(h = tensionStudLength, d = 3, $fn = 20);
        translate([0, 0, -screwHeadHeightSm + tolerance*2]) cylinder(h = 3, d = 5.5, $fn = 20);
    }
    // washers
    for (i = [0, 1]) translate([x, 0, mastPedestalTopZ() + i * tensionWasherThickness])
        difference() {
            cylinder(h = tensionWasherThickness, d = tensionWasherOD, $fn = 40);
            translate([0, 0, -1]) cylinder(h = 3, d = 3.2, $fn = 20);
        }
    // spring
    translate([x, 0, mastPedestalTopZ() + 2 * tensionWasherThickness])
    difference() {
        cylinder(h = viewSpring, d = tensionSpringOD, $fn = 30);
        translate([0, 0, -1]) cylinder(h = viewSpring + 2, d = tensionSpringOD - 2 * tensionSpringWire, $fn = 30);
    }
    // guide loops
    for (sy = [-1, 1]) {
        r = (guideLoopID + guideWireDiam) / 2;
        translate([mastYarnX(), sy * mastGuideLoopY(), mastYarnZ()])
            rotate_extrude($fn = 30) translate([r, 0]) circle(d = guideWireDiam, $fn = 12);
        seg([mastGuideLegX(), sy * (mastGuideOuterY() - mastGuideBoss + 2), mastYarnZ()],
            [mastGuideLegX(), sy * mastGuideLoopY(), mastYarnZ()], guideWireDiam);
    }
    // take-up spring
    mastAntennaFrame() cylinder(h = antennaLength, d = antennaWireDiam, $fn = 12);
}

module mastSideParts() {
    translate([tensionStudX(), 0, tensionKnobBottomZ(viewSpring)]) tensionKnob();
    mastAntennaFrame()
        translate([0, 0, antennaLength])
        multmatrix([[0, 0, 1, 0], [1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 0, 1]])
        translate(-antennaTipRodEnd()) antennaTip();
}

module mastSideYarn() {
    rear = [mastYarnX(), mastGuideLoopY(), mastYarnZ()];
    front = [mastYarnX(), -mastGuideLoopY(), mastYarnZ()];
    seg(rear + [0, 120, coneZ - mastTubeTopZ()], rear);
    seg(rear, front);
    seg(front, eyeCentre());
}

// needlebed and back cover
difference() { needleBedPart(); mastBaseInserts(); }
%translate([gauge*numNeedles/2 - gauge/2, 0, 0]) backCover(width = numNeedles*gauge);

mastBase();
%translate([mastX() - mastTube/2, mastAxisY() - mastTube/2, mastTubeBottomZ()])
    cube([mastTube, mastTube, mastTubeLength]);

mastHeadPlace() {
    mastHead();
    for (m = [0, 1]) mirror([m, 0, 0]) {
        mastSideParts();
        %mastSideHardware();
        %mastSideYarn();
    }
}
// yarn from the eyes to the carriage
for (m = [0, 1])
    %seg([mastX(), mastAxisY(), mastTubeTopZ()] + [(m ? -1 : 1) * eyeCentre()[0], eyeCentre()[1], eyeCentre()[2]],
         feederPoint);

echo(MAST = [
    "eye", [mastX() + eyeCentre()[0], mastAxisY() + eyeCentre()[1], mastTubeTopZ() + eyeCentre()[2]],
    "head_top_z", mastTubeTopZ() + mastPedestalTopZ()]);
