aw-android
==========

[![GitHub Actions badge](https://github.com/ActivityWatch/aw-android/workflows/Build/badge.svg)](https://github.com/ActivityWatch/aw-android/actions)
[![Play Store ratings](https://PlayBadges.pavi2410.me/badge/ratings?id=net.activitywatch.android&country=us)](https://play.google.com/store/apps/details?id=net.activitywatch.android)

The official ActivityWatch app for Android: tracks app usage on your device and shows it in the same web UI as the desktop version.

Available on Google Play and F-Droid:

<a title="Get it on Google Play" href="https://play.google.com/store/apps/details?id=net.activitywatch.android">
    <img src="https://play.google.com/intl/en_us/badges/images/generic/en_badge_web_generic.png" height="80px"/>
</a>
<a title="Get it on F-Droid" href="https://f-droid.org/en/packages/net.activitywatch.android/">
    <img src="https://fdroid.gitlab.io/artwork/badge/get-it-on.png" height="80px"/>
</a>

For other platforms, see [activitywatch.net/downloads](https://activitywatch.net/downloads/).


## Usage

Install the app from the [Play Store](https://play.google.com/store/apps/details?id=net.activitywatch.android), [F-Droid](https://f-droid.org/en/packages/net.activitywatch.android/), or the [GitHub releases](https://github.com/ActivityWatch/aw-android/releases).

### For Oculus Quest

> **Note** 
> At some point a Quest system upgrade broke the ability to allow ActivityWatch access to usage stats. This can be fixed by manually assigning the needed permission using adb: `adb shell appops set net.activitywatch.android android:get_usage_stats allow`

It's available [on SideQuest](https://sidequestvr.com/#/app/201). 


## Building

To build this app you first need to build aw-server-rust (`./aw-server-rust`) and aw-webui (`./aw-server-rust/aw-webui`).

If you haven't already, initialize the submodules with: `git submodule update --init --recursive`

### Building aw-server-rust

> **Note**
> If you don't want to go through the hassle of getting Rust up and running, you can download the jniLibs from [aw-server-rust CI artifacts](https://github.com/ActivityWatch/aw-server-rust/actions/workflows/build.yml) and place them in `mobile/src/main/jniLibs` manually instead of following this section.

To build aw-server-rust you need to have Rust nightly installed (with rustup). Then you can build it with:

```sh
export ANDROID_NDK_HOME=`pwd`/aw-server-rust/NDK  # The path to your NDK
pushd aw-server-rust && ./install-ndk.sh; popd    # This configures the NDK for use with Rust, and installs the NDK if missing
env RELEASE=false make aw-server-rust             # Set RELEASE=true to build in release mode (slower build, harder to debug)
```

> **Note**
> The Android NDK will be downloaded by `install-ndk.sh` to `aw-server-rust/NDK` if `ANDROID_NDK_HOME` not set. You can create a symlink pointing to the real location if you already have it elsewhere (such as /opt/android-ndk/ on Arch Linux).

### Building aw-webui

To build aw-webui you need a recent version of node/npm installed. You can then build it with `make aw-webui`.

### Putting it all together

Once both aw-server-rust and aw-webui is built, you can build the Android app as any other Android app using Android Studio.

### Making a release

Use the **Release** workflow to bump the version, commit it, and create the
tag in one atomic step. This ensures the committed `versionName` matches the
tag (required for F-Droid, which builds from tagged source).

1. Go to **Actions → Release → Run workflow**
2. Enter the version number (e.g. `0.12.2`, without the `v` prefix)
3. Click **Run workflow**

The workflow will:
- Update `versionName` in `mobile/build.gradle`
- Commit the change to master
- Create and push tag `v{version}`
- Trigger the Build workflow (requires a `RELEASE_PAT` secret — a GitHub PAT with `repo` scope)

This will trigger a GitHub Actions workflow which will build the app and upload it to GitHub releases, and deploy it to the Play Store (including the metadata in `./fastlane/metadata/android`).

> **Note for maintainers:** Add a `RELEASE_PAT` secret (repo-scoped GitHub PAT) so
> the tag push from the Release workflow triggers the Build workflow. Without it,
> the Build workflow must be triggered manually after the tag is pushed.

### Research builds

A tag with a `-research` suffix (e.g. `v0.14.2b1-research`) is a study build:
it builds and publishes to **GitHub releases only** and is never pushed to the
Play Store. `scripts/assert-play-track.sh` resolves any `-research` tag to the
`none` track and the `release-fastlane` job skips it (fail-closed, so a
case-variant like `-Research` is also refused).

- **versionName**: the `-research` suffix is a distribution-channel marker, not
  a version component, so the Build workflow's versionName assertion strips it
  from both the tag and the committed `versionName` before comparing
  (`scripts/strip-research-suffix.sh`). A research tag `v0.14.2b1-research` is
  verified against the committed `0.14.2b1` — and a Release-workflow run with a
  `-research` input (which commits the suffixed `versionName`) also passes.
  The reverse is refused: a **plain** tag whose committed `versionName` carries
  `-research` fails the assertion, so a research-marked build can never reach
  Play production from a plain tag. Self-test:
  `scripts/strip-research-suffix.sh --self-test`.
- **F-Droid**: aw-android is [on F-Droid](https://f-droid.org/en/packages/net.activitywatch.android/),
  which builds from tagged source. Its `fdroiddata` update check
  (`UpdateCheckMode: Tags ^v[\d.]+$`) only matches plain release tags, so
  `-research` (and beta/dev) tags are ignored; keep it that way.
- **Signing**: a study needs one stable signing key for its duration so
  participants can install updates over the top of a sideloaded APK. Note that
  a future Play release may be re-signed by Play App Signing, which would break
  in-place upgrades for sideloaded installs — acceptable for a pilot that ends,
  but it should be planned for before any long-lived sideloaded distribution.

## More info

For more info, check out the main [ActivityWatch repo](https://github.com/ActivityWatch/activitywatch).

## Personal fork builds

[Download the latest personal APK](https://github.com/z2846852/aw-android/releases/latest/download/ActivityWatch-personal.apk) · [Releases](https://github.com/z2846852/aw-android/releases) · [CI](https://github.com/z2846852/aw-android/actions/workflows/build.yml)

After the first signed release is installed, open the app menu → Sync Settings → 检查并更新 / Check for updates. The shared My Kit updater downloads a matching differential patch first, reconstructs the original signed APK, verifies hash, package, version and signer, and asks Android to install it. If no suitable patch exists, it downloads the full APK. Public releases do not require a phone-side token.

The initial release from this workflow uses the same package ID (`net.activitywatch.android.debug`) as the first personal debug build, but the first debug build used an ephemeral key that was not saved. Android rejects an update signed by a different certificate. Do NOT uninstall your existing app until data has been backed up and a migration/restore has been verified. Subsequent releases must reuse the same signing key; version codes are 1000 + workflow run number.

### Build and signing

No repository-specific Actions secrets or cross-repository access token are required. The required updater sources live in `components/mykit`, and the delta generator lives in `scripts/apk_delta.py`. The source snapshot comes from My Kit commit `6d7fc5a52551b5d72ee53e6e8211da42c205c6ed`; build and release use only the current repository, public upstream submodules/dependencies and the standard automatically provided GitHub Actions token. Changes to the private My Kit repository cannot break this build. Update the snapshot deliberately and run tests.

**Personal development build only.** At the owner's explicit request, an AW-specific public development key lives in `signing/aw-public-development.p12.b64`. Anyone can sign with it; install only APKs from this repository's verified GitHub Releases. Never reuse it for another app or production distribution. The key is validated before compilation and its certificate pinned in CI; do not rotate it after the first fixed-signature release.

Trigger Build personal APK on master. CI builds Rust, Android and embedded Web UI, runs unit tests, validates signing and generates byte-exact differential assets. The first signed release is a full APK; later releases include useful patches from recent releases. No Play Store deployment. Do not use upstream Release/Rollout workflows for this fork.

## 统一检查并更新
遵循 [My Kit 更新体验规范](https://github.com/z2846852/mykit/blob/b275855f62c232a0017f39272248f9a338afa4e0/docs/update-ux.md)。本次同步 UpdateManager 单击入口及下载进度逻辑（仅更新器文件，不代表整个 SDK 快照已更新）。点击即检查、匹配差分、下载、校验并进入系统安装，不再先打开确认菜单。PAT 缺失才要求设置；Android 系统安装确认保留。当前仓库的签名、版本、附件名和原有协议不变。

### MyKit 更新器同步
更新器固定到 MyKit 6b4d60d5（见 mykit-update.lock.json）。点击检查最新发布，匹配目标哈希才复用缓存；首次授权安装来源后自动继续安装。原签名、版本和差分协议不变。保留宿主原有兼容差异。

公共组件依赖：[MyKit 快照同步规范](https://github.com/z2846852/mykit/blob/main/docs/snapshot-sync.md)。在 My Dev 的 Kit 页面查看当前组件状态。
