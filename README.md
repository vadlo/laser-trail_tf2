# toon_rocket_trails — Laser Trail Edition

TF2 particle mod: rocket (and related) trails rendered as **continuous, two-layer laser beams** — a solid thin core plus a translucent coloured glow.

- Version: **1.0.1**
- Replaces: `particles/rockettrail.pcf`, `particles/rockettrail_dx80.pcf`
- Adds: `materials/effects/trails_laser_beam.vmt` / `.vtf`

## What changed

All trail particle systems in `rockettrail.pcf` (normal / critical / sentry / airstrike / underwater / halloween / pyrovision rockets, flare-gun trails, scorch-shot trails, heal-shot, bullet/tranq trails) now draw a smooth two-layer laser beam instead of cartoon sprites/fire/bits/glow:

- **Solid thin core** (radius ~1.0, high alpha) — unbroken line along the whole trail.
- **Translucent glow** (radius ~4.2, low alpha, additive) — coloured halo in team colour.
- High emission (160/s) + subdivision 10 → no visible individual particles.
- Red / blue variants follow the game's team selection (critical rockets, flare gun, scorch shot).
- Neutral (white-blue) laser for team-agnostic trails (TF2 uses one system for both teams there).
- Material: `effects/trails_laser_beam` (custom VTF + VMT, with srgbtint overbright).

## Installation

1. Copy the folder contents into your TF2 `tf/custom/<name>/` directory, e.g.:
   ```
   tf/custom/toon_laser_trails/
     materials/...
     particles/...
   ```
   Or pack them into a `.vpk` and drop it into `tf/custom/`.
2. Remove/rename any old `toon_rocket_trails.vpk` so it doesn't override the new files.
3. Launch TF2.

## Restore original look

Keep a backup of the original `toon_rocket_trails` mod before installing.

## Credits

Based on the `toon_rocket_trails` mod (transformers_devastation / toon particle set). Laser trail rework v1.0.1.
