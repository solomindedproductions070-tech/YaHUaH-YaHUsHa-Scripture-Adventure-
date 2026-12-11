"""Install Godot 4.4.1 Android template with in-app OCR and OS speech/camera intents."""
import pathlib,zipfile,os,shutil
root=pathlib.Path(__file__).resolve().parent
android=root/"android"
build=android/"build"
template=pathlib.Path.home()/".local/share/godot/export_templates/4.4.1.stable/android_source.zip"
build.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(template) as z:
    z.extractall(build)
(android/".build_version").write_text("4.4.1.stable\n")
(build/".gdignore").touch()
(build/"gradlew").chmod(0o755)
manifest=build/"AndroidManifest.xml"
s=manifest.read_text()
assert "</application>" in s
s=s.replace("</application>",'''<meta-data android:name="org.godotengine.plugin.v2.ScriptureProof" android:value="com.godot.game.ScriptureProof" />
        <provider android:name="com.godot.game.ScriptureCaptureProvider" android:authorities="${applicationId}.scriptureproof" android:exported="false" android:grantUriPermissions="true">
            <meta-data android:name="android.support.FILE_PROVIDER_PATHS" android:resource="@xml/scripture_capture_paths" />
        </provider>
    </application>''')
manifest.write_text(s)
res=build/"res/xml"
res.mkdir(parents=True,exist_ok=True)
(res/"scripture_capture_paths.xml").write_text('<paths xmlns:android="http://schemas.android.com/apk/res/android"><cache-path name="scripture_capture" path="scripture_capture/"/></paths>')
dst=build/"src/com/godot/game/ScriptureProof.java"
dst.parent.mkdir(parents=True,exist_ok=True)
shutil.copyfile(root/"v16_android/ScriptureProof.java",dst)
(dst.parent/"ScriptureCaptureProvider.java").write_text("package com.godot.game;\npublic final class ScriptureCaptureProvider extends androidx.core.content.FileProvider {}\n")
gradle=build/"build.gradle"
gradle.write_text(gradle.read_text()+'\ndependencies { implementation "com.google.mlkit:text-recognition:16.0.1" }\n')
print("V16_ANDROID_TEMPLATE_OK")
