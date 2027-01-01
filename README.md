<p align="center">
  <img src="assets/logo.svg" alt="bloodnews — Fresh AI &amp; software signal, written in Blood." width="720">
</p>

<p align="center">
  <img alt="CI" src="https://github.com/bteixeira691/bloodnews/actions/workflows/ci.yml/badge.svg">
  <img alt="Built with Blood 0.0.25" src="https://img.shields.io/badge/Blood-0.0.25-e11d48?style=flat-square">
  <img alt="macOS 15+ arm64" src="https://img.shields.io/badge/macOS-15%2B%20arm64-0b1220?style=flat-square">
  <img alt="MIT License" src="https://img.shields.io/badge/license-MIT-2ea043?style=flat-square">
</p>

**bloodnews** is a calm, native desktop news reader for AI, software, local-AI and coding links. It fetches Hacker News, Dev.to, GitHub, daily.dev, Reddit and RSS/Atom feeds (plus an opt-in paid X API source), ranks them by freshness, engagement and topic affinity, extracts full articles with native lead images, summarizes items or writes a daily brief with an installed AI CLI, and saves notes straight into an Obsidian vault.

Built entirely in [Blood](https://github.com/anomalyco/blood) on the native `pkg/ui` graphics toolkit — GPU window, layout, typography, dialogs and animations. No browser, no web view, no JavaScript.

## Screenshots

![bloodnews main workspace: ranked feed, source filters, reader with AI summary and extracted article text](docs/images/workspace.png)

*The main workspace: library and source filters on the left, ranked stories in the feed, and the reader with extracted text and an on-demand AI summary on the right. Screenshots use seeded demo data in an isolated `BLOODNEWS_HOME` — no personal data or tokens.*

### Blood theme

![bloodnews in the Blood palette](docs/images/blood-theme.png)

*The Blood easter-egg palette, with the falling/splash drop mark animating in the header.*

### First-run setup

<p align="center">
  <img src="docs/images/setup.png" alt="bloodnews setup wizard" width="650">
</p>

*A native six-step setup wizard: vault, AI provider, feeds, optional API tokens and review.*

## Highlights

- **Many sources, one calm feed** — Hacker News, Dev.to, GitHub, daily.dev, Reddit, RSS/Atom feeds, and an explicit opt-in paid X API source. No scraping, no browser session, no hidden network calls.
- **Ranked for you** — freshness, engagement and topic affinity (AI, Local AI, Coding, Web, Systems, Security, Open Source, DevTools, Hardware, Data), with star bonuses and read penalties.
- **A real reader** — article extraction strips navigation, cookie banners, footers and related-link rails; headings, lists, quotes, code and native lead images are rendered in the app.
- **AI when you ask** — summaries and daily briefs use installed local CLIs (`claude`, `gemini`, `opencode`, `codex`); nothing is sent to a model until you press a key.
- **Obsidian-native** — one key saves a story as Markdown with frontmatter, body, AI summary and source link into your vault.
- **Fast and local-first** — SQLite cache, bounded feed views, retention pruning, native GPU rendering and a small dependency footprint.
- **Private by default** — API tokens live in a `0600` secrets file or environment variables, never in `config.toml`; child CLIs run with credentials stripped from their environment.

## Download and install

### macOS (Apple silicon, macOS 15+)

Download the latest build from the [Releases page](https://github.com/bteixeira691/bloodnews/releases/latest), or run:

```sh
cd ~/Downloads
curl -fLO https://github.com/bteixeira691/bloodnews/releases/latest/download/bloodnews-0.1.1-macos-arm64.zip
curl -fLO https://github.com/bteixeira691/bloodnews/releases/latest/download/SHA256SUMS.txt
shasum -a 256 -c SHA256SUMS.txt
unzip bloodnews-0.1.1-macos-arm64.zip
mv Bloodnews.app /Applications/
open /Applications/Bloodnews.app
```

The first launch opens the setup wizard. The current `v0.1.1` build is **ad-hoc signed, not notarized** until an Apple Developer ID and notarization credentials are configured for the release workflow. If Gatekeeper warns on first launch, use **Right-click → Open** for `Bloodnews.app`; do not disable Gatekeeper globally. See [docs/release.md](docs/release.md) for the signed/notarized release procedure.

**Release targets:** macOS 15+ arm64 is the primary supported target. Each tagged release also publishes experimental Linux x86-64 and Windows x86-64 archives built from the same commit.

## Build from source

Requires the [Blood](https://github.com/anomalyco/blood) toolchain (`blood` on `PATH`; built and verified with `0.0.25`).

```sh
git clone https://github.com/bteixeira691/bloodnews.git
cd bloodnews
blood pkg fetch
blood build bloodnews.main -o bloodnews
./bloodnews
```

### macOS app bundle

```sh
scripts/package-macos.sh
open dist/Bloodnews.app
```

The script builds, bundles `Info.plist` and the app icon, ad-hoc signs for local use, and writes `dist/bloodnews-<version>-macos-<arch>.zip`. For public distribution, use a Developer ID Application certificate and notarization credentials (see [docs/release.md](docs/release.md) for the full checklist):

```sh
CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_PROFILE="notary-profile" \
REQUIRE_SIGNED=1 REQUIRE_NOTARIZED=1 \
scripts/package-macos.sh
```

Store notarization credentials once with `xcrun notarytool store-credentials <profile>` and pass the profile as `NOTARY_PROFILE`; alternatively set `NOTARY_APPLE_ID` and `NOTARY_TEAM_ID` and `notarytool` prompts securely. The script never accepts a notarization password on the command line. The release binary currently targets macOS 15+ arm64; build on the matching architecture.

### Linux tarball (experimental)

#### Install the release tarball

Linux needs a Vulkan driver and the `pkg/ui` runtime libraries (Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig, optional D-Bus). Download the latest release tarball and verify it against the published checksum:

```sh
cd ~/Downloads
curl -fLO https://github.com/bteixeira691/bloodnews/releases/latest/download/bloodnews-0.1.1-linux-x86_64.tar.gz
curl -fLO https://github.com/bteixeira691/bloodnews/releases/latest/download/SHA256SUMS.txt
sha256sum -c SHA256SUMS.txt
tar -xzf bloodnews-0.1.1-linux-x86_64.tar.gz
cd bloodnews-0.1.1-linux-x86_64
install -Dm755 bin/bloodnews ~/.local/bin/bloodnews
install -Dm755 lib/libwgpu_native.so ~/.local/lib/libwgpu_native.so
install -Dm644 share/applications/bloodnews.desktop ~/.local/share/applications/bloodnews.desktop
install -Dm644 share/icons/hicolor/256x256/apps/bloodnews.png ~/.local/share/icons/hicolor/256x256/apps/bloodnews.png
```

On Arch, install the runtime libraries with:

```sh
sudo pacman -S --needed vulkan-radeon wayland libxkbcommon libxcb freetype2 harfbuzz fontconfig dbus
```

#### Build from source

Building the Linux package needs Clang 19+, a Vulkan driver and the `pkg/ui` development packages (Wayland, XCB, xkbcommon, FreeType, HarfBuzz, Fontconfig, optional D-Bus), plus `wgpu-native` v29 for GPU rendering. `pkg/ui` requires wgpu-native headers and `libwgpu_native.so` under `/usr/local`; Arch's packages do not provide it, so unpack the release there. On Arch:

```sh
sudo pacman -S --needed clang vulkan-radeon wayland libxkbcommon libxcb \
  freetype2 harfbuzz fontconfig dbus
curl -fL https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip -o /tmp/wgpu.zip
echo "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a  /tmp/wgpu.zip" | sha256sum -c -
sudo unzip -q /tmp/wgpu.zip -d /usr/local
sudo ldconfig
scripts/package-linux.sh
```

The script builds with a temporary `BLOOD_CC` wrapper pointing at `/usr/local` (or `$WGPU_NATIVE_PREFIX`), bundles `lib/libwgpu_native.so`, the desktop entry and the icon, and writes `dist/bloodnews-<version>-linux-x86_64.tar.gz`. The binary uses the relative rpath `$ORIGIN/../lib`, so installing under `~/.local` works without touching system paths (keep `bin/` and `lib/` as siblings).

Without `wgpu-native` the build still succeeds headless (tests and `--version` work), but opening the window returns code 2.

### Windows zip (experimental)

#### Install the release zip

```powershell
cd $HOME\Downloads
curl.exe -fLO https://github.com/bteixeira691/bloodnews/releases/latest/download/bloodnews-0.1.1-windows-x86_64.zip
curl.exe -fLO https://github.com/bteixeira691/bloodnews/releases/latest/download/SHA256SUMS.txt
$expected = (Select-String -Path SHA256SUMS.txt -Pattern 'bloodnews-0.1.1-windows-x86_64.zip').Line.Split(' ')[0]
$actual = (Get-FileHash bloodnews-0.1.1-windows-x86_64.zip -Algorithm SHA256).Hash.ToLower()
if ($actual -ne $expected) { throw 'SHA-256 checksum mismatch' }
Expand-Archive bloodnews-0.1.1-windows-x86_64.zip -DestinationPath .
.\bloodnews-0.1.1-windows-x86_64\bloodnews.exe
```

#### Build from source

Requires the Windows Blood toolchain, Clang and `lld-link` plus Visual Studio Build Tools with the C++ desktop workload and a Windows SDK (the `pkg/ui` Windows shell uses Win32, Direct3D 12 and DirectWrite, with no extra runtime DLLs):

```powershell
blood pkg fetch
./scripts/package-windows.ps1
```

The script builds `bloodnews.exe`, verifies `--version`, and writes `dist/bloodnews-<version>-windows-x86_64.zip`. CI builds all three platforms on pushes to `main` and pull requests; pushing a `v*` tag runs `.github/workflows/release.yml`, rebuilds the archives, generates `SHA256SUMS.txt`, and publishes the GitHub Release.

<p align="center">
  <img src="assets/icon-256.png" alt="bloodnews app icon" width="88">
</p>

## First-run setup

A native wizard opens before the main window on first launch (or with `./bloodnews --setup`):

1. **Welcome** — overview of what will be configured, with Skip for now.
2. **Obsidian vault** — editable vault path with live validation (`directory found` / `will be created on finish`); notes go in `<vault>/news`.
3. **AI provider** — Auto (first installed CLI) or Claude, Gemini, OpenCode / OpenAI · Codex, with installed/not-installed badges. If OpenCode is selected, choose a discovered model or the CLI default.
4. **Feeds & sources** — toggle Hacker News, Dev.to, GitHub, daily.dev, Reddit, RSS/Atom, and X (Twitter — opt-in paid API).
5. **API tokens** — shows env/file status (`GITHUB_TOKEN`, `DAILY_DEV_TOKEN`, Reddit client credentials, `X_BEARER_TOKEN`) and the private secrets file path (values are never displayed). After setup, manage tokens in the app from **Accounts → API tokens** or **Sources → API tokens**.
6. **Review** — confirm all choices; Save & launch writes comment-preserving config, creates vault/notes folders if missing, and opens the main window.

Closing setup cancels launch instead of starting with defaults. If `config.toml` is malformed, start with `./bloodnews --setup`: the bad file is preserved as `config.toml.invalid` and a clean default is restored for the wizard.

### Runtime files

| Path | Purpose |
| --- | --- |
| `~/.config/bloodnews/config.toml` | Settings (theme, sources, RSS feeds, vault root, AI provider/models). **Never put API tokens here.** |
| `~/.config/bloodnews/secrets/credentials.toml` | Empty API credential template (folder `0700`, file `0600`). |
| `~/.local/share/bloodnews/news.db` | Local SQLite cache and read/star/save state. |
| `~/.cache/bloodnews/` | LLM sandbox directory. |
| SQLite `source_cursors` table | X `since_id` cursors, cached numeric user IDs, and active compliance job state. |

Set `BLOODNEWS_HOME=/some/dir` to relocate all runtime state (config, DB, cache, `secrets/`) for isolated runs. Local state directories are tightened to `0700`; DB, WAL and SHM files are `0600`.

## Using bloodnews

The window has three panes plus a status bar:

- **Header** — brand with the animated blood-drop mark, always-visible search box, AI provider/account button, Refresh, Daily brief and `? Help`.
- **Sidebar** — Library tabs (All / Unread / Starred / Saved with live counts), Sources and Topics filters, Manage sources, a Theme card, and the Obsidian vault card.
- **Feed** — scrollable ranked stories with source pill, age, unread dot, AI/star/saved markers, title and the opening excerpt of the article (or feed summary). Click a story or press Enter to open it. New stories pulse with a `NEW` badge and arrive with a toast notification.
- **Reader** — title, source/author/age/engagement/URL, Save to Obsidian, Star, AI summary/Regenerate, Delete, Open in browser, Reload, plus the GitHub repo browser for GitHub stories. Article text is extracted from the page's main content and rendered with headings, lists, quotes, code and readable spacing; the article's lead image is fetched and displayed natively above the body.
- **Daily brief** — `B` loads today's cached brief or writes a fresh one from the current feed; save it to Obsidian or regenerate.
- **Repo browser** — `e` or the GitHub repo button opens the repository tree and files through the GitHub API (no clone, nothing written to disk). Click folders/files or use Up/Back/Reload; files show line numbers and monospace code.
- **Status bar** — colored status message, source-error badge, totals and current AI provider.

### Search

Type directly in the search box, or press `/` or `⌘F` to focus it. Results update live across the current library tab, source filter and topic filter. Clear an active search with the chip's `×`, or clear text to show everything again.

### Filter by source or topic

- Click any **source** in the sidebar (`All sources`, Hacker News, Dev.to, GitHub, daily.dev, Reddit, X, `@handle` accounts, X lists, RSS feeds) to filter the feed by that source.
- Click any **topic** (`All topics`, AI, Local AI, Coding, Web, Systems, Security, Open Source, Devtools, Hardware, Data) to filter by topic.
- Active filters appear as chips in the feed header with a clickable `×`; multiple filters combine with the search query and Library tab.
- Clicking a source or topic applies that filter; use `All sources` / `All topics` or the chip's `×` to clear it. Filtered empty states offer to clear filters/search.

### Add more sources

Click **Manage** next to SOURCES in the sidebar (or the source error badge) to open the Sources dialog:

- Toggle the built-in sources on/off: Hacker News, Dev.to, GitHub, daily.dev, Reddit, X (Twitter), RSS/Atom.
- See the live status and message from the last refresh for each source.
- When X is enabled, **Check X deletions** runs or polls the Batch Compliance check described below.
- **Suggested tech sources**: one click adds a verified, high-signal feed from the research list below (Simon Willison, Hugging Face Blog, Techmeme, Ars Technica, The Verge, TechCrunch, TLDR AI, Latent Space). Already-added feeds show **Added** and are not duplicated.
- **Add an RSS/Atom feed**: type an optional name and a feed URL (for example `https://simonwillison.net/atom/everything/`), then click **Add feed**. The feed is appended as a `[[rss]]` table in `config.toml` (comments preserved), enabled, and the feed is refreshed immediately.
- Source changes are saved to config immediately and pushed to the running fetch worker, so no restart is needed. They persist across launches; manual `[[rss]]` entries in `config.toml` also work.

<details>
<summary><strong>Verified RSS/Atom feeds worth adding</strong></summary>

All were fetched live on 2026-12-27; plain RSS/Atom needs no credentials.

| Source | Feed URL | Why | Notes |
| --- | --- | --- | --- |
| Simon Willison | `https://simonwillison.net/atom/everything/` | Daily AI/LLM dev analysis, tools and agent engineering | Atom, summary |
| Hugging Face Blog | `https://huggingface.co/blog/feed.xml` | Open models, datasets, OSS ML engineering | No summary; Reader extracts page |
| Techmeme | `https://www.techmeme.com/feed.xml` | High-signal tech/startup news river | Summary HTML; link is Techmeme permalink |
| Ars Technica | `https://feeds.arstechnica.com/arstechnica/index` (AI: `https://arstechnica.com/ai/feed/`) | Deep tech, security, science, policy | Full feed |
| The Verge | `https://www.theverge.com/rss/index.xml` (AI: `https://www.theverge.com/rss/ai-artificial-intelligence/index.xml`) | Consumer tech, platforms, AI products/policy | Atom, full content |
| TechCrunch | `https://techcrunch.com/feed/` (AI: `https://techcrunch.com/category/artificial-intelligence/feed/`) | Startups, funding, AI industry | Excerpt-only |
| TLDR AI | `https://tldr.tech/api/rss/ai` (Tech: `https://tldr.tech/api/rss/tech`) | Weekday curated AI/tech digest | Link-only issues |
| Latent Space | `https://www.latent.space/feed` | AI engineering, agents, evals, podcast | Full content; some paid posts |
| Google DeepMind Blog | `https://deepmind.google/blog/rss.xml` | Frontier research/product announcements | Summaries partial |
| The Register | `https://www.theregister.com/headlines.atom` (AI/ML: `https://www.theregister.com/software/ai_ml/headlines.atom`) | Enterprise, infra, security, hardware | Full feed |
| OpenAI News | `https://openai.com/news/rss.xml` | Primary model/product/policy news | Large archive; age filter applies |
| Import AI | `https://importai.substack.com/feed` | Weekly AI research/policy analysis | Full content |
| GitHub Releases | `https://github.com/ollama/ollama/releases.atom`, `https://github.com/vllm-project/vllm/releases.atom` | Local-AI stack releases | Atom; full release notes |
| IEEE Spectrum | `https://spectrum.ieee.org/feeds/feed.rss` | Engineering, hardware, robotics, chips | Summaries only |
| MIT Technology Review | `https://www.technologyreview.com/feed/` | Tech/AI analysis and policy | Paywalled site; partial text |
| Wired | `https://www.wired.com/feed/rss` | Long-form tech/business/culture | Paywalled; excerpt-only |

Skip unauthenticated `r/LocalLLaMA` RSS (blocked; the built-in Reddit adapter with OAuth already covers `LocalLLaMA`), VentureBeat (429 automation block), Anthropic/The Batch (no working official RSS), and stale/paywalled feeds such as SemiAnalysis.

</details>

<details>
<summary><strong>X (Twitter) — opt-in paid API, behavior and compliance</strong></summary>

X is **off by default** (`[sources] x = false`). bloodnews never scrapes X, never uses Nitter/unofficial APIs, and never logs into a browser session. The official X API is **paid-only for new developers as of 2026**: pay-per-use at about **$0.005 per Post read** and **$0.01 per User lookup**, with a 3M-Post/month self-serve cap and no general free read tier. Each user supplies their own app-only Bearer token and pays their own X bill; never share a token or embed it in a distributed build. Set a spending limit in the X Developer Console.

Supported with the app-only **Bearer token** only:

- **Recent search queries** (`[x] queries`, last 7 days, up to 512 chars each) using `since_id` polling.
- **Account timelines** (`[x] accounts`, handles without `@`): the handle is resolved to a numeric user ID once and cached in SQLite; tweet polling uses `since_id` and excludes retweets/replies by default.
- **Public Lists** (`[x] list_ids`): polled with `list:<id>` recent search so `since_id` works.

Not implemented: home timeline, OAuth 2.0 PKCE/user context, filtered stream, List management. Those require user auth and a larger compliance surface.

#### Enable it

1. In the Sources dialog, enable **X (Twitter)** (persists `[sources] x = true`), or set it in config.
2. Set `X_BEARER_TOKEN` in the app under **Accounts → API tokens** (or **Sources → API tokens**), or put it in `secrets/credentials.toml` (mode `0600`), or use the `X_BEARER_TOKEN` environment variable. The environment wins.
3. Add at least one target in `config.toml`:

```toml
[sources]
x = true

[x]
accounts = ["karpathy", "simonw", "OpenAI"]
queries = ["(AI OR LLM OR agent OR Claude) lang:en -is:retweet -is:reply"]
list_ids = ["1234567890123456789"]
max_results = 25             # search/timeline page size, clamped 10..100
max_posts_per_refresh = 100  # cost brake: stop issuing requests after ~N items, clamped 1..1000
include_replies = false
include_retweets = false
allow_ai = false             # opt in before sending X Post text to AI CLIs
```

Validation rejects invalid handles (letters, digits, underscore; max 20), empty/over-512-char queries, control characters, non-numeric List IDs, bad types, and caps list counts. If X is enabled without a token or targets, it is skipped with a visible status (`X skipped: set X_BEARER_TOKEN` / `X skipped: add [x] accounts, queries or list_ids`). An existing RSS bridge still works as a zero-code alternative without the API: add its URL as an `[[rss]]` feed (for example a self-hosted RSSHub `/twitter/user/<handle>` route).

#### Behavior and safety

- **Items**: account results use source `x:<handle>` with label `@handle`; query results use `x`; List results use `x:list:<id>`. The Reader embeds the Post text directly (`note_tweet.text` for long Posts), shows `@username`, timestamp and engagement, and links to `https://x.com/<handle>/status/<id>`. No media, geotags or raw API payloads are stored. `twitter.com`, `mobile.twitter.com`, `fxtwitter.com` and `vxtwitter.com` URLs canonicalize to `x.com` so RSS-bridge duplicates collapse.
- **Cursors and cost control**: `since_id` per query/account/list, cached numeric user IDs (`x:uid:<handle>`), and a per-refresh request brake based on `max_posts_per_refresh`. Cursors are only saved when the refresh transaction (ingest) succeeds.
- **Errors**: `401` → `X auth failed: check X_BEARER_TOKEN`; `402` → credits depleted; `429` with `usage-capped` → monthly Post cap reached; other `429` → rate limited (uses `retry-after` when present); `403` → access denied; `400` → invalid request while continuing other targets; `5xx`/transport → one retry after ~1s. Tokens and Authorization headers never appear in statuses or logs.
- **AI is opt-in**: with `allow_ai = false` (default), AI summaries for X Posts are refused (`AI is off for X posts — set [x] allow_ai = true to opt in`) and X Posts are excluded from daily briefs (if only X posts are visible, the brief is refused with an explanation). Set `[x] allow_ai = true` explicitly if you consent to sending X Post text to third-party AI CLIs; never use X content for training.
- **Deletion**: deleting a saved X story removes its Obsidian note permanently instead of moving it to `.trash`, so X text is not retained locally; the story is tombstoned so refresh does not reinsert it.
- **Batch compliance**: with X enabled, **Sources → Check X deletions** starts or continues an X Batch Compliance job for all stored X Post IDs. The first click creates the job and uploads IDs; later clicks poll the job and, when complete, download results and remove every Post whose action is `delete` (including its saved note and tombstone). Edited Posts (`rehydrate`) are reported for manual removal/re-save; `scrub_geo` is a no-op because geo data is never stored. Job state is kept locally in `source_cursors` and cleared after completion; X allows one active `tweets` job per app and upload URLs expire after about 15 minutes. This is a manual trigger (not an automatic background schedule); click it periodically while using X.
- **Display/redistribution**: this is a personal reader. Before distributing an app that displays X content, review X's Display Requirements, Developer Policy and PPU Agreement; do not expose X content as a dataset/API or redistribute it beyond allowed limits.

</details>

### Themes

Click **Change** on the Theme card in the sidebar (or press `t`) to open **Appearance & themes**. Pick a theme to preview it live; the choice is saved to `[app] theme` in `config.toml` and survives restarts. The picker also works while Blood mode is active.

| Theme id | Display name |
| --- | --- |
| `default` | Midnight |
| `tokyo-night` | Tokyo Night |
| `catppuccin-mocha` | Catppuccin Mocha |
| `nord` | Nord |
| `gruvbox` | Gruvbox Dark |
| `dracula` | Dracula |
| `one-dark` | One Dark |
| `solarized-dark` | Solarized Dark |
| `blood` | Blood (easter egg palette) |

Each picker row shows a four-color swatch preview and marks the active theme. Unknown theme ids are rejected with a clear config error rather than silently ignored.

### AI provider, model and accounts

Press `c` or click the AI provider button in the header:

- **AI provider** — Claude, Gemini, OpenCode, OpenAI · Codex; installed providers are marked Ready and selectable (`ProviderSet`), saved to `llm.provider`. Provider CLIs run with bloodnews credential variables removed from their environment; OpenCode uses a dedicated read-only agent with all tool permissions denied.
- **OpenCode model** — CLI default plus the models reported by `opencode models`; the current model is marked Active; selection is saved to `[llm.models] opencode = "…"` and used for summaries/briefs.
- **OpenCode accounts** — credentials reported by `opencode auth list` (labels plus short id tails only, never secrets); clicking switches the active account via `opencode auth switch`.

### Obsidian export

- `S` in Feed/Reader saves the story as `<vault>/<notes_dir>/<YYYY-MM-DD>-<slug>.md` and marks it Saved (`✓ saved`).
- `S` in Brief saves `YYYY-MM-DD-daily-brief.md` into the same folder.
- The status bar shows `Saving … to Obsidian vault…`, then `Saved to <path>` or the exact error.
- Notes include YAML frontmatter, rendered body, AI summary and source link. Deleting a saved story moves its note to `<vault>/.trash/`.

### Keyboard shortcuts

Everything works without a mouse. Press `?` or click `? Help` for the in-app help dialog. Shortcuts work when no dialog is open and the search box is not focused; `Tab` / `Shift+Tab` move focus between buttons and fields, `Space` activates the focused button, and `Esc` closes dialogs.

The main window has three panes: **Sidebar**, **Feed**, and **Reader** (the Reader pane also hosts Brief and the GitHub browser). A thin accent border and the status-bar `Focus:` label show the active pane; `j`/`k` and arrows act on that pane.

| Keys | Action |
| --- | --- |
| `1` / `2` / `3` (also `⌘1/2/3`) | Focus Sidebar / Feed / Reader |
| `h` / `l` or `←` / `→` | Move focus to the previous / next pane |
| `j` / `↓`, `k` / `↑` | Sidebar: move filter cursor. Feed: move story selection. Reader/Brief: scroll the article or brief. Repo: move selection / scroll file. |
| `PgDn` / `PgUp` | Page down / up in the focused pane |
| `g` / `G`, `Home` / `End` | Jump to top / bottom in the focused pane |
| `Enter` | Sidebar: apply filter. Feed: open selected story. Repo: open entry. Sources/Themes dialogs: toggle/add or apply the highlighted row |
| `Esc` | Back to feed / close dialog |
| `/` or `⌘F` | Focus the search box |
| `a` / `A` | AI summary (cached) / regenerate |
| `B` | Daily brief for the current feed |
| `S` | Save to Obsidian vault |
| `s` | Star / unstar story |
| `o` | Open story in browser |
| `e` | Browse GitHub repository |
| `d` | Delete story (confirmation dialog) |
| `r` / `⌘R` | Refresh feeds |
| `c` | AI provider, model, accounts and API tokens |
| `m` | Sources manager (enable X/RSS, add RSS feeds) |
| `?` | Help & shortcuts |
| `t` | Theme picker |
| `⌘Q` | Quit |
| `⌥⇧B` | Blood easter egg |

In the **Sources** and **Themes** dialogs, `j`/`k` or arrows move the highlighted row, `g`/`G` jump to the first/last row, and `Enter` toggles a source, adds a suggested feed, or applies a theme. The list scrolls to keep the highlighted row visible. `Tab` still reaches the dialog's buttons and fields. The **API tokens** dialog uses `Tab` to reach each row's Set/Change/Clear and Save/Cancel buttons.

Mouse and trackpad scrolling also work in the sidebar, feed, reader, brief, repo browser, and dialogs. Wheel/trackpad travel is accumulated before each row/block step, so trackpad momentum does not race through an article; a discrete wheel notch moves about one block.

### Easter egg

Click the **blood-drop** logo in the header five times (or press `⌥⇧B`) to enter **Blood mode**: the crimson **Blood** palette (also selectable as a saved theme) and a small dialog celebrating that the whole app — layout, GPU rendering, HTTP, SQLite, TOML, native image decoding, AI workers and UI — is compiled from Blood. Press the shortcut/logo again to toggle, choose Back to normal in the dialog, or pick any other theme in the theme picker. In Blood mode the header subtitle changes to “Written in Blood”.

## Configuration

`config.toml` is created from the default template on first launch. The most useful settings:

```toml
[vault]
root = "~/Documents/bloodnews-vault"
notes_dir = "news"

[app]
refresh_on_start = true
max_age_days = 14
max_items = 500
retention_days = 90       # unstarred/unsaved items older than this are pruned
theme = "default"

[sources]
hackernews = true
devto = true
github = true
dailydev = true
reddit = true
rss = true
x = false                 # opt-in paid API source
```

From the Sources dialog you can also add RSS/Atom feeds as `[[rss]]` tables:

```toml
[[rss]]
name = "simonwillison"
url = "https://simonwillison.net/atom/everything/"
```

Feed URLs must use `http://` or `https://` and must not include credentials. Error/status text redacts URL userinfo and query strings; RSS URLs display redacted in the UI.

## Secrets and security

API credentials are **only** read from (in order):

1. Environment variables — `GITHUB_TOKEN`, `DAILY_DEV_TOKEN`, `REDDIT_CLIENT_ID`, `REDDIT_CLIENT_SECRET`, `X_BEARER_TOKEN`.
2. `~/.config/bloodnews/secrets/credentials.toml` (or `$BLOODNEWS_HOME/secrets/credentials.toml`), mode `0600` inside a `0700` directory.

The GitHub source also falls back to `gh auth token` when no token is set. Sources with no credential are skipped with a visible status message.

### Manage API tokens in the app

Open **Accounts** (`c`) → **API tokens**, or **Sources → API tokens**:

- Each supported key (`X_BEARER_TOKEN`, `GITHUB_TOKEN`, `DAILY_DEV_TOKEN`, `REDDIT_CLIENT_ID`, `REDDIT_CLIENT_SECRET`) shows `saved`, `env`, `env + saved`, or `not set`.
- **Set / Change** opens a single-line input whose text is hidden while typing. **Save token** validates the value (single-line printable ASCII, no spaces), writes it atomically to `secrets/credentials.toml` with `0600` permissions, clears the field, and updates the running fetch worker immediately. Press **Refresh** to fetch with the new value. The value is never displayed after saving and never appears in `config.toml`, logs, status messages, or the database.
- **Clear** removes the value from the secrets file (it does not unset an environment variable).
- Environment variables take precedence and still override saved file values; the dialog says so when `env` is active.
- The desktop token field renders only bullets and never places plaintext in the UI field or accessibility value. It supports caret movement (arrows/Home/End), Shift/Home/End selection, select-all, paste (Cmd/Ctrl+V), delete/backspace, and undo/redo (Cmd/Ctrl+Z, Shift+Cmd/Ctrl+Z), while blocking copy/cut. The value is cleared on save/cancel/close and the stored value is not prefilled or shown.
- X remains off until enabled under Sources or `[sources] x = true`, with `[x] accounts`, `queries`, or `list_ids` configured. Saving a token does not trigger an automatic refresh, so paid X requests are only made when you press Refresh.

You can also edit the private file directly:

```sh
chmod 700 ~/.config/bloodnews/secrets
chmod 600 ~/.config/bloodnews/secrets/credentials.toml
$EDITOR ~/.config/bloodnews/secrets/credentials.toml
```

```toml
GITHUB_TOKEN = "…"          # optional, raises GitHub API limits
DAILY_DEV_TOKEN = "…"       # daily.dev
REDDIT_CLIENT_ID = "…"      # Reddit OAuth pair
REDDIT_CLIENT_SECRET = "…"
X_BEARER_TOKEN = "…"        # opt-in X source; paid X API app-only Bearer token
```

Security rules enforced by the app:

- The secrets directory must be a real directory with no group/other permission bits (`0700`); the file must be a regular file (not a symlink) with no group/other bits (`0600`). Otherwise startup fails with a `chmod` instruction and **no secret is printed**.
- Secret files are created atomically as owner-only temp files (`0600`) with no world-readable window. Values must be single-line printable ASCII without spaces, so a malformed credential cannot inject headers or newlines.
- Child processes receive explicit allowlisted environments: browser openers get only desktop/session paths; `gh` gets GitHub config/runtime paths; AI CLIs get runtime variables plus known provider/auth variables and never bloodnews credentials, cloud secrets, or inherited OpenCode config/permission overrides. Prompts are delivered on stdin, never argv.
- OpenCode runs with `--standalone`, a dedicated read-only agent, and an inline deny-all tool policy; only the controlled read-only configuration is added for OpenCode.
- Error/status text redacts URL userinfo and query strings; RSS feed URLs display redacted in the UI.
- Wrapper errors name the key or file only; values are never written to config, logs, status messages, the database, or saved notes.
- Share the source freely: `.gitignore` excludes local secrets, config, database, build artifacts and `.env*` files. Do not paste real tokens into issues, notes, or screenshots.
- AI CLIs (`claude`, `gemini`, `opencode`, `codex`) manage their own accounts/logins; bloodnews never stores their tokens.
- Local state directories are created/tightened to `0700`, DB/WAL/SHM files to `0600`, and the DB uses WAL with two readers. Unstarred/unsaved items older than `app.retention_days` (default 90) are pruned; saved/starred items are kept.
- Closing the first-run setup window cancels launch instead of starting with defaults. `./bloodnews --setup` backs up an invalid config to `config.toml.invalid` and restores defaults so setup can recover it.

## Benchmarks

Measured 2026-12-29 on Arch Linux (Omarchy, Hyprland/Wayland), AMD Ryzen 5 3500U (8 threads), Radeon Vega Mobile GPU, 6.7 GiB RAM, Blood 0.0.25 release build (`-O3`).

### Application

| Metric | Result |
| --- | --- |
| CLI startup (`bloodnews --version`) | **8.26 ms** median (mean 8.32 ± 0.76 ms, min 6.80, max 10.47; 50 runs) |
| CLI peak RSS | **8.4 MiB** median |
| First window mapped, existing config | **277 ms** median (257–283 ms; 10 runs) |
| First window mapped, first-run setup | **230 ms** median (220–264 ms; 5 runs) |
| Resident memory, main window (3 s after map) | **106 MiB** |
| Resident memory, setup wizard (3 s after map) | **93 MiB** |
| Linux x86-64 release binary | **11.7 MB** (11,683,576 bytes) |
| Linux tarball with `libwgpu_native.so` | **9.1 MB** (9,100,295 bytes) |

Startup latency is wall time from `exec` until Hyprland lists the mapped window, polled every 5 ms. Resident memory is `/proc/<pid>/status` `VmRSS`; wgpu-native reserves a large virtual range, so virtual size (`VmSize`) is not meaningful.

### Core text pipeline

Single-threaded microbenchmarks from [`benchmarks.blood`](benchmarks.blood) (`blood bench benchmarks.blood --samples 15`, 2.4 MiB peak RSS):

| Benchmark | Sample | Median | p95 | Throughput |
| --- | --- | --- | --- | --- |
| `markdown_to_text` | 1,384 B markdown article | **45.9 µs** | 48.3 µs | **30.1 MB/s** |
| `extract_html_text` | 2,199 B HTML article | **26.4 µs** | 29.6 µs | **83.3 MB/s** |

Reproduce the CLI and core measurements:

```sh
blood bench benchmarks.blood --samples 15
hyperfine --warmup 5 --runs 50 'env BLOODNEWS_HOME=/tmp/bn-bench-ver bloodnews --version'
```

GUI startup and resident memory depend on the compositor, Vulkan driver and GPU; rerun on the target desktop for comparable numbers.

## Development

```sh
export PATH="$HOME/.blood/bin:$PATH"
scripts/verify.sh
```

`scripts/verify.sh` runs `blood pkg fetch`, `blood check --all-errors`, `blood test`, builds `./bloodnews`, and checks `--version`.

Dependencies include the Blood `ui`, `ui.app`, and `motion` packages at lockfile version `v0.0.25` (native GPU UI, dialogs/buttons/spinners, runner loop, spring motion). Tests cover extraction, routing, config/TOML editing, secrets permissions, AI commands, ranking, vault notes, X parsing/cursors/errors/compliance, desktop update logic, headless desktop drawing of every pane/modal, setup wizard logic and worker boundaries. `BLOODNEWS_HOME=/tmp/dir` keeps live verification isolated from your real config, DB and vault.

Dependencies are locked in `package.lock`; CI (`.github/workflows/ci.yml`) pins Node 24-compatible actions to commit SHAs, runs gitleaks over the working tree and git history, installs Blood 0.0.25 from its checksum-verified release archive, runs `blood pkg fetch`, checks and tests, then builds and uploads the macOS app bundle plus experimental Linux x86-64 and Windows x86-64 archives. Release tags run `.github/workflows/release.yml` to publish the same artifacts with checksums; set the macOS signing/notarization repository secrets documented in [docs/release.md](docs/release.md) to produce a Developer ID signed and notarized bundle.

See [SECURITY.md](SECURITY.md) for private vulnerability reporting and the secret-handling model, and [docs/release.md](docs/release.md) for the signed/notarized release checklist.

## License

MIT — see [LICENSE](LICENSE). Third-party and Blood license notices are in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md) and [licenses/](licenses/).
