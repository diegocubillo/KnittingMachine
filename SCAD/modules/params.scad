/*

Values in `camelCase` are user-variable (within reason); 
values like numNeedles and screwDiam, etc.,  can be modified to
accommodate user preference or hardware subsitution. 

Values in `ALL_CAPS` should be considered CONSTANTS and should
only be modified with *extreme caution* as they will affect the 
relationship between the needles and the cams, which could
prevent stitches from forming correctly.

I recommend only modifying these constants if you are also 
making changes to the cam design in the technical sketch.
*/

$fn = 50;

STANDARD_GAUGE = 4.5;
MID_GAUGE = 6.5;
BULKY_GAUGE = 9.0;

gauge = STANDARD_GAUGE; // I recommend using one of the predefined gauges above
numNeedles = 25;
tolerance = 0.2; // allows a bit of room for parts that have to fit together; adjust according to your printer's precision

// ---
// Hardware dimensions
// (actual measurements, no tolerances)
//
// Metric version: M3 socket head cap screws (ISO 4762, head 5.5 x 3.0 mm)
// threaded into M3 heat-set inserts. The upstream design used #6-32 and
// #4-40 pan head screws that self-tapped into the printed parts. Here screw
// holes are clearance holes and the thread is in an insert, except for the
// stripper plate screws (see stripperPlateInserts).

// - M3 screws (replace the #6-32 screws)
screwDiam = 3.2; // clearance hole
screwHeight = 18;
// The head diameter also sets how far the screws sit from the part edges
// (screwHeadDiam * 1.5), so it is kept from the #6-32 design: changing it
// moves every carriage screw hole.
screwHeadDiam = 6.75 + tolerance * 2;
screwHeadHeight = 3.0 + tolerance * 2;

// - M3 screws (replace the #4-40 screws)
screwDiamSm = 3.2; // clearance hole
screwHeightSm = 14.62;
screwHeadHeightSm = 3.0 + tolerance * 2;
screwHeadDiamSm = 5.68 + tolerance * 2;

// - M3 heat-set inserts
insertDiameter = 4.0; // hole diameter recommended by the insert vendor
insertLength = 5.7;
insertDepth = insertLength + 1; // the vendor recommends 1 mm of extra hole depth
insertWallMin = 1.2; // minimum plastic around an insert hole (used by the checks)
// Pilot hole for M3 screws that thread straight into the plastic
screwTapDiam = 2.5;
// Width of the curved slot in the back plate that the tension screw slides in
// (upstream: 2.96, for #4-40 screws)
tensionSlotWidth = screwDiamSm + tolerance;

// - M8 hex bolt and nut of the table clamps (ISO 4017 / ISO 4032). The nut
//   sits in the bottom jaw of the clamp; the bolt goes up through it and
//   pushes the clamp head against the underside of the table. The bolt head
//   sits in the clamp knob.
clampBoltDiam = 8;
clampBoltHeadWidth = 12.8;      // across flats
clampBoltHeadHeight = 5.5;
clampNutWidth = 12.82;          // across flats
clampNutHeight = 6.6;

// ---
// Needle dimensions
// - Brother needles
BUTT_HEIGHT = 15;
NEEDLE_WIDTH = 1.25;
NEEDLE_LEG_HEIGHT = 1.85;
HOOK_DIAM = 3.5;

// ---
// Needle Bed Zones
BACK_COVER = 45;
OOW_TRACK = 8;
B_TRACK = 42; // will divvy up working tracks (B & C position) later
C_TRACK = 0;
WORKING_TRACK = B_TRACK + C_TRACK;
HOLD_TRACK = 8;
SPONGE_BAR = 12;
COMB = 29;
NEEDLE_EXTENSION = 34.5;

// ---
// Needle bed dimensions
NEEDLE_BED_DEPTH = BACK_COVER + OOW_TRACK + WORKING_TRACK + HOLD_TRACK + SPONGE_BAR + COMB;
needleBedHeight = screwHeight + 2;
needleSlotHeight = NEEDLE_LEG_HEIGHT * 2 + screwHeadHeight;
needleSlotWidth = NEEDLE_WIDTH + 0.25; // add a small amount of clearance
combWidth = gauge*2/3; // width of cutouts for stitch formation; this gives room for the thickness of the yarn looped around the needle when it pulls back into the slot, but has to balance leaving enough material for the remaining "teeth" to not be too fragile
spongeThickness = 2.5;
spongeBarThickness = needleSlotHeight - NEEDLE_LEG_HEIGHT - spongeThickness;
YARN_DEPOSIT_Y = -155.1;
YARN_DEPOSIT_Z = -needleSlotHeight + HOOK_DIAM;
connectorOffset = 20;

screwPlacement = 3; // how many needles from edge of bed; min 2, max floor(numNeedles/2)

// ---
// Carriage dimensions
// refer to technical sketch
camHeight = BUTT_HEIGHT; // thickness of the tracks the needles ride along
// Plate behind the cams (upstream: 4). It also sets the thickness of the
// yarn feeder and of the yarn carrier cover. 6.7 = insertDepth, so the
// heat-set inserts in the back plate and in the tension cam pivots fit.
camPlateHeight = 6.7;
CAM_PLATE_WIDTH = 91 * 2;
CAM_PLATE_DEPTH = NEEDLE_BED_DEPTH - COMB + 6;

// Size of the stripper plate and of the front edge of the yarn carrier
// (feeder, cover and stripper screw row). Upstream scaled these with
// camPlateHeight, but they hold the knitting against the needlebed and must
// clear the needle hook, so they are tied to the needle and not to the cam
// plate thickness. Keep the upstream value unless the needles change.
STRIPPER_PLATE_SIZE = 4;
// Height of the bottom face of the yarn feeder above the needlebed surface
// (the top face of the stripper plate sits `tolerance` below it).
YARN_FEEDER_Z = 2;
// Plastic left under the head of the stripper plate screws, at the bottom of
// the yarn carrier cover.
stripperScrewSeat = 1.0;
// Stripper plate mount. The stripper plate is screwed up to the yarn feeder
// through a flat strip on top of its front post; the needle hook passes the
// back face of that post. Upstream the screws were 3.75 mm in front of the
// hook tip (hold position), which left 0.8 mm of wall between an insert and
// that face and only about 4 mm of contact strip. The yarn feeder, the yarn
// carrier cover and the post now reach further forward, so the screws can
// sit further from the hook, on a wider strip, with inserts.
// - y distance from the hook tip (hold position) forward to the screws
stripperScrewSetback = 6;
stripperScrewY = -(NEEDLE_BED_DEPTH + NEEDLE_EXTENSION + stripperScrewSetback);
// - plastic between the head recess of those screws and the front edge of
//   the yarn carrier cover (it breaks easily when removing print supports)
coverFrontMargin = 2;
// - thread the stripper plate screws into inserts (true) or into a pilot
//   hole in the plastic (false)
stripperPlateInserts = true;
// y of the front edge of the yarn feeder and of the yarn carrier cover
YARN_CARRIER_FRONT_Y = stripperScrewY - screwHeadDiamSm/2 - coverFrontMargin;
// how far that edge (and the front post of the stripper plate) reaches in
// front of the upstream design
STRIPPER_MOUNT_EXTENSION = -(NEEDLE_BED_DEPTH + NEEDLE_EXTENSION + STRIPPER_PLATE_SIZE + 2) - YARN_CARRIER_FRONT_Y;

// Lead-in at the outer ends of the stripper plate blade: a 45 degree chamfer
// in plan view, so the blade pushes the knitting towards the needlebed
// instead of catching it with a square end. 0 = square ends (upstream).
stripperLeadIn = 20;        // depth along y
stripperLeadInRadius = 3;   // rounding of the chamfer corners in plan view
// y of the back edge of the yarn feeder (the front edge of the back plate)
YARN_FEEDER_BACK_Y = -(NEEDLE_BED_DEPTH - COMB + 6 + tolerance);

// Tension lock. The tension pointer (tPointer) is screwed to the tension cam
// pivot and to the tension screw, so it turns with the cam. Its tip drops into
// one of the notches of a block (tensionLock) screwed on top of the back
// plate, which locks the cam at that setting. To change the setting, loosen
// the two pointer screws, lift the tip out of the notch, turn the cam, drop
// the tip into another notch and tighten the screws again.
// - tension cam rotation of each notch, in degrees (0 = the position
//   modelled, the tightest setting; the slot allows about 0 to -9)
tensionLockAngles = [0, -4.5, -9];
// - tension pointer
tPointerThickness = 3;      // also the height of the lock block
tPointerWidth = 8;          // M3 heads are 5.5 wide
tPointerLength = 60;        // pivot to the (sharp) tip
tPointerTipAngle = 40;      // included angle of the tip
tPointerTipRadius = 0.5;    // rounding of the tip
// - lock block
tensionLockDepth = 4;       // how far the tip goes into the block
tensionLockWall = 3;        // plastic behind the bottom of the notches
tensionLockClearance = tolerance;   // gap between the tip and the notch

// ---
// Yarn tension mast (double path). A square aluminium tube stands on the
// table behind the middle needlebed, in a base screwed to the back face of
// that needlebed. The head on top of the tube carries, for each yarn:
// - a tension unit: an M3 stud with two wide M3 washers (the yarn runs
//   between them), a compression spring and a knob threaded on the stud that
//   sets the spring force;
// - two guides of bent wire, behind and in front of the washers;
// - a take-up spring: a music wire rod with a printed eye at its tip.
// Yarn path: cone -> rear guide -> washers -> front guide -> rod tip ->
// carriage.
// - tube
mastTube = 20;                  // outside size of the square tube (20 or 30)
mastTubeLength = 350;           // cut length (only for the assembly view)
mastTubeClearance = 0.3;        // per side, between the tube and its sockets
mastSocketWall = 4;
mastBaseSocketDepth = 40;
mastHeadSocketDepth = 30;
mastBaseScrewSpacing = 60;      // x distance between the two needlebed screws
// - tension washers (DIN 9021 M3 = 9 x 0.8; "M3 x 12 x 1" also common)
tensionWasherOD = 12;
tensionWasherThickness = 1;
tensionWasherFlare = 2.5;       // rim bent by the washer press (radial width)
tensionWasherFlareAngle = 15;
// - stud: M3 socket head screw, from below into an insert in the head
tensionStudLength = 40;
// - spring (cheap assortment spring, slides on the M3 stud)
tensionSpringOD = 5;
tensionSpringFreeLength = 20;
tensionSpringWire = 0.4;
tensionSpringCoils = 10;        // total coils
// - knob (heat-set insert, threads on the stud)
tensionKnobDiam = 14;
tensionKnobHeight = 12;
// - yarn guides, bent from soft wire
guideWireDiam = 2.2;
guideLoopID = 5;                // inside diameter of the guide loops
// - take-up springs (music wire rods)
antennaWireDiam = 2;
// free length above the head: a 500 mm rod minus the socket in the head and
// the sleeve of the tip (about 20 mm of tip deflection per 10 g of pull)
antennaLength = 460;
antennaTilt = 20;               // forward from vertical, degrees
antennaSplay = 6;               // outwards from vertical, degrees

railDepth = 8;
railHeight = 8; // ???
xOffset = 16.5;
//vCamScrews = [[34-xOffset, -90.25, 0],[58-xOffset, -74.25, 0],[86-xOffset,-90.25, 0]];

echo(needleSlotHeight);

assert(insertDiameter > screwDiam, "insertDiameter must be larger than the clearance hole");



