# toon_rocket_trails — Laser Trail Edition

TF2 particle mod: rocket (and related) trails rendered as **continuous purple laser beams** — a bright solid line surrounded by a soft glow.

- Version: **1.0.8**
- Replaces: `particles/rockettrail.pcf`, `particles/rockettrail_dx80.pcf`
- Adds: `materials/effects/trails_laser_core.vmt/.vtf`, `materials/effects/trails_laser_halo.vmt`

## How the beam is built

Five rope layers (`render_rope`), drawn back to front:

| layer  | radius | colour            | alpha | blend    |
|--------|--------|-------------------|-------|----------|
| halo4  | 4.8    | 150, 60, 255      | 0.09  | additive |
| halo3  | 3.4    | 175, 85, 255      | 0.18  | additive |
| halo2  | 2.4    | 200, 115, 255     | 0.35  | additive |
| halo1  | 1.6    | 225, 150, 255     | 0.55  | additive |
| core   | 0.9    | 255, 205, 255     | 1.00  | blended  |

The rope renderer draws one continuous strip through the trail particles, so
there are no visible individual particles at any distance or rocket speed.

Emission is sparse (32 particles/s), so each strip segment spans ~35 units and
the fine per-tick jitter of the rocket is averaged out instead of being
reproduced as a wobbling line.

Tail length: 2.0-2.4 s of flight.

## Installation

1. Copy the folder contents into your TF2 `tf/custom/<name>/` directory.
2. Remove/rename any old `toon_rocket_trails.vpk` so it does not override these files.
3. Launch TF2.

## Credits

Based on the `toon_rocket_trails` mod. Laser trail rework v1.0.8.
