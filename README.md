# Caffeinate

Caffeinate is a macOS menu bar app that keeps your Mac awake.

## Installation

Download the ZIP from the [latest release](https://github.com/nikstar/Caffeinate/releases/latest), extract it, and move Caffeinate to Applications. The universal app runs on Intel and Apple silicon Macs with macOS 15.7 or later.

Choose **Launch at Login** from the Caffeinate menu to start the app when you sign in. If macOS requests approval, select the item to open Login Items in System Settings. Caffeinate preserves its state across launches.

Starting with version 1.4, choose **Check for Updates…** in the menu to install future releases. Update checks are manual. To view diagnostics in Console, filter by the subsystem `me.nikstar.Caffeinate`.

## Building from source

Open `Caffeinate.xcodeproj` in Xcode 26 or later and build the Caffeinate scheme. Xcode resolves the pinned Sparkle package.

## Publishing a release

Use a Mac with the shipping Apple Developer team signed into Xcode, access to Developer ID signing and notarization, and GitHub CLI access to this repository. Sparkle’s Ed25519 private key is stored in the maintainer’s Keychain under the account `me.nikstar.Caffeinate`. Back it up securely. Existing installations trust the corresponding public key in `Caffeinate/Info.plist`.

1. Set the marketing version with `./scripts/set-version.sh 1.5`, or use `--patch`, `--minor`, or `--major`. The helper also increments the internal build number Sparkle uses to order updates.
2. Add the release notes to `Documentation/Releases/<version>.md`. Commit the changes and push the release commit to `master`.
3. Run `./scripts/release-macos.sh` at the release commit. It archives both architectures, submits the app to Apple using the Xcode account, and packages the stapled app and checksum in `dist/release/`. If Apple is still processing, run the printed `--resume` command once the submission is accepted. To use a stored notarytool profile, pass `--notary-profile NAME`.
4. Run `./scripts/create-github-release.sh --release-dir <release-directory> --notes-file Documentation/Releases/<version>.md`. The helper assesses the app from the ZIP with Gatekeeper, signs and verifies the Sparkle feed and archive, then publishes the ZIP, checksum, and feed together. For version 1.5, the release title is **Caffeinate 1.5** and the tag is `v1.5`.

To verify a download, place the ZIP and checksum in the same directory and run `shasum -a 256 -c Caffeinate-<version>-macos.zip.sha256`.
