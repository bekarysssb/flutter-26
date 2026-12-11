# Practice 14 — notes

## Level 1 — Version

`version: 1.0.0+1` in `pubspec.yaml`:

- `1.0.0` is the **versionName** (iOS: `CFBundleShortVersionString`). It is for **people**: it appears in the store listing and on the About screen, and follows semver (major.minor.patch).
- `+1` is the **versionCode** (iOS: `CFBundleVersion`). It is for the **store**: an integer that decides which build is newer. It **must go up on every upload**, or the store rejects the upload. The versionName may stay the same.

Experiment: I hard-coded `versionCode = 1` in Gradle and bumped pubspec to `+3`. About still showed `(1)`, which is the third-upload rejection from the lecture. I reverted to `flutter.versionCode`.

**Why the phone shows `(2002)` and not `(2)`:** with `--split-per-abi` Flutter adds `1000 × ABI number` to the versionCode, so each per-ABI APK gets its own code (armeabi-v7a = 1, arm64-v8a = 2, x86_64 = 4). `1.0.1+2` becomes versionCode **2002** in the arm64 APK, 1002 in v7a and 4002 in x86_64. A store can then serve the right APK per device, and every split still increases when pubspec's `+N` goes up. `-P force-version-code-ignoring-abi=true` would turn this off.

**My own mistake, kept as a lesson:** I first bumped only the build number (`1.0.0+2`) and published the release titled `1.0.1+2`, so the phone showed `1.0.0 (2002)`. The title and the binary disagreed. I fixed pubspec to `1.0.1+2`, rebuilt and replaced the APK on the release. Always check the About screen on the installed file, not the release page.

## Level 2 — Signing key

- Keystore: `~/upload-keystore.jks` (outside the repo), alias `upload`.
- Backup location: google drive package (e.g. Google Drive / USB stick — never the password).

`keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk` prints **"Not a signed jar file"**. keytool only reads the old v1 (JAR) signature, and with minSdk >= 24 Gradle signs with v2 only. The real check is apksigner:

`apksigner verify --print-certs -v build/app/outputs/flutter-apk/app-release.apk`:

```
Verified using v1 scheme (JAR signing): false
Verified using v2 scheme (APK Signature Scheme v2): true
Number of signers: 1
V2 Signer: certificate DN: CN=Bekarys Sharipbay, OU=kbtu, O=kbtu, L=Kz, ST=ALA, C=KZ
V2 Signer: certificate SHA-256 digest: 1cb3876ee79483e266da833201d017598ac86a751ec7e9f06e414ed32bc0d95f
V2 Signer: key algorithm: RSA
V2 Signer: key size (bits): 2048
```

Signed with my upload key, not "Android Debug".

**If I had committed the key and `key.properties`:** a classmate could sign their own APK with my `applicationId` and my key. Android would accept it as an *update* of my app and install it over mine with all its data. On the store they could upload "my" next version.

**Play App Signing:** Google keeps the real app signing key, and my key becomes only an *upload key*. If the upload key leaks or is lost, I ask Google to reset it. Users' devices never see the upload key, so a leak does not let anyone ship an update to them.

**Scrubbing a file from history** (deleting it in a new commit is not enough, because it stays in history):

```
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all
```

After that the key still counts as leaked: generate a new one / reset the upload key.

## Level 3 — Environments

**Why the developer host switch can't use `fromEnvironment`:** `String.fromEnvironment` is a compile-time constant. Its value is baked into the binary at build time, so the app cannot change it at runtime. A tester switching hosts on a device needs a runtime value, so it lives in `shared_preferences` and is read at startup (`AppConfig.load`).

**Why it must never be in a release:** any user could point the app at an arbitrary server: a fake backend, a phishing host that collects tokens, or traffic interception. It also exposes internal hosts. The tile is behind `if (kDebugMode)`, which is a `const false` in release, so the tile and the code reading the stored override are tree-shaken out. `AppConfig.load(allowOverride: kDebugMode)` also ignores a stored value in release.

Break-it result: a release built **without** the env file uses the default host. If that default had been `10.0.2.2:8080` (the emulator's alias for the laptop), a real phone would show the Offline view. About shows `local · 10.0.2.2:8080`, which explains it in one line.

## Level 5 — Release

| Build | Size |
|---|---|
| `app-arm64-v8a-release.apk` (split per ABI, obfuscated) | 16.0 MB |
| `app-armeabi-v7a-release.apk` | 13.3 MB |
| `app-x86_64-release.apk` | 17.4 MB |
| `app-release.apk` (fat, all ABIs, no split) | 46.8 MB |
| `app-debug.apk` | 152.3 MB |

The arm64 release is ~9.5× smaller than debug. Debug ships the Dart VM with JIT, the kernel snapshot for hot reload, debugging and service-protocol support, unminified code, and all ABIs. Release is AOT-compiled machine code, tree-shaken (icons 1.6 MB → 2 KB), R8-minified, and with `--split-per-abi` holds only one CPU architecture. The fat `app-release.apk` (46.8 MB) shows the split alone saves about two thirds.

**Without symbols** an obfuscated crash log shows only addresses and meaningless names, e.g. `#00 abs 000000000063a1c4 virt ... _kDartIsolateSnapshotInstructions+0x...`, with no file or line. With the archived symbols:

```
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

turns it back into `package:users/week14/...dart:LINE`. Symbols are per build, so they are archived next to the APK they belong to.

`.aab` vs `.apk`: `app-release.aab` is for Play Console only. Google builds per-device APKs from it, so it cannot be installed on a phone directly.
