include<../modules/mast_coords.scad>;
use<needlebed.scad>;
use<mastBase.scad>;

// Middle needlebed of the machine: the same part as needlebed.scad, with two
// heat-set inserts in the back face for the base of the yarn tension mast
// (mastBase.scad). On a needlebed that is already printed, drill the two
// holes instead: insertDiameter, insertDepth deep, square to the back face,
// at the points that mastBaseScrewsXY() and mastBaseScrewZ() give (echoed
// below).

echo(MAST_INSERTS = [for (p = mastBaseScrewsXY()) [p[0], p[1], mastBaseScrewZ()]]);

difference() {
    needleBedPart();
    mastBaseInserts();
}
