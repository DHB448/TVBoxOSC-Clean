#!/usr/bin/env bash
# Clean-up patch applied to the upstream TVBoxOS source before building.
set -euo pipefail

cd TVBoxOSC

echo "=== 1. Remove high-risk permissions from ALL module manifests ==="
for m in $(find . -name AndroidManifest.xml -not -path './build/*'); do
    for perm in REQUEST_INSTALL_PACKAGES ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION \
                SYSTEM_ALERT_WINDOW READ_PHONE_STATE RECORD_AUDIO \
                RECEIVE_BOOT_COMPLETED MOUNT_UNMOUNT_FILESYSTEMS GET_TASKS; do
        sed -i "/android.permission.${perm}/d" "$m"
    done
done

echo "=== 2. Ensure no telemetry / update SDK dependencies ==="
sed -i '/com.tencent.bugly/d; /umeng/d; /montain/d; /leanplum/d; /getui/d; /jpush/d' app/build.gradle

echo "=== 2b. Remove built-in EPG / logo data and default external endpoints ==="
printf '{"epgs": []}\n' > app/src/main/assets/epg_data.json
sed -i 's#http://epg\.51zmt\.top:8000/api/diyp/?ch={name}\&date={date}#http://127.0.0.1/api/diyp/?ch={name}\&date={date}#g' \
    app/src/main/java/com/github/tvbox/osc/ui/activity/LivePlayActivity.java
sed -i 's#http://home\.jundie\.top:81/xwalk/maven2/#http://127.0.0.1/xwalk/maven2/#g' \
    app/src/main/java/com/github/tvbox/osc/util/XWalkUtils.java
echo "epg_data.json:" && cat app/src/main/assets/epg_data.json
grep -n "DEFAULT_EPG_ADDRESS" app/src/main/java/com/github/tvbox/osc/ui/activity/LivePlayActivity.java
grep -n "crosswalk-apks" app/src/main/java/com/github/tvbox/osc/util/XWalkUtils.java

echo "=== 3. Patch Chaquopy Windows-only python path ==="
if [ -f pyramid/build.gradle ]; then
    sed -i '/buildPython.*python\.exe/d' pyramid/build.gradle
fi
echo "" > local.properties

echo "=== 4. Inject our own signing config (v1 + v2 + v3) ==="
cp "${GITHUB_WORKSPACE}/.github/workflows/clean_osc.p12" app/clean_osc.p12
python3 - <<'PY'
p = "app/build.gradle"
s = open(p, encoding="utf-8").read()
block = """    signingConfigs {
        clean {
            storeFile file('clean_osc.p12')
            storeType 'PKCS12'
            storePassword '123456'
            keyAlias 'cleanosc'
            keyPassword '123456'
            v1SigningEnabled true
            v2SigningEnabled true
            enableV3Signing true
        }
    }
"""
assert "signingConfigs" not in s, "signingConfigs already present"
assert "    defaultConfig {" in s
s = s.replace("    defaultConfig {", block + "    defaultConfig {", 1)
# release build type: add signingConfig clean
import re
m = re.search(r"(\s*release\s*\{)([^}]*)(\})", s)
assert m, "release block not found"
s = s[:m.start()] + m.group(1) + m.group(2) + "\n            signingConfig signingConfigs.clean\n        }" + s[m.end():]
open(p, "w", encoding="utf-8").write(s)
print("signingConfig injected")
PY

echo "=== 5. Build metadata ==="
grep -n "applicationId\|signingConfig\|clean_osc" app/build.gradle | head -20
grep -n "uses-permission" app/src/main/AndroidManifest.xml

echo "=== 6. Apply YSCA TV (影视仓 6.1.9) UI overlay ==="
OVERLAY="${GITHUB_WORKSPACE}/overlay"
test -f "$OVERLAY/app_icon.png"
for d in hdpi xhdpi xxhdpi xxxhdpi; do
    cp "$OVERLAY/app_icon.png" "app/src/main/res/drawable-$d/app_icon.png"
done
cp "$OVERLAY"/drawable/*.png app/src/main/res/drawable/
cp "$OVERLAY/values/strings.xml" app/src/main/res/values/strings.xml
cp "$OVERLAY/layout/activity_home.xml" app/src/main/res/layout/activity_home.xml
grep -n "app_name" app/src/main/res/values/strings.xml

