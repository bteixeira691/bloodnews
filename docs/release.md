# Release Checklist

Release targets:

- **macOS 15+ arm64** — primary supported target
- **Linux x86-64** — experimental tarball with bundled `libwgpu_native.so`
- **Windows x86-64** — experimental zip

## Before tagging

1. Confirm no local files are staged or tracked:
   ```sh
   git status --short
   ```
   Never publish `config.toml`, `news.db`, `secrets/`, `.env*`, `dist/`, or screenshots containing personal data.
2. Update `APP_VERSION` in `model.blood` and `CFBundleShortVersionString` / `CFBundleVersion` in `packaging/macos/Info.plist` together.
3. Run the full local verification:
   ```sh
   scripts/verify.sh
   ```
4. Run secret scanning locally (CI also runs it):
   ```sh
   tools/gitleaks dir --config .gitleaks.toml --no-banner --redact --verbose .
   tools/gitleaks git --config .gitleaks.toml --no-banner --redact --verbose .
   ```
5. Confirm CI is green on `main`, including the macOS, Linux, and Windows jobs.

## Automated release workflow

Pushing a tag matching `v*` runs `.github/workflows/release.yml`:

1. `macos` installs the pinned Blood toolchain, checks and tests, signs/notarizes when credentials are configured, packages `Bloodnews.app`, and uploads `bloodnews-<version>-macos-arm64.zip`.
2. `linux` installs the pinned toolchain and `wgpu-native`, checks and tests, packages the tarball, and uploads `bloodnews-<version>-linux-x86_64.tar.gz`.
3. `windows` installs the pinned toolchain, checks, packages, and uploads `bloodnews-<version>-windows-x86_64.zip`.
4. `publish` verifies the tag matches `APP_VERSION`, downloads all three archives, writes `SHA256SUMS.txt`, and creates or updates the GitHub Release.

For a **Developer ID signed and notarized macOS release**, configure these repository secrets under **Settings → Secrets and variables → Actions**:

| Secret | Value |
| --- | --- |
| `MACOS_CERTIFICATE_P12` | Base64-encoded Developer ID Application `.p12` certificate |
| `MACOS_CERTIFICATE_PASSWORD` | Password for the `.p12` file |
| `MACOS_SIGNING_IDENTITY` | Optional; exact signing identity name. If omitted, the imported identity is discovered automatically. |
| `NOTARY_KEY_P8` | Contents of an App Store Connect API key (`AuthKey_<id>.p8`) |
| `NOTARY_KEY_ID` | App Store Connect API key ID |
| `NOTARY_ISSUER` | App Store Connect issuer ID |

If `MACOS_CERTIFICATE_P12` is not configured, the workflow builds an **ad-hoc signed** macOS archive and the release notes say so explicitly. If the certificate is configured without complete notarization credentials, the macOS job fails instead of publishing an untrusted build.

The notary API key is written to a `0600` temporary file only inside the macOS job; no notarization password is passed on a command line.

## Manual signed release

Prerequisites:

- Blood toolchain `0.0.25`
- Xcode Command Line Tools
- Developer ID Application certificate in the login keychain
- Notarization credentials either stored in Keychain or available as an App Store Connect API key:
  ```sh
  xcrun notarytool store-credentials bloodnews-notarize
  ```

Build with a keychain profile:

```sh
CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_PROFILE="bloodnews-notarize" \
REQUIRE_SIGNED=1 REQUIRE_NOTARIZED=1 \
scripts/package-macos.sh
```

Or with an App Store Connect API key:

```sh
CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_KEY="$HOME/AuthKey_ABC123.p8" \
NOTARY_KEY_ID="ABC123" \
NOTARY_ISSUER="00000000-0000-0000-0000-000000000000" \
REQUIRE_SIGNED=1 REQUIRE_NOTARIZED=1 \
scripts/package-macos.sh
```

`NOTARY_APPLE_ID` + `NOTARY_TEAM_ID` remain supported for interactive local runs; `notarytool` prompts securely for the app-specific password. `NOTARY_PASSWORD` is intentionally rejected.

## Verify the artifact

```sh
codesign --verify --deep --strict --verbose=2 dist/Bloodnews.app
spctl -a -vv dist/Bloodnews.app
xcrun stapler validate dist/Bloodnews.app
dist/Bloodnews.app/Contents/MacOS/bloodnews --version
```

Test the published ZIP on a clean macOS machine (no development toolchain) by downloading it, opening it, and confirming Gatekeeper accepts it without Right-click → Open.

Verify all release downloads:

```sh
curl -fLO https://github.com/bteixeira691/bloodnews/releases/latest/download/SHA256SUMS.txt
shasum -a 256 -c SHA256SUMS.txt   # Linux: sha256sum -c SHA256SUMS.txt
```

## Security settings

Keep these enabled in GitHub repository settings:

- Dependabot alerts and Dependabot security updates
- Secret scanning
- Secret scanning push protection

`.github/dependabot.yml` keeps pinned workflow actions updated weekly. CI also runs gitleaks over the working tree and git history, with `.gitleaks.toml` limited to documented synthetic fixtures and third-party metadata.
