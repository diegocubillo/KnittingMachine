include<../modules/mast_coords.scad>;

// Press to bend the rim of the tension washers (optional: flat washers also
// work). Put an M3 screw through the die, the washer and the punch, and
// squeeze them in a vice: the outer tensionWasherFlare mm of the washer is
// bent by tensionWasherFlareAngle. Fit the washers with the bent rims away
// from each other, so the yarn is led in between them. Print both parts as
// they are, solid (100 % infill).

washerPressDiam = tensionWasherOD + 10;
washerPressBase = 6;

washerPressDie();
translate([washerPressDiam + 5, 0, 0]) washerPressPunch();

// cone of the die: flat top of tensionWasherFlatDiam(), then the rim slope
module washerPressCone() {
    rf = tensionWasherFlatDiam()/2;
    r1 = washerPressDiam/2;
    h = (r1 - rf) * tan(tensionWasherFlareAngle);
    cylinder(h = h, r1 = r1, r2 = rf, $fn = 80);
}

function washerPressConeHeight() =
    (washerPressDiam/2 - tensionWasherFlatDiam()/2) * tan(tensionWasherFlareAngle);

module washerPressDie() {
    difference() {
        union() {
            cylinder(h = washerPressBase, d = washerPressDiam, $fn = 80);
            translate([0, 0, washerPressBase]) washerPressCone();
        }
        translate([0, 0, -1]) cylinder(h = 50, d = screwDiamSm, $fn = 30);
    }
}

// the punch: the die cone as a hollow. Facing the die, with the washer in
// between, it stands off the die by the washer thickness (measured square to
// the slope).
module washerPressPunch() {
    h = washerPressBase + washerPressConeHeight();
    difference() {
        cylinder(h = h, d = washerPressDiam, $fn = 80);
        translate([0, 0, h + 0.01]) rotate([180, 0, 0]) washerPressCone();
        translate([0, 0, -1]) cylinder(h = h + 2, d = screwDiamSm, $fn = 30);
    }
}
