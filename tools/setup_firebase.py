"""ينسخ google-services.json إلى android/app ويفعّل إضافة Google Services (ملفات Kotlin DSL)."""
import re
import shutil
import sys
from pathlib import Path

PLUGIN = "com.google.gms.google-services"
VERSION = "4.4.4"


def add_line(path: Path, line: str) -> None:
    """يضيف السطر في آخر كتلة plugins، بعد إضافة أندرويد."""
    text = path.read_text(encoding="utf-8")
    if PLUGIN in text:
        return
    new_text, count = re.subn(
        r"^(plugins\s*\{.*?)^\}",
        lambda m: f"{m.group(1)}    {line}\n}}",
        text,
        count=1,
        flags=re.MULTILINE | re.DOTALL,
    )
    if count != 1:
        sys.exit(f"لم أجد كتلة plugins في {path}")
    path.write_text(new_text, encoding="utf-8")


def main() -> None:
    source = Path("google-services.json")
    if not source.is_file():
        sys.exit("google-services.json غير موجود في المجلد الرئيسي")
    shutil.copy(source, "android/app/google-services.json")
    add_line(Path("android/settings.gradle.kts"), f'id("{PLUGIN}") version "{VERSION}" apply false')
    add_line(Path("android/app/build.gradle.kts"), f'id("{PLUGIN}")')
    print("تم حقن إعدادات Firebase")


if __name__ == "__main__":
    main()
