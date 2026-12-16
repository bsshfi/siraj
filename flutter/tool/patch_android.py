"""يضبط مشروع الأندرويد اللي يولّده `flutter create` (يشتغل في GitHub Actions بعد الإنشاء).
- اسم التطبيق: سراج | Siraj
- مفتاح التوقيع التجريبي الثابت (نفس مفتاح النسخ السابقة) عشان يتثبّت فوقها
- صلاحية محرك الكلام (TTS) للأندرويد 11+
آمن لو انعاد تشغيله أكثر من مرة."""
import os, re, shutil
A = os.path.join(os.path.dirname(__file__), '..', 'android')
man = os.path.join(A, 'app', 'src', 'main', 'AndroidManifest.xml')
s = open(man, encoding='utf-8').read()
s = re.sub(r'android:label="[^"]*"', 'android:label="سراج | Siraj"', s, count=1)
if 'RecognitionService' not in s:
    q2 = '<intent><action android:name="android.speech.RecognitionService"/></intent>'
    s = s.replace('<queries>', '<queries>\n        ' + q2, 1) if '<queries>' in s else s.replace('</manifest>', '    <queries>' + q2 + '</queries>\n</manifest>')
if 'TTS_SERVICE' not in s:
    q = '<intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>'
    s = s.replace('<queries>', '<queries>\n        ' + q, 1) if '<queries>' in s else s.replace('</manifest>', '    <queries>' + q + '</queries>\n</manifest>')
if 'android.permission.INTERNET' not in s:
    s = s.replace('<application', '<uses-permission android:name="android.permission.INTERNET"/>\n    <application', 1)
# الإشعارات المجدولة (تذكير وقت القصة): الصلاحيات + مستقبلات flutter_local_notifications (تبقى بعد إعادة التشغيل)
for perm in ['android.permission.POST_NOTIFICATIONS', 'android.permission.RECEIVE_BOOT_COMPLETED', 'android.permission.VIBRATE', 'android.permission.RECORD_AUDIO']:
    if perm not in s:
        s = s.replace('<application', f'<uses-permission android:name="{perm}"/>\n    <application', 1)
if 'ScheduledNotificationReceiver' not in s:
    rc = '''        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
'''
    s = s.replace('</application>', rc + '    </application>', 1)
# تطبيق أطفال بدون إعلانات: نشيل صلاحية معرّف الإعلانات لو أضافتها أي مكتبة
if 'xmlns:tools' not in s:
    s = s.replace('<manifest ', '<manifest xmlns:tools="http://schemas.android.com/tools" ', 1)
if 'permission.AD_ID' not in s:
    s = s.replace('<application', '<uses-permission android:name="com.google.android.gms.permission.AD_ID" tools:node="remove"/>\n    <application', 1)
open(man, 'w', encoding='utf-8').write(s)

shutil.copy(os.path.join(os.path.dirname(__file__), 'siraj-test.keystore'), os.path.join(A, 'app', 'siraj-test.keystore'))
g = os.path.join(A, 'app', 'build.gradle.kts')
t = open(g, encoding='utf-8').read()
if 'siraj-test.keystore' not in t:
    block = '''    signingConfigs {
        create("siraj") {
            storeFile = file("siraj-test.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
    }

    buildTypes {'''
    t = t.replace('    buildTypes {', block, 1)
    t = t.replace('signingConfig = signingConfigs.getByName("debug")', 'signingConfig = if (System.getenv("SIRAJ_PLAY") == "1") signingConfigs.getByName("upload") else signingConfigs.getByName("siraj")')
if 'create("upload")' not in t:
    t = t.replace('        create("siraj") {', '''        create("upload") {
            storeFile = file("upload.jks")
            storePassword = System.getenv("SIRAJ_KEYSTORE_PASSWORD") ?: ""
            keyAlias = System.getenv("SIRAJ_KEY_ALIAS") ?: ""
            keyPassword = System.getenv("SIRAJ_KEY_PASSWORD") ?: ""
        }
        create("siraj") {''', 1)
# مكتبة الإشعارات تحتاج core library desugaring
if 'isCoreLibraryDesugaringEnabled' not in t:
    t = re.sub(r'compileOptions\s*\{', 'compileOptions {\n        isCoreLibraryDesugaringEnabled = true', t, count=1)
if 'desugar_jdk_libs' not in t:
    if re.search(r'^dependencies\s*\{', t, re.M):
        t = re.sub(r'^dependencies\s*\{', 'dependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")', t, count=1, flags=re.M)
    else:
        t += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")\n}\n'
open(g, 'w', encoding='utf-8').write(t)
print('✓ android patched')

# ⬛ Edge-to-edge (أندرويد ١٥): MainActivity يفعّل enableEdgeToEdge لكل إصدارات أندرويد (تنبيه Play)
import glob, urllib.request
T = os.path.dirname(os.path.abspath(__file__))
for _ma in glob.glob(os.path.join(A, 'app', 'src', 'main', 'kotlin', '**', 'MainActivity.kt'), recursive=True):
    _pkg = re.search(r'^package\s+([\w.]+)', open(_ma, encoding='utf-8').read(), re.M).group(1)
    open(_ma, 'w', encoding='utf-8').write(f'''package {_pkg}

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {{
    override fun onCreate(savedInstanceState: Bundle?) {{
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }}
}}
''')
_g = os.path.join(A, 'app', 'build.gradle.kts')
_t = open(_g, encoding='utf-8').read()
if 'androidx.activity:activity-ktx' not in _t:
    if re.search(r'^dependencies\s*\{', _t, re.M):
        _t = re.sub(r'^dependencies\s*\{', 'dependencies {\n    implementation("androidx.activity:activity-ktx:1.9.3")', _t, count=1, flags=re.M)
    else:
        _t += '\ndependencies {\n    implementation("androidx.activity:activity-ktx:1.9.3")\n}\n'
    open(_g, 'w', encoding='utf-8').write(_t)

# 🔒 سياسة الخصوصية داخل التطبيق: آخر نسخة من الموقع (فرع main) — والتطبيق يحدّثها بنفسه لما يكون فيه إنترنت
_pv = os.path.join(T, '..', 'assets', 'brand', 'privacy.html')
try:
    _r = urllib.request.urlopen('https://raw.githubusercontent.com/bsshfi/siraj/main/privacy.html', timeout=20).read()
    open(_pv, 'wb').write(_r)
except Exception as _e:
    print('تحذير: ما قدرت أجيب الخصوصية من main، أستخدم النسخة المحلية', _e)
    shutil.copy(os.path.join(T, '..', '..', 'privacy.html'), _pv)
print('✓ edge-to-edge + privacy')
