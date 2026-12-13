# Release signing (R40)

The release is signed with my own upload key (alias `upload`, kept outside the repo; `android/key.properties` is gitignored).

`keytool -printcert -jarfile app-arm64-v8a-release.apk` prints "Not a signed jar file": keytool reads only the old v1 (JAR) signature, and with minSdk >= 24 Gradle signs with v2 only. The check is apksigner:

`apksigner verify --print-certs -v build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (version 1.1.0+2):

```
(Verified using v2 scheme: true, certificate DN: CN=Bekarys Sharipbay, ...)
```
