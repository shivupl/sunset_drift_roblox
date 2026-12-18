"""Makes the Pearl paint's texture maps (MaterialVariant HajwalaPearl).

The paint is mirror-smooth metal with no pattern, so it carries the sky and
the sun; the colour itself is moved by the game (Shared.Pearl: by the viewing
angle and by where the sun is). The maps are flat: white for the colour,
dark grey for the roughness. There is no metalness map since 2026-12-18 (the
owner: "too metallic"): it is glossy paint, not a mirror.

    python3 tools/pearl_maps.py [out_dir]

Upload the PNGs (Studio's upload_image takes http URLs: serve the folder on
127.0.0.1) and put their ids in default.project.json under
MaterialService.HajwalaPearl.

Tried 2026-12-18 and dropped, each at top graphics quality:
  * fine tilted flakes (a normal map, 5 px cells, tilt up to 14 then 6
    degrees, a faint hue per flake): sandy up close, a flat matte from the
    driving camera;
  * a mother-of-pearl colour map (low sine waves through cyan, violet, pink
    and gold, saturation 0.42, 12 studs a tile, metalness 0.6): each body
    piece is mapped from its own middle, so the hues stepped at every panel
    edge, and they never moved with the light (the owner: "its panel by
    panel... static again").
"""
import sys
from pathlib import Path

from PIL import Image

ROUGH = 20 / 255  # glossy


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else "assets/generated/paint/pearl")
    out.mkdir(parents=True, exist_ok=True)
    Image.new("RGB", (64, 64), (255, 255, 255)).save(out / "pearl_white.png")
    Image.new("RGB", (64, 64), (round(ROUGH * 255),) * 3).save(out / "pearl_roughness.png")
    print("wrote", sorted(p.name for p in out.glob("pearl_*.png")))


if __name__ == "__main__":
    main()
