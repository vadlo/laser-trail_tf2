# toon_rocket_trails — Laser Trail Edition

TF2 particle mod: rocket (and related) trails rendered as **continuous cylindrical laser beams** — a solid bright core plus a translucent coloured glow.

- Version: **1.0.2**
- Replaces: `particles/rockettrail.pcf`, `particles/rockettrail_dx80.pcf`
- Uses: `effects/softglow` (TF2 built-in round glow) for round cylindrical cross-section.

## What changed

All trail particle systems in `rockettrail.pcf` (normal / critical / sentry / airstrike / underwater / halloween / pyrovision rockets, flare-gun trails, scorch-shot trails, heal-shot, bullet/tranq trails) now draw a dense stream of round glowing sprites that merge into a continuous cylindrical beam:

- **Solid bright core** (radius ~2.2, high alpha) — unbroken line along the whole trail.
- **Translucent glow** (radius ~5.0, low alpha, additive) — coloured halo in team colour.
- 300 sprites/s + overlap → no visible individual particles; round sprites → cylindrical cross-section.
- Red / blue variants follow the game's team selection (critical rockets, flare gun, scorch shot).
- Neutral (white-blue) laser for team-agnostic trails (TF2 uses one system for both teams there).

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

Based on the `toon_rocket_trails` mod (transformers_devastation / toon particle set). Laser trail rework v1.0.2.
