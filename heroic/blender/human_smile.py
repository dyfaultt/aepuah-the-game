"""Two open smiles in the neutral head's original coordinate frame."""

import numpy as np


def smile(v, faces, loops,k,heroic):
    """Lift the cheeks, part the lip rings, then fit a recessed incisor strip."""
    out = v.copy()
    x, y, z = v.T
    a = np.abs(x)
    # Broad pull towards the cheekbones. Keep the jaw and nostrils fixed.
    # One corner leads the other, with a shallow contraction in depth.
    pull = np.exp(-((a-.262)/.152)**2 - ((y-6.616)/.155)**2)
    pull *= np.clip((z-1.18)/.18, 0., 1.)
    pull *= np.clip((y-6.42)/.12, 0., 1.) * np.clip((6.92-y)/.145, 0., 1.)
    spread = np.exp(-((y-6.61)/.167)**2 - (a/.425)**4)
    spread *= np.clip((z-1.235)/.135, 0., 1.)
    spread *= np.clip((y-6.43)/.12, 0., 1.) * np.clip((6.82-y)/.12, 0., 1.)
    # Wider, straighter incisor arc for Dylan J and an upward corner pull
    # on the left for Iggy. Change the cheeks with the lip rings.
    gain=(1.02 if k==0 else 1.18)*(1.17 if heroic else 1.)
    out[:, 0] += (.124 if k==0 else .149)*x*spread
    out[:, 1] += (.044 + (.017 if k==0 else -.013)*x)*pull*gain
    # Lift the middle third with the corners instead of producing a V.
    out[:,1]+=.018*spread
    out[:, 2] -= .023*pull
    cheek=np.exp(-((a-.391)/.146)**2-((y-6.961)/.211)**2)*np.clip((z-1.02)/.28,0.,1.)
    out[:,1]+=.041*cheek*gain
    out[:,2]+=.026*cheek*gain

    # Each ring starts at the upper midline and returns there via the lower
    # lip. This distinguishes the two inner rims even where they overlap.
    # Roll the vermilion inward a little as the lips stretch.
    rings = {}
    levels = ((455,.005,.007,.015), (466,.010,.014,.023),
              (467,.014,.020,.026), (509,.020,.027,.025),
              (468,.024,.032,.021), (474,.027,.036,.014),
              (520,.027,.036,.010), (537,.024,.032,.010))
    for seed, lift, drop, roll in levels:
        ids = np.asarray(loops[str(seed)], dtype=int)
        ids = np.roll(ids, -np.flatnonzero(ids == seed)[0])
        if v[ids[1], 0] < 0:
            ids = np.roll(ids[::-1], 1)
        rings[seed] = ids
        step = np.minimum(np.arange(len(ids)), len(ids)-np.arange(len(ids)))
        gap = np.clip(1.-(a[ids]/.243)**2, 0., 1.)
        out[ids, 1] += gap * gain * np.where(step < 12, lift, -drop*(1.35 if k==1 else 1.18))
        out[ids, 2] -= gap * roll

    # Continue the roll down the hidden side of the lips. Stopping at the
    # last visible loop would fold the lining outward on a broad smile.
    adjacent = {}
    for face in faces:
        for i, j in zip(face, list(face[1:])+[face[0]]):
            adjacent.setdefault(i, set()).add(j)
            adjacent.setdefault(j, set()).add(i)
    previous, ids = rings[520], rings[537]
    for fade in (.85, .52, .24, .08):
        inner = []
        for i, current in enumerate(ids):
            nxt = adjacent[current] - {previous[i], ids[i-1], ids[(i+1)%len(ids)]}
            if len(nxt) != 1:
                break
            inner.append(next(iter(nxt)))
        if len(inner) != len(ids):
            break
        previous, ids = ids, np.array(inner)
        gap = fade*np.clip(1.-(a[ids]/.243)**2, 0., 1.)
        out[ids, 1] += gap*np.where(step < 12, .024, -.032)
        out[ids, 2] -= gap*.010

    # Fit both edges from the open lips rather than a flat card. The cheek
    # occludes the outer ends. Keep a little dark space above the lower lip.
    # Eight crowns. Keep the shared contacts narrow, with room at both
    # sides of the mouth for a glimpse of the dark interior.
    edge = np.array([-.220,-.181,-.133,-.074,0.,.073,.131,.179,.219])
    profile = np.array([0.,.066,.172,.32,.50,.68,.828,.934])
    sx = np.r_[(edge[:-1,None]+np.diff(edge)[:,None]*profile).ravel(), edge[-1]]
    u = sx/.220

    def rim(seed, upper, axis):
        ring = rings[seed]
        ids = ring[np.arange(-10, 11)] if upper else ring[13:26]
        pts = out[ids]
        order = np.argsort(pts[:, 0])
        return np.interp(sx, pts[order, 0], pts[order, axis])

    roof = rim(474, True, 1)
    floor = rim(474, False, 1)
    top = rim(520, True, 1)+.004
    # Follow the dental arch with a quieter curve than the lower lip.
    # Round the corners of each incisor and give the canines a subtle cusp.
    index = np.arange(len(sx))
    contact = np.abs(index % 8 - 4)/4.
    blend = np.exp(-((index[:,None]-np.arange(4,64,8)[None,:])/3.9)**2)
    length = blend @ np.array([-.005,.002,-.004,.001,.002,-.003,.001,-.005])
    length /= blend.sum(axis=1)
    bottom = roof[32]-.059*gain+.009*u*u-.004*u-length
    bottom = np.maximum(bottom, floor+.009)+(.007+.003*u*u)*contact**4
    depth = rim(520, True, 2)
    # Smooth out the small irregularities of the labial rim before
    # fitting each convex face, bevel and recessed join.
    depth = np.polyval(np.polyfit(u, depth, 4),u)
    rows = []
    for t,bulge in [(0.,.003),(.08,.008),(.28,.011),(.56,.012),
                    (.78,.008),(.94,.003),(1.,0.)]:
        sy = bottom + (top-bottom)*t
        sz = depth - .009 + bulge*.72 - .003*contact**2 - .004*contact**6
        rows.append(np.column_stack((sx, sy, sz)).tolist())
    return out, rows
