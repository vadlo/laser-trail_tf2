# toon_rocket_trails — Laser Trail Edition

TF2 particle mod: rocket (and related) trails rendered as **thin, semi-transparent, glowing laser beams** instead of cartoon trails.

- Version: **1.0.0**
- Replaces: `particles/rockettrail.pcf`, `particles/rockettrail_dx80.pcf`
- Adds: `materials/effects/trails_laser_beam.vmt` / `.vtf`

## What changed

All trail particle systems in `rockettrail.pcf` (normal / critical / sentry / airstrike / underwater / halloween / pyrovision rockets, flare-gun trails, scorch-shot trails, heal-shot, bullet/tranq trails) now draw a single thin `render_rope` beam instead of the original cartoon sprites/fire/bits/glow:

- Radius ~2.0 (thin core), semi-transparent (alpha ~0.55), additive glow.
- Red / blue variants follow the game's team selection (critical rockets, flare gun, scorch shot).
- Neutral (white-blue) laser for team-agnostic trails (TF2 uses one system for both teams there).
- Material: `effects/trails_laser_beam` (custom VTF + VMT).

## Installation

1. Copy the whole folder contents into your TF2 `tf/custom/<name>/` directory, e.g.:
   ```
   tf/custom/toon_laser_trails/
     materials/...
     particles/...
   ```
   Or pack them into a `.vpk` and drop it into `tf/custom/`.
2. Make sure no conflicting `toon_rocket_trails.vpk` overrides it (remove/rename the old VPK if needed).
3. Launch TF2.

## Restore original look

Backups of the original PCFs are not shipped here; keep your own copy of the original `toon_rocket_trails` mod before installing.

## Credits

Based on the `toon_rocket_trails` mod (transformers_devastation / toon particle set). Laser trail rework v1.0.0.
