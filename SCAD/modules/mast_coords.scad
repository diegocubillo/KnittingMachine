include<params.scad>;
include<inserts.scad>;

// Layout of the yarn tension mast (see params.scad). Shared by the mast
// parts, the needlebed that carries it and the assembly view.
//
// Assembly frame: as the rest of the model (needlebed top at z = 0, back face
// of the needlebed at y = 0, front towards -y). The mast stands behind the
// middle of the needlebed (the carriage stays at y <= 0).
//
// Head frame: origin on the tube axis, at the top end of the tube; the yarn
// runs from +y (rear) to -y (front). mastHeadPlace() maps it to the
// assembly frame.

// --- base and tube
function mastX() = gauge * (numNeedles - 1) / 2;   // middle of the needlebed
function mastSocketIn() = mastTube + 2 * mastTubeClearance;
function mastSocketOut() = mastSocketIn() + 2 * mastSocketWall;
mastBasePlate = 6;          // thickness of the plate against the needlebed
// the carriage slides with its back face at y = 0, level with the back of
// the needlebed: the tube socket stands this far behind it (the plate under
// it stays below the carriage)
mastCarriageClearance = 3;
mastBaseFloor = 2;          // under the tube
// the base sits on the table, level with the bottom of the needlebed
function mastBaseZ() = -needleBedHeight;
// top of the plate: up to the back cover (which covers the needle slots)
function mastBasePlateTopZ() = -(screwHeadHeight + 1);
// the needlebed screws: in the solid part of the back face, under the slots
function mastBaseScrewZ() = -(needleBedHeight + needleSlotHeight) / 2;
function mastBaseScrewsXY() = [[mastX() - mastBaseScrewSpacing/2, 0],
                               [mastX() + mastBaseScrewSpacing/2, 0]];
function mastSocketFrontY() = mastCarriageClearance;
function mastAxisY() = mastSocketFrontY() + mastSocketOut() / 2;
function mastTubeBottomZ() = mastBaseZ() + mastBaseFloor;
function mastTubeTopZ() = mastTubeBottomZ() + mastTubeLength;

module mastHeadPlace() {
    translate([mastX(), mastAxisY(), mastTubeTopZ()]) children();
}

// --- head (head frame)
mastHeadDeck = 6;           // plate over the tube
mastHeadPedestal = 3;       // raises the washers above the plate
mastGuideBoss = 10;         // length of the guide bosses along y
function mastPedestalTopZ() = mastHeadDeck + mastHeadPedestal;
// height of the yarn: on top of the bottom washer
function mastYarnZ() = mastPedestalTopZ() + tensionWasherThickness;
// flat middle of the washers (the rim outside it may be bent)
function tensionWasherFlatDiam() = tensionWasherOD - 2 * tensionWasherFlare;
// x of the right stud: the screw head under the head plate is outside the
// tube socket, so it can be reached from below
function tensionStudX() = mastSocketOut()/2 + screwHeadDiamSm/2 + 1.5;
// the yarn passes the stud on the outer side, half way between the stud
// and the edge of the flat part of the washers
function tensionYarnOffset() = (screwDiamSm/2 + tensionWasherFlatDiam()/2) / 2;
function mastYarnX() = tensionStudX() + tensionYarnOffset();
// a guide is a wire leg in a hole along y, bent at the end into a horizontal
// loop centred on the yarn line; the leg runs beside the loop, with a small
// jog outwards so the boss stays clear of the yarn
mastGuideJog = 1.5;
mastGuideBossWidth = 6;
function mastGuideLegX() = mastYarnX() + (guideLoopID + guideWireDiam) / 2 + mastGuideJog;
function mastGuideInnerY() = tensionWasherOD/2 + 1.5;
function mastGuideOuterY() = mastGuideInnerY() + mastGuideBoss;
function mastGuideLoopY() = mastGuideOuterY() + (guideLoopID + guideWireDiam) / 2;
function mastHeadHalfWidth() = mastGuideLegX() + mastGuideBossWidth/2;
// take-up spring sockets, at the front corners
mastAntennaBoss = 14;       // diameter
mastAntennaSocket = 25;     // depth of the hole for the rod
function mastAntennaBaseXY() = [mastHeadHalfWidth() + mastAntennaBoss/2 - 3,
                                -(mastGuideOuterY() - mastAntennaBoss/2)];
// unit vector of the right rod (forward and outwards)
function mastAntennaDir() = [sin(antennaSplay),
                             -sin(antennaTilt) * cos(antennaSplay),
                             cos(antennaTilt) * cos(antennaSplay)];
// the rod goes down to the head plate
function mastAntennaBase() = concat(mastAntennaBaseXY(), [mastHeadDeck]);
function mastAntennaTip() = mastAntennaBase() + antennaLength * mastAntennaDir();

// rotation that takes +z to mastAntennaDir() (right side)
module mastAntennaFrame() {
    translate(mastAntennaBase())
    rotate([0, antennaSplay, 0]) rotate([antennaTilt, 0, 0]) children();
}

// --- stud and knob
// screw head under the plate, insert in the plate from the pedestal top
function tensionStudHeadZ() = 0;
function tensionStudTopZ() = tensionStudHeadZ() + tensionStudLength;
tensionKnobRecess = 2;      // spring seat under the knob
// knob position (bottom face z) for a given spring length
function tensionKnobBottomZ(springLength) =
    mastPedestalTopZ() + 2 * tensionWasherThickness + springLength - tensionKnobRecess;
function tensionSpringSolid() = tensionSpringCoils * tensionSpringWire;
// spring rate, N/mm (steel, 2 dead coils)
function tensionSpringRate() =
    let(G = 79000, d = tensionSpringWire, D = tensionSpringOD - tensionSpringWire,
        n = max(1, tensionSpringCoils - 2))
    G * pow(d, 4) / (8 * pow(D, 3) * n);

// values read by tools/geometry_check/mast.py (one ECHO line)
module mastReport() {
    echo(MAST = [
        ["mast_x", mastX()], ["axis_y", mastAxisY()], ["tube_top_z", mastTubeTopZ()],
        ["base_screws", [for (p = mastBaseScrewsXY()) [p[0], p[1], mastBaseScrewZ()]]],
        ["base_plate", mastBasePlate],
        ["socket_front_y", mastSocketFrontY()],
        ["base_set_screw", [mastX(), mastSocketFrontY() + mastSocketOut() + max(0, insertLength + 0.5 - mastSocketWall),
                            mastBaseZ() + mastBaseFloor + mastBaseSocketDepth/2]],
        ["head_set_screw", [0, mastSocketOut()/2 + max(0, insertLength + 0.5 - mastSocketWall),
                            -mastHeadSocketDepth/2]],
        ["socket_wall", mastSocketWall],
        ["stud_x", tensionStudX()], ["pedestal_top_z", mastPedestalTopZ()],
        ["yarn_z", mastYarnZ()], ["yarn_x", mastYarnX()], ["guide_loop_y", mastGuideLoopY()],
        ["guide_loop_r", (guideLoopID + guideWireDiam) / 2], ["guide_wire", guideWireDiam],
        ["washer_od", tensionWasherOD], ["washer_t", tensionWasherThickness],
        ["washer_flat", tensionWasherFlatDiam()],
        ["stud_d", 3], ["stud_head_z", tensionStudHeadZ()], ["stud_top_z", tensionStudTopZ()],
        ["stud_length", tensionStudLength],
        ["spring_free", tensionSpringFreeLength], ["spring_solid", tensionSpringSolid()],
        ["spring_od", tensionSpringOD], ["spring_rate", tensionSpringRate()],
        ["knob_d", tensionKnobDiam], ["knob_h", tensionKnobHeight], ["knob_recess", tensionKnobRecess],
        ["knob_bottom_free", tensionKnobBottomZ(tensionSpringFreeLength)],
        ["knob_bottom_solid", tensionKnobBottomZ(tensionSpringSolid())],
        ["antenna_base", mastAntennaBase()], ["antenna_dir", mastAntennaDir()],
        ["antenna_length", antennaLength], ["antenna_d", antennaWireDiam],
        ["antenna_boss_r", mastAntennaBoss/2], ["antenna_set_screw_axial", mastAntennaSocket - 6],
        ["insert_length", insertLength], ["insert_depth", insertDepth], ["insert_d", insertDiameter],
        ["insert_wall_min", insertWallMin]]);
}
