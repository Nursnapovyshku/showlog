# Release keystore (R40)

The keystore was generated for this project on 2026-12-22 with:

```bash
keytool -genkeypair -v -keystore android/app/upload-keystore.jks -storetype PKCS12 \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload \
  -dname "CN=Nursnapovyshku, OU=Student, O=KBTU, L=Almaty, C=KZ"
```

- **Kept out of Git:** `android/key.properties` (the passwords) and `android/app/upload-keystore.jks` are gitignored and have never been committed (`android/.gitignore`: `key.properties`, `**/*.jks`).
- **Signing:** `android/app/build.gradle.kts` reads `key.properties` and signs the release with the `release` config. A fresh clone without the file falls back to the debug key.
- **Backup:** both files must be copied somewhere outside the repository. Without them no update of the app can be signed.

## `keytool -printcert`

The certificate was exported with `keytool -exportcert -rfc -alias upload`, then printed:

```
$ keytool -printcert -file upload.pem
Owner: CN=Nursnapovyshku, OU=Student, O=KBTU, L=Almaty, C=KZ
Issuer: CN=Nursnapovyshku, OU=Student, O=KBTU, L=Almaty, C=KZ
Serial number: bc2f66f488215fa1
Valid from: Tue Dec 22 23:54:13 GMT+05:00 2026 until: Sat May 09 23:54:13 GMT+05:00 2054
Certificate fingerprints:
     SHA1: 8F:45:CF:00:65:4D:0E:1E:E4:70:8F:FE:9C:30:9E:0D:94:4D:5B:81
     SHA256: 25:20:06:68:9B:42:1A:EE:21:45:E3:BB:F1:CD:6F:A3:48:AF:A1:CC:FE:F5:79:4B:5B:19:B9:58:71:9D:16:42
Signature algorithm name: SHA384withRSA
Subject Public Key Algorithm: 2048-bit RSA key
Version: 3
```

## The release APK is signed with it

```
$ apksigner verify -v --print-certs app-arm64-v8a-release.apk
Verifies
Verified using v2 scheme (APK Signature Scheme v2): true
Number of signers: 1
Signer #1 certificate DN: CN=Nursnapovyshku, OU=Student, O=KBTU, L=Almaty, C=KZ
Signer #1 certificate SHA-256 digest: 252006689b421aee2145e3bbf1cd6fa348afa1ccfef5794b5b19b958719d1642
```

The SHA-256 digest is the same as the certificate fingerprint above.
`keytool -printcert -jarfile` reports "Not a signed jar file" for this APK. That is expected: Gradle signed this APK with the v2 scheme only (see the apksigner output above), and keytool reads only v1 (JAR) signatures.
