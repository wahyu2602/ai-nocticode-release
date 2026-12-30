# Changelog

All notable changes to the **AI Nocticode** release are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- _(nothing yet — ready for the next release)_

## [0.5.0] - 2026-12-30

### Added
- **Debug tooling** — `NOCTICODE_DEBUG=1` enables gated logging to stderr (shared `debugLog`/`debugDump` pattern consistent with `browser_installer`).
- **Global crash safety net** — unhandled rejections/exceptions now dump readable context (last tool, key, status, timestamp) via `safety-net.ts` before exiting, making crashes far easier to diagnose.
- **Web tools (search_web)** — configurable Bing endpoint & poll timeout via `NOCTICODE_*` env vars.

### Fixed
- **Web tools (search_web)** — robust result extraction that is resistant to anti-bot "poisoned main world" pages (tiered fallback, no page-JS dependency).
- **Web tools (search_web)** — Playwright `evaluateAll` callback is now obfuscation-proof (string-extractor pattern), fixing `ReferenceError: _0x…` in the distributed build.
- **Web tools (search_web)** — self-heal stale/closed Playwright contexts in `searchBing` (re-probe + rebuild fresh context, one retry on `newPage`).
- **Web tools (goto_page / extract_content)** — poison-safe fallback for `getContent`/`getTitle` (DOM-snapshot fallback when `innerText`/`title` time out or throw on heavy/dynamic pages).

## [0.4.0] - 2026-12-29

### Added
- **Figma tool** — `figma_file` with auto-save & cache. Fetch results are cached in `.memory/figma` and refreshed via the `refresh` argument, so repeated fetches avoid redundant calls while staying up-to-date.

### Changed
- **file_manager** — the "old data does not match" error now includes a `last_updated` timestamp, making it easier to detect stale data and know when the file was last modified.

### Fixed
- **Summarize** — notification summary now uses a panic-free model configuration (no more Panic model in Notification Summarize).

## [0.3.0] - 2026-12-21

### Added
- **CLI** — `--version` / `-v` prints the current version from `package.json` and exits.
- **CLI** — `--help` / `-h` prints usage, available options, and interactive-mode note, then exits.

### Changed
- **Prompt system** — explicit mode-switch cadence (1 task = 1 mode-switch cycle) + clarified that mode switching is done by the user.
- **Prompt system** — unified to English (PERSONA, SOP markers, etc.).

### Docs
- **README** — added CLI options table and uninstall guide.
- **release-guide** — removed duplicate copy (now lives in the source repo only).

## [0.2.0] - 2026-12-20

### Fixed
- **ai_evolution** — auto-init `ai-evolution.json` on cold start (fixes ENOENT on fresh repos) + auto-heal malformed data.
- **Terminal tool** — sensitive-command detection now runs per segment, so `rm`/`curl` mid-chain via `&&`/`;` are also caught; fixed 1-character command false positive (escaped-dot → exact match).
- **Terminal tool** — command output chain is now preserved even when `&&` fails mid-chain.
- **Planner** — planner file is auto-created when empty (fixes "file planner is empty").

### Changed
- **Terminal tool** — added `maxOutputLength` option to cap output (default 500 chars, `Infinity` for full).
- **Terminal tool** — `splitCommands` is more robust: no longer splits operators inside `$()`, backticks, or `{}`.
- **Prompt system** — step-by-step discipline made explicit (per feature/task within a milestone) + reminder to create the Planner first for complex tasks (prevents detail loss on context truncation).

### Docs
- **release-guide** — documentation update.

## [0.1.0] - 2026-12-11

### Added
- Release repo initialization.
- `bin/` structure to hold per-platform binaries.
- Release docs (`README.md`, `release-guide.md`).

[Unreleased]: https://github.com/wahyu2602/ai-nocticode-release/compare/v0.5.0...HEAD
[0.5.0]: https://github.com/wahyu2602/ai-nocticode-release/releases/tag/v0.5.0
[0.4.0]: https://github.com/wahyu2602/ai-nocticode-release/releases/tag/v0.4.0
[0.3.0]: https://github.com/wahyu2602/ai-nocticode-release/releases/tag/v0.3.0
[0.2.0]: https://github.com/wahyu2602/ai-nocticode-release/releases/tag/v0.2.0
[0.1.0]: https://github.com/wahyu2602/ai-nocticode-release/releases/tag/v0.1.0