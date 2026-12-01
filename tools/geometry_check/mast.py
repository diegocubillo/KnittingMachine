"""Yarn tension mast checks (SCAD/modules/mast_coords.scad and the mast parts).

- the base touches neither the needlebed nor the back cover, sits level with
  the bottom of the needlebed, and stands clear of the carriage;
- plastic around the heat-set inserts: needlebed (base screws), base and head
  (tube set screws), head (studs, take-up spring set screws) and knob;
- the yarn path: rear guide -> washers -> front guide -> take-up spring eye
  must clear the head and the knobs, and pass the stud inside the flat part
  of the washers;
- the take-up spring rods must clear the knobs;
- the knob must stay threaded on the stud over the whole spring travel;
- spring force and take-up spring stiffness (information).

The head is checked in its own frame (origin on the tube axis, at the top of
the tube) and only on the right side: the left side is its mirror image.
"""
import numpy as np
from shapely.geometry import Point, Polygon

from meshsec import load_stl, section

YARN_D = 1.0                # yarn diameter used for the clearance tests
YARN_CLEARANCE_MIN = 0.5    # mm around the yarn
ENGAGEMENT_MIN = 3.0        # mm of stud thread in the knob insert
CARRIAGE_CLEARANCE_MIN = 1.0
AXES = {'x': [0, 1, 2], 'y': [1, 0, 2], 'z': [2, 0, 1]}


def cut(T, axis, c):
    """Section with the plane <axis> = c, in the other two coordinates (in order)."""
    return section(T[..., AXES[axis]], c)


def polys(g):
    if g is None or g.is_empty:
        return []
    return [g] if g.geom_type == 'Polygon' else [p for p in g.geoms if p.geom_type == 'Polygon']


def hole_wall(T, axis, centre, planes, hole_d):
    """Smallest plastic wall around a round hole of diameter hole_d along `axis`,
    over the given planes. None if the hole is not found (open or missing)."""
    walls = []
    for c in planes:
        g = cut(T, axis, c)
        found = None
        for p in polys(g):
            for i, h in enumerate(p.interiors):
                if Polygon(h).contains(Point(centre)):
                    found = (p, i)
        if found is None:
            return None
        p, i = found
        h = p.interiors[i]
        hp = Polygon(h)
        d_eq = 2 * np.sqrt(hp.area / np.pi)
        if abs(d_eq - hole_d) > 0.3:         # merged with another hole or a cavity
            return None
        others = [p.exterior] + [r for j, r in enumerate(p.interiors) if j != i]
        walls.append(min(h.distance(o) for o in others))
    return min(walls)


def inside(T, pts):
    """Points inside the closed mesh T (ray parity along +x, slightly skewed)."""
    pts = np.asarray(pts, float)
    d = np.array([1.0, 1e-4, 2e-4])
    v0, v1, v2 = T[:, 0], T[:, 1], T[:, 2]
    e1, e2 = v1 - v0, v2 - v0
    h = np.cross(d, e2)
    a = np.einsum('ij,ij->i', e1, h)
    ok = np.abs(a) > 1e-12
    v0, e1, e2, h, a = v0[ok], e1[ok], e2[ok], h[ok], a[ok]
    f = 1.0 / a
    res = np.zeros(len(pts), bool)
    for k in range(0, len(pts), 256):
        P = pts[k:k + 256]
        s = P[:, None, :] - v0[None]
        u = f * np.einsum('pij,ij->pi', s, h)
        q = np.cross(s, e1[None])
        v = f * np.einsum('j,pij->pi', d, q)
        t = f * np.einsum('ij,pij->pi', e2, q)
        hit = (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 0)
        res[k:k + 256] = hit.sum(1) % 2 == 1
    return res


def tube_points(a, b, r, step=0.5, n=12):
    """Points on a tube of radius r around the segment a-b (and on its axis)."""
    a, b = np.asarray(a, float), np.asarray(b, float)
    L = np.linalg.norm(b - a)
    w = (b - a) / L
    u = np.cross(w, [0, 0, 1] if abs(w[2]) < 0.9 else [1, 0, 0])
    u /= np.linalg.norm(u)
    v = np.cross(w, u)
    out = []
    for s in np.linspace(0, L, max(2, int(L / step) + 1)):
        c = a + s * w
        out.append(c)
        for k in range(n):
            t = 2 * np.pi * k / n
            out.append(c + r * (np.cos(t) * u + np.sin(t) * v))
    return np.array(out)


def free_radius(meshes, a, b, radii=(0.5, 1.0, 1.5, 2.0, 3.0)):
    """Largest radius in `radii` of a tube around a-b that misses every mesh
    (0 if even the axis hits)."""
    best = 0.0
    for r in (0.0,) + tuple(radii):
        P = tube_points(a, b, r)
        if any(inside(T, P).any() for T in meshes):
            return best
        best = r
    return best


def rot_x(t):
    c, s = np.cos(np.radians(t)), np.sin(np.radians(t))
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def rot_y(t):
    c, s = np.cos(np.radians(t)), np.sin(np.radians(t))
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def run(files, mast, params, carriage_files):
    m = mast
    res = {'values': {}, 'rows': []}
    V = res['values']

    def row(name, value, ok, note='', warn=False):
        res['rows'].append((name, value, 'ok' if ok else ('warn' if warn else 'FAIL'), note))

    base = load_stl(files['mastBase'])
    head = load_stl(files['mastHead'])
    knob = load_stl(files['tensionKnob'])
    bed = load_stl(files['needlebedMast'])
    cover = load_stl(files['backCover'])

    # --- base against the needlebed, the back cover and the carriage
    xs = np.linspace(base[..., 0].min() + 0.3, base[..., 0].max() - 0.3, 25)
    ov = 0.0
    for x in xs:
        gb = cut(base, 'x', x)
        for other in (bed, cover):
            go = cut(other, 'x', x)
            if gb is not None and go is not None:
                ov = max(ov, gb.intersection(go).area)
    row('mast base: overlap with needlebed / back cover', f'{ov:.3f} mm2', ov < 0.01)
    dz = base[..., 2].min() - bed[..., 2].min()
    row('mast base: bottom level with needlebed bottom', f'{dz:+.2f} mm', abs(dz) < 0.05)
    cy = max(load_stl(f)[..., 1].max() for f in carriage_files)
    above = base[base[..., 2].max(axis=1) > 0.0]     # the part of the base at carriage height
    gap = above[..., 1].min() - cy
    V['carriage_back_y'] = cy
    row('mast base: clearance behind the carriage', f'{gap:.2f} mm', gap >= CARRIAGE_CLEARANCE_MIN,
        f'carriage back face at y = {cy:.2f}')

    # --- inserts
    wmin = m['insert_wall_min']
    idd = m['insert_d']

    def insert_row(name, T, axis, centre, face, direction, depths=(0.5, 3.0, 5.0)):
        planes = [face + direction * d for d in depths]
        w = hole_wall(T, axis, centre, planes, idd)
        if w is None:
            row(f'insert wall: {name}', None, False, 'hole not found or merged with another cut')
        else:
            row(f'insert wall: {name}', f'{w:.2f} mm', w >= wmin, f'min {wmin}')

    for p in m['base_screws']:
        insert_row(f'needlebed, mast base screw x={p[0]:.1f}', bed, 'y', (p[0], p[2]), 0.0, -1)
    p = m['base_set_screw']
    insert_row('mast base, tube set screw', base, 'y', (p[0], p[2]), p[1], -1)
    p = m['head_set_screw']
    insert_row('mast head, tube set screw', head, 'y', (p[0], p[2]), p[1], -1)
    insert_row('mast head, stud', head, 'z', (m['stud_x'], 0.0), m['pedestal_top_z'], -1)
    insert_row('tension knob', knob, 'z', (0.0, 0.0), m['knob_h'], -1)
    # take-up spring set screw: head mesh in the frame of the rod
    R = rot_y(np.degrees(np.arcsin(m['antenna_dir'][0]))) @ rot_x(
        np.degrees(np.arctan2(-m['antenna_dir'][1], m['antenna_dir'][2])))
    head_rod = (head - np.array(m['antenna_base'])) @ R
    insert_row('mast head, take-up spring set screw', head_rod, 'x',
               (0.0, m['antenna_set_screw_axial']), m['antenna_boss_r'], -1, depths=(1.5, 3.0, 4.5))

    # --- stud, washers and yarn
    off = m['yarn_x'] - m['stud_x']
    ry = YARN_D / 2
    row('yarn to stud', f'{off - m["stud_d"]/2 - ry:.2f} mm', off - m['stud_d']/2 - ry >= 0.2,
        f'yarn {off:.2f} mm from the stud axis')
    row('yarn inside the flat of the washers', f'{m["washer_flat"]/2 - off - ry:.2f} mm',
        m['washer_flat']/2 - off - ry >= 0)

    # knob on the stud
    top_free = m['knob_bottom_free'] + m['knob_h']
    eng = min(m['insert_length'], m['stud_top_z'] - (top_free - m['insert_length']))
    row('knob thread engagement, spring free', f'{eng:.2f} mm', eng >= ENGAGEMENT_MIN,
        f'stud M3x{m["stud_length"]:g}')
    top_solid = m['knob_bottom_solid'] + m['knob_h']
    V['stud_above_knob_solid'] = m['stud_top_z'] - top_solid
    k = m['spring_rate']
    travel = m['spring_free'] - m['spring_solid']
    V['spring_rate'] = k
    row('spring force range (info)', f'0..{k * travel:.2f} N', True,
        f'{k:.3f} N/mm, {k * 0.5:.3f} N per knob turn, {travel:.1f} mm travel ({travel / 0.5:.0f} turns)')

    # yarn path (right side, head frame)
    yz, yx, ly = m['yarn_z'], m['yarn_x'], m['guide_loop_y']
    rear, front = np.array([yx, ly, yz]), np.array([yx, -ly, yz])
    base_pt, d = np.array(m['antenna_base']), np.array(m['antenna_dir'])
    eye = base_pt + m['antenna_length'] * d
    knobs = {}
    for name, zb in (('free', m['knob_bottom_free']), ('solid', m['knob_bottom_solid'])):
        knobs[name] = knob + np.array([m['stud_x'], 0, zb])
    cone_dir = np.array([0, 0.5, -1]) / np.linalg.norm([0, 0.5, -1])
    # between the washers the yarn lies on the bottom washer: that stretch is
    # not tested
    we = np.array([0, m['washer_od'] / 2 + 0.5, 0])
    segs = [('cone -> rear guide', rear + 60 * cone_dir, rear),
            ('rear guide -> washers', rear, np.array([yx, 0, yz]) + we),
            ('washers -> front guide', np.array([yx, 0, yz]) - we, front),
            ('front guide -> take-up spring eye', front, eye)]
    for name, a, b in segs:
        r = free_radius([head] + list(knobs.values()), a, b)
        row(f'yarn clear: {name}', f'{r - ry:.1f} mm', r - ry >= YARN_CLEARANCE_MIN,
            'free space around the yarn (steps of 0.5)')
    # take-up spring rods against the knobs (from the top of their sockets)
    a = base_pt + (m['antenna_set_screw_axial'] + 9.5) * d
    r = free_radius(list(knobs.values()), a, eye)
    row('take-up spring clear of the knobs', f'{r - m["antenna_d"]/2:.1f} mm', r - m['antenna_d']/2 >= 1.0)
    # knob against the head at its lowest
    hit = inside(head, knobs['solid'].reshape(-1, 3)).sum()
    row('knob clear of the head (spring solid)', f'{hit} vertices inside', hit == 0)

    # take-up spring stiffness (cantilever, music wire E = 206 GPa)
    E, dd, L = 206000.0, m['antenna_d'], m['antenna_length']
    I = np.pi * dd ** 4 / 64
    defl = {F: F * L ** 3 / (3 * E * I) for F in (0.1, 0.2)}
    V['antenna_deflection'] = defl
    row('take-up spring deflection (info)', f'{defl[0.1]:.0f} mm', True,
        f'tip deflection for 10 gf of yarn pull ({defl[0.2]:.0f} mm for 20 gf); '
        f'{dd:g} mm wire, {L:g} mm long')
    V['eye'] = eye.tolist()
    res['geom'] = dict(head=head, knob=knobs['free'], rear=rear, front=front, eye=eye, base_pt=base_pt,
                       bed=bed, base=base, mast=m)
    return res


def plot(path, res):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    from shapely.geometry import MultiPolygon
    G = res['geom']
    m = G['mast']
    fig, axs = plt.subplots(1, 3, figsize=(18, 6.5))

    def draw(ax, g, fc, ec='k', alpha=0.6):
        for p in polys(g) if not isinstance(g, MultiPolygon) else list(g.geoms):
            x, y = p.exterior.xy
            ax.fill(x, y, fc=fc, ec=ec, alpha=alpha, lw=0.6)
            for h in p.interiors:
                x, y = h.xy
                ax.fill(x, y, fc='white', ec=ec, lw=0.6)

    # 1: head plan at the yarn height, with washers and yarn
    ax = axs[0]
    draw(ax, cut(G['head'], 'z', m['yarn_z'] + 0.6), '#7aa6d6')
    for sx in (-1, 1):
        ax.add_patch(plt.Circle((sx * m['stud_x'], 0), m['washer_od'] / 2, fc='none', ec='grey', ls='--'))
        ax.add_patch(plt.Circle((sx * m['stud_x'], 0), m['washer_flat'] / 2, fc='none', ec='grey', ls=':'))
        ax.add_patch(plt.Circle((sx * m['stud_x'], 0), m['stud_d'] / 2, fc='grey'))
        ax.add_patch(plt.Circle((sx * m['stud_x'], 0), 7, fc='none', ec='orange'))
        for sy in (-1, 1):
            ax.add_patch(plt.Circle((sx * m['yarn_x'], sy * m['guide_loop_y']), m['guide_loop_r'],
                                    fc='none', ec='k', lw=2))
        ax.plot([sx * m['yarn_x']] * 2, [m['guide_loop_y'], -m['guide_loop_y']], 'r-', lw=1)
        e = G['eye']
        ax.plot([sx * m['yarn_x'], sx * e[0]], [-m['guide_loop_y'], e[1]], 'r-', lw=1)
    ax.set_title(f'head, plan at z = {m["yarn_z"] + 0.6:.1f} (yarn red; front down)')
    ax.set_aspect('equal')
    ax.set_xlim(-50, 50)
    ax.set_ylim(-35, 30)

    # 2: head side section through the right stud
    ax = axs[1]
    draw(ax, cut(G['head'], 'x', m['stud_x']), '#7aa6d6')
    draw(ax, cut(G['knob'], 'x', m['stud_x']), 'orange')
    ax.plot([m['guide_loop_y'], -m['guide_loop_y']], [m['yarn_z']] * 2, 'r-')
    ax.add_patch(plt.Rectangle((-m['washer_od'] / 2, m['pedestal_top_z']), m['washer_od'],
                               2 * m['washer_t'], fc='grey'))
    ax.plot([0, 0], [m['stud_head_z'], m['stud_top_z']], 'k-', lw=3)
    ax.set_title(f'head, section x = {m["stud_x"]:.1f} (right stud, front left)')
    ax.set_aspect('equal')
    ax.invert_xaxis()

    # 3: needlebed back face section through the base inserts
    ax = axs[2]
    draw(ax, cut(G['bed'], 'y', -3.0), '#c8a070')
    ax.set_title('needlebed, section y = -3 (base screw inserts)')
    ax.set_aspect('equal')
    ax.set_ylim(-25, 5)
    fig.tight_layout()
    fig.savefig(path, dpi=110)
    plt.close(fig)


def add_rows(res, add):
    for name, value, status, note in res['rows']:
        add(name, value, status, note)


def main():
    """Mast checks alone, on this repo (renders cached in .geometry_check/)."""
    import os
    import sys
    import scad
    repo = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
    cache = os.path.join(repo, '.geometry_check')
    log = lambda msg: print(msg, file=sys.stderr, flush=True)  # noqa: E731
    tree = scad.tree_from_dir(repo, cache)
    carriage = ['backPlate', 'yarnCarrierCover', 'yarnFeeder', 'stripperPlate', 'tCam', 'tPointer', 'tensionLock']
    files = scad.render_all(tree, scad.MAST_PARTS + ['backCover'] + carriage, log=log)
    info = scad.probe(tree)
    res = run(files, info['mast'], info['params'], [files[p] for p in carriage])
    out = os.path.join(cache, 'report')
    os.makedirs(out, exist_ok=True)
    plot(os.path.join(out, 'mast.png'), res)
    w = max(len(r[0]) for r in res['rows'])
    for name, value, status, note in res['rows']:
        print(f'{status:4s}  {name:{w}s}  {value!s:>12s}  {note}')
    sys.exit(1 if any(r[2] == 'FAIL' for r in res['rows']) else 0)


if __name__ == '__main__':
    main()
