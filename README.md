<div align="center">
  <img src="https://raw.githubusercontent.com/kage-industries/kage/main/apps/kage/ios/Runner/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="Kage logo" width="128" />
  <img src="https://avatars.githubusercontent.com/openjdk" alt="OpenJDK logo" width="128" />
  <h1>OpenJDK for Kage</h1>
</div>

This is the Java inside [Kage](https://github.com/kage-industries/kage), a manga reader for
Android and iOS. Kage uses it to run its server,
[kagedesk-server](https://github.com/kage-industries/kagedesk-server).

It is a fork of [OpenJDK 25](https://github.com/openjdk/jdk25u) that runs inside an Android app,
on Android 8 or newer. It has only the modules that the server needs. It is not an official
OpenJDK build.

## Changes

The `master` branch is an OpenJDK release plus our changes:

- [`android/build.sh`](android/build.sh) builds Java for Android and packs the modules.
- [`android.yml`](.github/workflows/android.yml) runs it on GitHub.
- In the source, the changes are behind `__BIONIC__`, the name of Android's C library, or behind
  `OPENJDK_TARGET_LIBC` in the makefiles.

## License

The license is the same as OpenJDK's, the [GNU General Public License version 2](LICENSE) with the
Classpath Exception.
