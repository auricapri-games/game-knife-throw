"""Generate sprites for Knife Throw — halloween palette.

Outputs to assets/sprites/:
  - knife.png         24x90  metallic blade + dark wooden handle
  - knife_stuck.png   24x90  same knife, slightly darkened (stuck variant)
  - target.png        240x240 wooden circle target, halloween-ish concentric
                      rings + pumpkin face center

Palette (halloween, derived from lib/ds/app_colors.dart):
  primary       = #FF6B1A  orange
  secondary     = #7209B7  purple
  accent        = #39FF14  neon green
  background    = #1A0A1F
  backgroundAlt = #2D1B3D
  text          = #FFE6A7  pale gold
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

PRIMARY = (255, 107, 26, 255)
SECONDARY = (114, 9, 183, 255)
ACCENT = (57, 255, 20, 255)
BG_DARK = (26, 10, 31, 255)
BG_ALT = (45, 27, 61, 255)
TEXT_GOLD = (255, 230, 167, 255)


def _drop_shadow(img, offset=(0, 4), blur=8, color=(0, 0, 0, 140)):
    shadow = Image.new("RGBA", img.size, (0, 0, 0, 0))
    alpha = img.split()[-1]
    shadow_layer = Image.new("RGBA", img.size, color)
    shadow.paste(shadow_layer, mask=alpha)
    shadow = shadow.filter(ImageFilter.GaussianBlur(blur))
    canvas = Image.new("RGBA", img.size, (0, 0, 0, 0))
    canvas.paste(shadow, offset, shadow)
    canvas.alpha_composite(img)
    return canvas


def make_knife(out_path: Path, *, stuck: bool = False):
    w, h = 24, 90
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Blade — gradient silver tip pointing UP (y=0 is tip)
    blade_top = 4
    blade_bottom = 60
    for y in range(blade_top, blade_bottom):
        t = (y - blade_top) / (blade_bottom - blade_top)
        # tip narrow, base wide — triangle shape
        half_width = 2 + t * 8
        # silver gradient — bright in middle, darker on edges
        gray = int(220 - 40 * abs(0.5 - t) * 2)
        if stuck:
            gray = int(gray * 0.75)
        cx = w / 2
        d.rectangle(
            [cx - half_width, y, cx + half_width, y + 1],
            fill=(gray, gray, gray + 5, 255),
        )

    # Blade outline edges (thin dark lines for definition)
    d.polygon(
        [(w / 2, 4), (w / 2 - 10, 60), (w / 2 + 10, 60)],
        outline=(40, 40, 50, 255),
        width=1,
    )

    # Crossguard — metallic bar
    cg_top = 58
    cg_bot = 64
    for y in range(cg_top, cg_bot):
        gray = 180 if stuck else 210
        d.rectangle([0, y, w, y + 1], fill=(gray, gray, gray + 10, 255))

    # Handle — wooden, with grip wraps (orange/purple halloween)
    handle_top = 64
    handle_bot = 88
    handle_color = SECONDARY if not stuck else (60, 4, 95, 255)
    grip_color = PRIMARY
    for y in range(handle_top, handle_bot):
        t = (y - handle_top) / (handle_bot - handle_top)
        # taper handle slightly
        half = 5 - t * 1
        cx = w / 2
        # alternate stripes (grip wraps)
        if int((y - handle_top) / 4) % 2 == 0:
            color = handle_color
        else:
            color = grip_color
        d.rectangle([cx - half, y, cx + half, y + 1], fill=color)

    # Pommel cap
    d.ellipse([w / 2 - 5, 84, w / 2 + 5, 90], fill=ACCENT if not stuck else (30, 130, 10, 255))

    img = _drop_shadow(img, offset=(0, 2), blur=3, color=(0, 0, 0, 110))
    img.save(out_path, "PNG", optimize=True)
    print(f"Wrote {out_path} ({out_path.stat().st_size} bytes)")


def make_target(out_path: Path):
    size = 240
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    cx = cy = size / 2
    radius = size / 2 - 6

    # Outer dark wooden ring — radial gradient via concentric circles
    for r in range(int(radius), 0, -1):
        t = r / radius
        # outer brown/dark, inner orange halloween
        if t > 0.85:
            r_, g_, b_ = 40, 18, 10
        elif t > 0.65:
            # mix dark-orange to orange
            mt = (t - 0.65) / 0.20
            r_ = int(120 - mt * 80)
            g_ = int(50 - mt * 32)
            b_ = int(20 - mt * 10)
        elif t > 0.40:
            r_, g_, b_ = 255, 107, 26  # primary orange
        elif t > 0.20:
            r_, g_, b_ = 180, 50, 10
        else:
            r_, g_, b_ = 90, 5, 140  # purple bullseye
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(r_, g_, b_, 255))

    # Wood grain rings (subtle darker ovals)
    for ring_r in [radius * 0.95, radius * 0.78, radius * 0.55, radius * 0.32]:
        d.ellipse(
            [cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r],
            outline=(30, 12, 5, 90),
            width=2,
        )

    # Pumpkin face on bullseye — halloween touch
    eye_y = cy - 18
    d.polygon(
        [(cx - 26, eye_y), (cx - 12, eye_y - 12), (cx - 4, eye_y), (cx - 12, eye_y + 4)],
        fill=ACCENT,
    )
    d.polygon(
        [(cx + 4, eye_y), (cx + 12, eye_y - 12), (cx + 26, eye_y), (cx + 12, eye_y + 4)],
        fill=ACCENT,
    )
    # Mouth — jagged grin
    mouth_y = cy + 14
    teeth = []
    for i in range(7):
        x = cx - 30 + i * 10
        teeth.append((x, mouth_y))
        teeth.append((x + 5, mouth_y + 12 if i % 2 == 0 else mouth_y - 4))
    teeth.append((cx + 30, mouth_y))
    d.polygon(teeth, fill=ACCENT)

    # Outer rim highlight
    d.ellipse(
        [cx - radius - 2, cy - radius - 2, cx + radius + 2, cy + radius + 2],
        outline=(255, 230, 167, 200),
        width=3,
    )
    # Inner rim
    d.ellipse(
        [cx - radius * 0.42, cy - radius * 0.42, cx + radius * 0.42, cy + radius * 0.42],
        outline=(255, 230, 167, 180),
        width=2,
    )

    img = _drop_shadow(img, offset=(0, 6), blur=12, color=(0, 0, 0, 160))
    img.save(out_path, "PNG", optimize=True)
    print(f"Wrote {out_path} ({out_path.stat().st_size} bytes)")


def main():
    make_knife(OUT / "knife.png", stuck=False)
    make_knife(OUT / "knife_stuck.png", stuck=True)
    make_target(OUT / "target.png")


if __name__ == "__main__":
    main()
