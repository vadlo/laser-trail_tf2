# toon_rocket_trails — Laser Trail Edition

TF2 particle mod: rocket (and related) trails rendered as **continuous cylindrical laser beams** in purple.

- Version: **1.0.3**
- Replaces: particles/rockettrail.pcf, particles/rockettrail_dx80.pcf
- Uses: effects/softglow (TF2 built-in round glow) for round cylindrical cross-section.

## What changed

All trail particle systems in ockettrail.pcf render a dense stream of round glowing sprites that merge into a continuous cylindrical beam:

- **Solid bright core** (radius ~1.47, high alpha) — unbroken line along the whole trail.
- **Translucent glow** (radius ~3.33, low alpha, additive) — purple halo.
- 300 sprites/s + overlap -> no visible individual particles; round sprites -> cylindrical cross-section.
- Purple colour for all trails.

## Installation

1. Copy the folder contents into your TF2 	f/custom/<name>/ directory.
2. Remove/rename any old 	oon_rocket_trails.vpk.
3. Launch TF2.

## Credits

Based on the 	oon_rocket_trails mod. Laser trail rework v1.0.3.
