# خط المصحف

ضع هنا ملف الخط العثماني (واحد فقط يكفي):

- `UthmanicHafs.ttf`  (خط مجمع الملك فهد - رواية حفص)، أو
- `AmiriQuran.ttf`    (خط Amiri Quran - رخصة OFL)

بعد نسخ الملف:

1. افتح `pubspec.yaml` وأزل علامة `#` من كتلة `fonts:` (اسم العائلة `UthmanicHafs`).
2. إن استخدمت AmiriQuran فاجعل `family: UthmanicHafs` كما هو، وغيّر اسم الملف فقط
   (الكود يطلب العائلة `UthmanicHafs`؛ الاسم داخل pubspec هو ما يهم، لا اسم الملف).
3. نفّذ `flutter pub get`.

إلى أن يُضاف الملف يعمل التطبيق بخط النظام الافتراضي دون أي خطأ.
