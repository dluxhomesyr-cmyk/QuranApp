"""يحوّل صورة الشعار (JPG أو PNG) إلى ملفات PNG الأربعة داخل assets/branding."""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

SOURCES = ("app_icon.png.jpg", "app_icon.png", "app_icon.jpg")
SIZE = 1024


def main() -> None:
    source = next((Path(n) for n in SOURCES if Path(n).is_file()), None)
    if source is None:
        sys.exit("لم أجد صورة الشعار في المجلد الرئيسي: " + ", ".join(SOURCES))

    image = Image.open(source).convert("RGB")
    w, h = image.size
    corners = [image.getpixel(p) for p in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1))]
    background = tuple(sum(c[i] for c in corners) // 4 for i in range(3))

    side = max(w, h)
    square = Image.new("RGB", (side, side), background)
    square.paste(image, ((side - w) // 2, (side - h) // 2))
    square = square.resize((SIZE, SIZE), Image.LANCZOS)

    out = Path("assets/branding")
    out.mkdir(parents=True, exist_ok=True)
    square.save(out / "app_icon.png", "PNG")
    square.save(out / "icon_foreground.png", "PNG")
    Image.new("RGB", (SIZE, SIZE), background).save(out / "icon_background.png", "PNG")

    mask = Image.new("L", (SIZE, SIZE), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, SIZE - 1, SIZE - 1), radius=180, fill=255)
    logo = square.convert("RGBA")
    logo.putalpha(mask)
    logo.save(out / "logo.png", "PNG")
    print(f"تم توليد 4 ملفات من {source} ({w}x{h})، لون الخلفية {background}")


if __name__ == "__main__":
    main()
