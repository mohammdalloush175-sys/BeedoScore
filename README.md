# Beedo Score — حاسبة نقاط بيدو

تطبيق Flutter عربي سريع ومصمم للاستخدام بيد واحدة لحساب نقاط لعبة الورق **«بيدو»** كبديل رقمي للورقة والقلم.

- **صفحة التحميل الرسمية:** [mohammd-apps.web.app/apps/beedo-score/](https://mohammd-apps.web.app/apps/beedo-score/)
- **المنصات المدعومة:** Android (`APK`) + iOS (`IPA` غير موقّع للـ Sideloading) + معاينة Flutter Web
- **اللغة:** عربي 100% (RTL) بخط `Cairo` وأرقام ثابتة العرض (`tabularFigures`)

## تقسيم المشروع والمنصات (Android vs iOS)
| المنصة | المجلد داخل المستودع | ملف الإصدار على GitHub Releases | طريقة البناء |
|---|---|---|---|
| **الكود المشترك** | `lib/` و`test/` | مشترك لكلا المنصتين | Flutter / Dart |
| **Android** | `android/` | `Beedo-Score.apk` (موقّع رسمياً) | محلياً عبر `flutter build apk --release` |
| **iOS (iPhone)** | `ios/` | `Beedo-Score-iOS.ipa` (غير موقّع) | تلقائياً على `macos-latest` عبر `.github/workflows/build-ios-ipa.yml` |

> **تثبيت نسخة الآيفون (`Beedo-Score-iOS.ipa`):** ملف `.ipa` مجاني وغير موقّع (بدون حساب Apple Developer مدفوع)، ويمكن تثبيته على الآيفون عبر **Sideloadly** أو **AltStore** أو **SideStore**.

## أبرز المميزات
- إعداد سريع للجلسة مع حفظ تلقائي لأسماء اللاعبين وترتيبهم بالسحب وإفلات.
- محرك نقاط نقي (`GameEngine`) يضمن التحويل الصفري الدقيق للنقاط (`Zero-Sum`) بما في ذلك حالة **النقطة الأخيرة مع الدبل ×2**.
- دعم الانسحاب المؤقت من الجولة (`انسحاب`) دون خسارة نقاط، وتتبع فائز الدق السابق بالتاج الذهبي.
- معاينة فورية للتغيرات (`+4`, `-2`, `-1`, `0`) قبل اعتماد الجولة، وسجل جولات كامل مع التراجع الذكي حتى بعد الإقصاء أو نهاية المباراة.
- وضع ليلي زمردي فاخر ووضع نهاري متناسق، مشاركة التطبيق (ملف `APK` على أندرويد / شاشة المشاركة الأصلية للرابط على آيفون)، قوانين بيدو داخل التطبيق، وفحص التحديثات عبر بوابة تطبيقات محمد.

## البناء والاختبار
```bash
flutter pub get
flutter analyze
flutter test

# Android Release APK (يستخدم مفتاح التوقيع المحلي غير المرفوع على Git)
flutter build apk --release

# iOS Unsigned IPA (يُبنى تلقائياً عبر GitHub Actions على macOS)
flutter build ios --release --no-codesign
```

---
Developed by Mohammd Alloush
