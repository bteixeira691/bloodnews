# Security Policy

## Supported versions

| Version | Platform | Support |
| --- | --- | --- |
| 0.1.x | macOS 15+ arm64 | Supported; current v0.1.0 asset is ad-hoc signed until Developer ID notarization is configured |
| 0.1.x | Linux | Experimental, unsigned source builds |
| 0.1.x | Windows | Experimental, unsupported packaging |

## Reporting a vulnerability

Please report security issues privately using GitHub's **Security → Report a vulnerability** advisory form for this repository. Do not open a public issue containing tokens, credentials, personal data, or reproduction steps that require a secret.

Include the affected version, platform, a minimal description, and steps to reproduce without including real credentials. You should receive an acknowledgement within 72 hours.

## Secret handling model

- bloodnews reads API credentials only from environment variables or `<config>/bloodnews/secrets/credentials.toml` (mode `0600` inside a `0700` directory). Tokens are never stored in `config.toml`.
- The secrets directory must be a real directory and the secrets file must be a regular file with owner-only permissions. Symlinks and looser permissions are rejected or tightened.
- Secret writes use an owner-only temporary file created at `0600` before content is written.
- The desktop API-token field renders only bullets in both the visible display and the accessibility text field. It supports caret/selection editing, select-all, paste, delete/backspace, and undo/redo, blocks copy/cut of plaintext, stores the value only in app state while editing, and clears it on save, cancel, close, or successful edit completion.
- Child processes receive explicit allowlisted environments:
  - Browser openers: desktop/session paths only; no credentials.
  - `gh auth token`: GitHub config paths and runtime paths only.
  - AI CLIs: runtime paths plus known provider/auth variables needed by the provider; never bloodnews API credentials, cloud provider secrets, or inherited OpenCode config/permission overrides.
  - OpenCode additionally receives only the controlled read-only agent configuration.
- Prompts are passed to AI CLIs on stdin, never in argv. Error messages redact URL userinfo and query strings.
- No telemetry or analytics are sent. Network requests are limited to enabled feed sources, article/image fetching for opened stories, GitHub API calls for GitHub stories/browsing, the opt-in paid X API, and the selected AI CLI.

## Release security checks

Releases are expected to pass:

- `blood check --all-errors`
- `blood test`
- GitHub Actions secret scanning with gitleaks
- The macOS packaging, signing, and notarization checks in [docs/release.md](docs/release.md)

If you discover a leaked credential in the repository or release artifacts, treat it as compromised and rotate it immediately in addition to reporting it.
