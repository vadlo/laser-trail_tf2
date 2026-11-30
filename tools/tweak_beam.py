#!/usr/bin/env python3
"""Tweak the laser beam parameters of rockettrail.pcf without a particle editor.

Requires:  pip install valve-parsers

Examples
--------
  # beam 25% thinner
  python tools/tweak_beam.py --scale 0.75

  # core radius exactly 1.1 units, everything scaled around it
  python tools/tweak_beam.py --core 1.1

  # outer glow radius 5.0 units
  python tools/tweak_beam.py --glow 5.0

  # tail about 2 seconds long (rockets fly ~1100 units/s)
  python tools/tweak_beam.py --length 2.0

  # shorter + thinner + red in one go
  python tools/tweak_beam.py --length 1.5 --scale 0.8 --color 255,60,60

The script edits particles/rockettrail.pcf and particles/rockettrail_dx80.pcf
in place (a .bak copy is written next to each file the first time).
"""

import argparse
import os
import shutil
import sys

from valve_parsers.pcf import PCFFile
from valve_parsers.constants import AttributeType

ROCKET_SPEED = 1100.0  # units per second, for the length estimate


def S(b):
    return b.decode(errors="replace")


def layer_of(name):
    n = name.lower()
    if "core" in n:
        return "core"
    if "halo4" in n:
        return "halo4"
    if "halo3" in n:
        return "halo3"
    if "halo2" in n:
        return "halo2"
    if "halo1" in n:
        return "halo1"
    if "glow" in n:
        return "glow"
    return "trail"


def shade(rgb, layer):
    """Core layers are lighter than the halo layers."""
    f = {"core": 0.60, "halo1": 0.25, "glow": 0.25, "halo2": 0.12}.get(layer, 0.0)
    r, g, b = rgb[0], rgb[1], rgb[2]
    return (int(round(r + (255 - r) * f)),
            int(round(g + (255 - g) * f)),
            int(round(b + (255 - b) * f)),
            255)


def laser_systems(pcf):
    out = []
    for i, e in enumerate(pcf.elements):
        if pcf.string_dictionary[e.type_name_index] != b"DmeParticleSystemDefinition":
            continue
        n = S(e.element_name)
        if n.startswith("laser"):
            out.append((i, n, e))
    return out


def initializer(pcf, system, function_name):
    for j in system.attributes.get(b"initializers", (None, []))[1]:
        ie = pcf.elements[j]
        fn = ie.attributes.get(b"functionName")
        if fn is not None and S(fn[1]) == function_name:
            return ie
    return None


def operator(pcf, system, function_name):
    for j in system.attributes.get(b"operators", (None, []))[1]:
        ie = pcf.elements[j]
        fn = ie.attributes.get(b"functionName")
        if fn is not None and S(fn[1]) == function_name:
            return ie
    return None


def get_radius(system):
    return system.attributes.get(b"radius", (None, 1.0))[1]


def set_radius(pcf, system, value):
    system.attributes[b"radius"] = (AttributeType.FLOAT, value)
    rad = initializer(pcf, system, "Radius Random")
    if rad is not None:
        rad.attributes[b"radius_min"] = (AttributeType.FLOAT, value)
        rad.attributes[b"radius_max"] = (AttributeType.FLOAT, value)


def set_lifetime(pcf, system, lifetime_min, lifetime_max):
    life = initializer(pcf, system, "Lifetime Random")
    if life is None:
        return
    life.attributes[b"lifetime_min"] = (AttributeType.FLOAT, lifetime_min)
    life.attributes[b"lifetime_max"] = (AttributeType.FLOAT, lifetime_max)


def set_rate(pcf, system, rate):
    for j in system.attributes.get(b"emitters", (None, []))[1]:
        em = pcf.elements[j]
        if b"emission_rate" in em.attributes:
            em.attributes[b"emission_rate"] = (AttributeType.FLOAT, rate)


def set_max_particles(pcf, system, value):
    system.attributes[b"max_particles"] = (AttributeType.INTEGER, value)


def set_alpha(pcf, system, start, end=None):
    fade = operator(pcf, system, "Alpha Fade and Decay")
    if fade is None:
        return
    fade.attributes[b"start_alpha"] = (AttributeType.FLOAT, start)
    if end is not None:
        fade.attributes[b"end_alpha"] = (AttributeType.FLOAT, end)


def set_color(pcf, system, name, rgb):
    col = shade(rgb, layer_of(name))
    system.attributes[b"color"] = (AttributeType.COLOR, col)
    cr = initializer(pcf, system, "Color Random")
    if cr is not None:
        cr.attributes[b"color1"] = (AttributeType.COLOR, col)
        cr.attributes[b"color2"] = (AttributeType.COLOR, col)


def process(path, args):
    pcf = PCFFile(path).decode()
    systems = laser_systems(pcf)
    if not systems:
        print(f"  {path}: no laser_* systems found, skipped")
        return

    radii = {i: get_radius(e) for i, _, e in systems}
    core = [(i, radii[i]) for i, n, _ in systems
            if layer_of(n) == "core" and radii[i] > 0]
    widest = max(radii.values()) if radii else 1.0

    # thickness factor
    factor = 1.0
    if args.scale:
        factor = args.scale
    elif args.core and core:
        factor = args.core / core[0][1]
    elif args.glow and widest:
        factor = args.glow / widest

    # lifetime
    lifetime_min = lifetime_max = None
    if args.length:
        life = initializer(pcf, systems[0][2], "Lifetime Random")
        ratio = 1.2
        if life is not None:
            lo = life.attributes[b"lifetime_min"][1]
            hi = life.attributes[b"lifetime_max"][1]
            if lo > 0:
                ratio = max(1.0, hi / lo)
        lifetime_min = args.length
        lifetime_max = args.length * ratio

    for i, n, e in systems:
        if factor != 1.0:
            set_radius(pcf, e, round(radii[i] * factor, 3))
        if lifetime_min is not None:
            set_lifetime(pcf, e, round(lifetime_min, 3), round(lifetime_max, 3))
        if args.rate:
            set_rate(pcf, e, args.rate)
            if lifetime_max:
                set_max_particles(pcf, e, min(4000, int(args.rate * lifetime_max * 1.5)))
        if args.alpha_scale:
            fade = operator(pcf, e, "Alpha Fade and Decay")
            if fade is not None:
                cur = fade.attributes[b"start_alpha"][1]
                set_alpha(pcf, e, min(1.0, round(cur * args.alpha_scale, 3)))
        if args.color:
            set_color(pcf, e, n, args.color)

    pcf.encode(path)
    info = ", ".join(
        f"{layer_of(n)}={round(get_radius(e), 2)}" for _, n, e in systems
    )
    print(f"  {path}: {len(systems)} laser systems | {info}")


def state(path):
    """Return the parameters of every laser_* system as plain dicts."""
    pcf = PCFFile(path).decode()
    out = {"file": path, "systems": []}
    for i, n, e in laser_systems(pcf):
        life = initializer(pcf, e, "Lifetime Random")
        fade = operator(pcf, e, "Alpha Fade and Decay")
        em = e.attributes.get(b"emitters", (None, []))[1]
        rate = 0.0
        if em:
            rate = pcf.elements[em[0]].attributes.get(b"emission_rate", (None, 0.0))[1]
        out["systems"].append({
            "name": n,
            "layer": layer_of(n),
            "radius": round(get_radius(e), 3),
            "lifetime_min": round(life.attributes[b"lifetime_min"][1], 3) if life else 0.0,
            "lifetime_max": round(life.attributes[b"lifetime_max"][1], 3) if life else 0.0,
            "alpha_start": round(fade.attributes[b"start_alpha"][1], 3) if fade else 0.0,
            "alpha_end": round(fade.attributes[b"end_alpha"][1], 3) if fade else 0.0,
            "rate": round(rate, 3),
            "max_particles": e.attributes.get(b"max_particles", (None, 0))[1],
            "color": list(e.attributes.get(b"color", (None, (0, 0, 0, 0)))[1]),
        })
    if out["systems"]:
        hi = out["systems"][0]["lifetime_max"]
        out["length_units"] = round(hi * ROCKET_SPEED)
    return out


def show(path):
    pcf = PCFFile(path).decode()
    systems = laser_systems(pcf)
    print(f"{path}  ({len(systems)} laser systems)")
    if not systems:
        return
    for i, n, e in systems:
        rad = get_radius(e)
        life = initializer(pcf, e, "Lifetime Random")
        fade = operator(pcf, e, "Alpha Fade and Decay")
        em = e.attributes.get(b"emitters", (None, []))[1]
        rate = 0.0
        if em:
            rate = pcf.elements[em[0]].attributes.get(b"emission_rate", (None, 0.0))[1]
        lo = life.attributes[b"lifetime_min"][1] if life is not None else 0.0
        hi = life.attributes[b"lifetime_max"][1] if life is not None else 0.0
        a0 = fade.attributes[b"start_alpha"][1] if fade is not None else 0.0
        a1 = fade.attributes[b"end_alpha"][1] if fade is not None else 0.0
        col = e.attributes.get(b"color", (None, (0, 0, 0, 0)))[1]
        print(f"  {n:22s} radius={rad:5.2f}  life={lo:.2f}-{hi:.2f}s  "
              f"alpha={a0:.2f}->{a1:.2f}  rate={rate:5.1f}  "
              f"maxp={e.attributes.get(b'max_particles', (None, 0))[1]:4d}  color={col}")
    life = initializer(pcf, systems[0][2], "Lifetime Random")
    if life is not None:
        hi = life.attributes[b"lifetime_max"][1]
        print(f"  -> trail length ~ {hi * ROCKET_SPEED:.0f} units "
              f"({hi * ROCKET_SPEED / 39.37:.1f} m)")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--show", action="store_true", help="print the current parameters and exit")
    ap.add_argument("--json", action="store_true", help="print the current parameters as JSON and exit")
    ap.add_argument("--scale", type=float, help="multiply every layer radius (0.8 = 20%% thinner)")
    ap.add_argument("--core", type=float, help="set the core radius in units")
    ap.add_argument("--glow", type=float, help="set the widest halo radius in units")
    ap.add_argument("--length", type=float, help="trail lifetime in seconds (~1100 units/s)")
    ap.add_argument("--rate", type=float, help="emission rate, particles per second")
    ap.add_argument("--alpha-scale", type=float, help="multiply layer opacity (0.5 = half as bright)")
    ap.add_argument("--color", help="base colour as R,G,B, e.g. 255,60,60")
    ap.add_argument("--dir", default="particles", help="folder with the pcf files (default: particles)")
    ap.add_argument("--no-backup", action="store_true", help="do not write .bak copies")
    args = ap.parse_args()

    if args.color:
        args.color = tuple(int(x) for x in args.color.split(",")) + (255,)
        if len(args.color) != 4:
            sys.exit("--color must be R,G,B")

    targets = [os.path.join(args.dir, n)
               for n in ("rockettrail.pcf", "rockettrail_dx80.pcf")]
    targets = [t for t in targets if os.path.exists(t)]
    if not targets:
        sys.exit(f"no pcf files in {args.dir!r} (run from the mod folder or use --dir)")

    if args.json:
        import json
        print(json.dumps([state(t) for t in targets], ensure_ascii=False))
        return

    if args.show:
        for t in targets:
            show(t)
        return

    for t in targets:
        if not args.no_backup:
            bak = t + ".bak"
            if not os.path.exists(bak):
                shutil.copy2(t, bak)
        print(t)
        process(t, args)

    if args.length:
        print(f"\ntrail length ~= {args.length * ROCKET_SPEED:.0f} units "
              f"({args.length * ROCKET_SPEED / 39.37:.1f} m at {ROCKET_SPEED:.0f} u/s)")


if __name__ == "__main__":
    main()
