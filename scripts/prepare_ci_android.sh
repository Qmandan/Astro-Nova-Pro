#!/usr/bin/env bash
set -euo pipefail
# Generate platform scaffolding in a separate folder to preserve application sources.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
flutter create --no-pub --platforms=android --org com.astronovapro --project-name astro_nova_pro "$tmp/app"
if [ ! -d android ]; then cp -a "$tmp/app/android" android; fi
python3 - <<'PY'
from pathlib import Path
p=Path('android/app/src/main/AndroidManifest.xml')
s=p.read_text(); s=s.replace('<application','<uses-permission android:name="android.permission.INTERNET" />\n    <application',1) if 'android.permission.INTERNET' not in s else s
p.write_text(s.replace('android:label="astro_nova_pro"','android:label="Astro Nova Pro"'))
# Align the old vendored plugin with the generated Flutter Android toolchain.
p=Path('vendor/sweph/android/build.gradle'); s=p.read_text(); import re
s=re.sub(r'buildscript\s*\{.*?\n\}', '', s, count=1, flags=re.S)
s=s.replace('compileSdkVersion 31','compileSdkVersion 35').replace('ndkVersion "21.1.6352462"','ndkVersion "27.0.12077973"').replace('minSdkVersion 16','minSdkVersion 24')
p.write_text(s)
# API 24 provides the 32-bit large-file stdio functions required by Swiss Ephemeris.
p=next(Path('android/app').glob('build.gradle*')); s=p.read_text()
s,n=re.subn(r'minSdk(?:Version)?\s*(?:=\s*)?(?:flutter\.minSdkVersion|\d+)', 'minSdk = 24' if p.suffix=='.kts' else 'minSdkVersion 24', s, count=1)
assert n==1, 'Could not set Android minimum SDK'
p.write_text(s)
PY
