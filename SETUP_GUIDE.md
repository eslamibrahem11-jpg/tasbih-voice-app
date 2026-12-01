# دليل تشغيل المشروع داخل GitHub Codespaces (من الـ iPad Pro)

## 1. تشغيل المشروع في Codespaces
1. افتح مستودع `tasbih-voice-app` على GitHub واضغط **Code > Codespaces > Create codespace on main**.
2. اسحب ملف `tasbih_voice_app.zip` جوه قائمة الملفات في Codespaces على الشمال.
3. افتح الـ Terminal واكتب الأوامر دي بالترتيب:

```bash
flutter create . --org com.tasbih.app
unzip -o tasbih_voice_app.zip
flutter pub get
```

## 2. إضافة أذونات المايك والموقع والاهتزاز

### أندرويد (`android/app/src/main/AndroidManifest.xml`)
أضف السطور دي قبل `<application>`:
```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.VIBRATE"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

### آيفون (`ios/Runner/Info.plist`)
أضف المفاتيح دي جوه `<dict>`:
```xml
<key>NSMicrophoneUsageDescription</key>
<string>يحتاج التطبيق للمايكروفون للاستماع للتسبيح وعدّه تلقائياً.</string>
<key>NSSpeechRecognitionUsageDescription</key>
<string>يحتاج التطبيق للتعرف على الصوت لحساب الأذكار بدون لمس الشاشة.</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>يحتاج التطبيق لموقعك لحساب مواقيت الصلاة واتجاه القبلة بدقة.</string>
```

## 3. تفعيل الـ Scoreboard المباشر مع أصحابك (Supabase)
1. اعمل مشروع مجاني على [Supabase](https://supabase.com).
2. افتح **SQL Editor** وانسخ فيه محتوى ملف `supabase/schema.sql` واضغط **Run**.
3. انسخ `Project URL` و `anon public key` وحطهم في `lib/core/config/supabase_config.dart`.

## 4. استخراج ملف APK للأندرويد (Codemagic)
ارفع التعديلات بـ:
```bash
git add .
git commit -m "Add complete Tasbih Voice Flutter app"
git push
```
واربط المستودع بـ [Codemagic](https://codemagic.io) — ملف `codemagic.yaml` جاهز وهيبنيلك الـ APK تلقائياً.
