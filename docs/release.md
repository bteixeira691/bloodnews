# Release Checklist

Release target: **macOS 15+ arm64**. Linux and Windows are experimental and are not covered by the signed release procedure.

## Before tagging

1. Confirm the repository is in the intended visibility state and that identity/metadata is final:
   - `packaging/macos/Info.plist` bundle identifier and copyright
   - `LICENSE` copyright holder
   - Git author metadata and README links
2. Update `APP_VERSION` in `model.blood` (and any release notes).
3. Ensure no local files are staged or tracked:
   ```sh
   git status --short
   ```
   Never publish `config.toml`, `news.db`, `secrets/`, `.env*`, `dist/`, or screenshots containing personal data.
4. Run the full local verification:
   ```sh
   scripts/verify.sh
   ```
5. Run secret scanning locally (optional but recommended; CI runs it):
   ```sh
   tools/gitleaks dir --config .gitleaks.toml --no-banner --redact --verbose .
   tools/gitleaks git --config .gitleaks.toml --no-banner --redact --verbose .
   ```

## Build and sign

Prerequisites:

- Blood toolchain `0.0.25`
- Xcode Command Line Tools
- Developer ID Application certificate in the login keychain
- Notarization credentials stored once in Keychain:
  ```sh
  xcrun notarytool store-credentials bloodnews-notarize
  ```
  (`notarytool` prompts for the app-specific password; do not pass or store it in repository settings.)

Build:

```sh
CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_PROFILE="bloodnews-notarize" \
REQUIRE_SIGNED=1 REQUIRE_NOTARIZED=1 \
scripts/package-macos.sh
```

The script builds, ad-hoc or Developer-ID signs, notarizes, staples, and writes:

- `dist/Bloodnews.app`
- `dist/bloodnews-<version>-macos-<arch>.zip`

## Verify the artifact

```sh
codesign --verify --deep --strict --verbose=2 dist/Bloodnews.app
spctl -a -vv dist/Bloodnews.app
xcrun stapler validate dist/Bloodnews.app
dist/Bloodnews.app/Contents/MacOS/bloodnews --version
```

Test the ZIP on a clean macOS machine (no development toolchain) by downloading it, right-clicking Open, and confirming Gatekeeper accepts it.

## Publish

1. Produce SHA-256 checksums for the ZIP.
2. Create a signed tag and GitHub release containing the ZIP, checksums, and release notes.
3. Confirm CI on the release commit is green, including the secret-scan step.
4. Keep the repository private until the identity and release notes are final; make it public only after confirming no personal or internal data should be removed.
