# toon_rocket_trails — Laser Trail Edition

TF2 particle mod: rocket (and related) trails rendered as **continuous purple laser beams** — a crisp solid line plus a soft translucent halo.

- Version: **1.0.7**
- Replaces: `particles/rockettrail.pcf`, `particles/rockettrail_dx80.pcf`
- Adds: `materials/effects/trails_laser_core.vmt/.vtf`, `materials/effects/trails_laser_glow.vmt/.vtf`

## What changed

- **No more visible individual particles.** The solid line is now drawn by the rope renderer (a single strip built through consecutive trail particles), so it is continuous at any distance and any rocket speed.
- The halo is a soft additive sprite layer with a new radial-gradient texture (flat bright centre, smooth falloff) so overlapping sprites merge into one smooth glow.
- Tail: 2.0-2.4 s of flight; beam radius ~1.4 (core) and ~3.4 (halo).
- Purple colour for all trails.

## Installation

1. Copy the folder contents into your TF2 `tf/custom/<name>/` directory.
2. Remove/rename any old `toon_rocket_trails.vpk` so it does not override these files.
3. Launch TF2.

## Credits

Based on the `toon_rocket_trails` mod. Laser trail rework v1.0.7.
