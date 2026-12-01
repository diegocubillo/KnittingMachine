include<../modules/mast_coords.scad>;

// Eye at the tip of a take-up spring (music wire rod) of the yarn tension
// mast (print 2). A flat spiral: the yarn is slid in from the outside along
// the spiral gap and ends up in the middle, where it cannot jump out. The
// rod goes into the sleeve (glue it). Print flat, as it is.
//
// Frame: eye centre at the origin, rod along -y (the rod axis is in the
// plane of the eye, so the yarn runs through the eye sideways as it turns
// over the tip, from the front guide up to the tip and down to the carriage).

antennaTipEye = 4;          // free space in the middle of the eye
antennaTipBand = 1.8;       // width of the spiral band
antennaTipGap = 1.0;        // spiral gap the yarn is slid through
antennaTipTurns = 1.3;
// 5: leaves 1.3 mm of plastic over the hole of a 2 mm rod
antennaTipThickness = 5;
// rounding of all the edges, so the yarn slides over the spiral instead of
// rubbing on a square edge (at most half the band width and the thickness)
antennaTipEdgeRadius = 0.8;
antennaTipSleeve = 14;      // length of the rod hole

antennaTip();

function antennaTipPitch() = antennaTipBand + antennaTipGap;
function antennaTipRin(t) = antennaTipEye/2 + antennaTipPitch() * t / 360;
function antennaTipOuterR() = antennaTipRin(360 * antennaTipTurns) + antennaTipBand;
// where the sleeve joins the spiral (inner turn, pointing along -y)
function antennaTipSleeveTopY() = -antennaTipRin(270) - antennaTipBand/2;
// position of the rod tip in this frame
function antennaTipRodEnd() = [0, antennaTipSleeveTopY() - 2, antennaTipThickness/2];
// point at radius r, angle t (0 along +x, counter-clockwise)
function antennaTipPt(r, t) = r * [cos(t), sin(t)];

module antennaTipSpiral2D() {
    tmax = 360 * antennaTipTurns;
    n = ceil(tmax / 6);
    ts = [for (i = [0:n]) tmax * i / n];
    union() {
        polygon(concat([for (t = ts) antennaTipPt(antennaTipRin(t), t)],
                       [for (i = [n:-1:0]) antennaTipPt(antennaTipRin(ts[i]) + antennaTipBand, ts[i])]));
        // round ends
        for (t = [0, tmax]) translate(antennaTipPt(antennaTipRin(t) + antennaTipBand/2, t))
            circle(d = antennaTipBand, $fn = 20);
    }
}

module antennaTip() {
    sd = antennaWireDiam + 0.3;         // rod hole
    sw = max(antennaTipThickness, sd + 2.4);
    y1 = antennaTipSleeveTopY();
    y0 = y1 - antennaTipSleeve - 2;
    r = antennaTipEdgeRadius;
    assert(r < antennaTipBand / 2 && r < antennaTipThickness / 2, "antennaTipEdgeRadius too large");
    difference() {
        // shrink the outline and the thickness by r, then grow it back with a
        // ball: every edge (also the spiral ends and the gap) gets radius r
        minkowski() {
            translate([0, 0, r]) linear_extrude(antennaTipThickness - 2 * r)
            offset(delta = -r) union() {
                antennaTipSpiral2D();
                // sleeve
                translate([-sw/2, y0]) square([sw, y1 - y0 + antennaTipBand/2]);
            }
            sphere(r = r, $fn = 16);
        }
        translate([0, y0 - 0.01, antennaTipThickness/2]) rotate([-90, 0, 0])
            cylinder(h = antennaTipSleeve + 0.01, d = sd, $fn = 20);
    }
}
