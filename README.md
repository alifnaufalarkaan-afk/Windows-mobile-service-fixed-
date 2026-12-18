# Windows Mobile Services (WMS) — Android MVP

This repository implements the first installable WMS architecture milestone:

- **WMS Services** is the only app the user needs to install first.
- **WMS Core** remains a separate Android package.
- A real WMS Core APK is embedded into the WMS Services APK during the build.
- WMS Services asks before installing Core, verifies the embedded package name and signing certificate, then submits it to Android's `PackageInstaller`.
- Android remains responsible for the final installation confirmation. There is no silent-install bypass.
- After installation, Services connects to Core through an exported AIDL/Binder service protected by a signature permission and an additional caller-signature check.

## Current implementation scope

Implemented in this MVP:

1. WMS Services dashboard.
2. First-run prompt with **Install WMS Core** and **Not now**.
3. Detection of the separate Core package.
4. Request for Android's "install unknown apps" permission when required.
5. Embedded APK extraction and package-name/signature verification.
6. Installation through Android `PackageInstaller`.
7. Installation result receiver, including Android's pending user-confirmation flow.
8. AIDL/Binder connection to WMS Core.
9. Signature-level Binder permission and caller package/certificate validation.
10. Eight module toggles whose values are persisted in WMS Core preferences.

Not implemented yet: Microsoft OAuth login, production backend, real push delivery, cloud storage, location features, store catalog, SDK, and GMS compatibility adapters. The account panel explicitly says Microsoft sign-in is planned; this build does not collect Microsoft credentials. Module switches currently manage persisted Core configuration only; they do not claim the service modules are already implemented.

## Build requirements

- JDK 17 or newer.
- Gradle 8.13.
- Android SDK Platform 36.
- Android SDK Build Tools 36.0.0.
- Network access for Gradle to download Android Gradle Plugin 8.13.2 and Kotlin Gradle Plugin 2.2.20 on the first build.

The project uses Android Gradle Plugin 8.13.2 and Kotlin 2.2.20.

## Build both APKs

On a machine with Android SDK and Gradle configured:

```bash
./build-wms.sh
```

The script:

1. Builds `WMS Core`.
2. Copies the real Core APK into `wms-services/src/main/assets/wms-core.apk`.
3. Builds `WMS Services` containing that APK asset.
4. Copies both APKs into `dist/`.
5. Verifies APK signatures with `apksigner` when available.

Install `dist/WMS-Services-debug.apk` first. Open it and accept the Core installation flow. The standalone `dist/WMS-Core-debug.apk` is supplied for inspection or manual recovery, but it is not the normal first-install path.

### Signing note

The build uses Gradle's local debug signing key. Core and Services built on the same machine share that debug key, which is required by the signature permission and runtime signer check. Debug APKs are for development/testing, not public production distribution. For release, configure one private release keystore shared by both Android modules; do not publish or commit that keystore.

## Android installation behavior

On Android 8.0 or newer, WMS Services may need the user to enable **Allow from this source** for WMS Services. The app then submits the Core package to Android Package Installer. Android can display an additional confirmation screen. The app cannot and does not bypass these prompts on an ordinary non-root device.

If the user chooses **Not now**, Services remains usable as a dashboard, but Core-dependent features remain unavailable. The user can install Core later from the dashboard.

## Package identities

- Services: `com.windowsmobile.wms.services`
- Core: `com.windowsmobile.wms.core`
- Binder interface: `com.windowsmobile.wms.ipc.IWmsCore`

Both modules intentionally use the same source AIDL contract and must be signed with the same certificate.

## Project layout

```text
WMS-Android/
├── android/
│   ├── wms-services/      # Main app; embeds Core APK at build time
│   └── wms-core/           # Separate engine package
├── docs/
├── build-wms.sh
├── settings.gradle.kts
└── build.gradle.kts
```
