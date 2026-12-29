# Java for Android

This fork builds a small OpenJDK 25 that runs inside an Android app, on Android 8 or newer.
[Kage](https://github.com/kage-industries/kage) uses it to run the Suwayomi server. It is not
an official OpenJDK build.

The `android` branch is an OpenJDK release tag plus our changes:

- `android/build.sh` configures and builds Java, then packs the modules Kage needs.
- `.github/workflows/android.yml` runs it, and makes a release for each `android-*` tag.
- In the source, the changes are behind `__BIONIC__`, the name of Android's C library, or
  behind `OPENJDK_TARGET_LIBC` in the makefiles.

To move to a new version, rebase the branch onto the new `-ga` tag from
[openjdk/jdk25u](https://github.com/openjdk/jdk25u), and update the version in `build.sh` and
in the workflow.

The license is the same as OpenJDK's: GPL version 2 with the Classpath Exception, in
[LICENSE](../LICENSE).
