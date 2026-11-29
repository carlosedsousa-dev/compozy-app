# Changelog

All notable changes to this project will be documented in this file following [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

<!-- Add unreleased changes here under Added, Changed, Deprecated, Removed, Fixed, or Security. -->

## [0.2.0] - 2026-11-29

### Added

- English and Brazilian Portuguese localization with a typed string table: the app follows the device locale (`pt*` → pt-BR, everything else → English) and Settings offers a manual System/English/Português override.
- Three-page first-run onboarding (what CompozyOS is, what this client does, how to connect) with animated pages, a page indicator, Skip/Next, a persisted "seen" flag, and a Settings row that replays it.
- Real workspace discovery through `GET /api/workspaces`, with the shell header and connection surfaces showing the daemon-reported identity instead of a fabricated name.
- Single connection status affordance in the shell header: the compact pill opens one modal (bottom sheet on phones, dialog from 600dp) with status, base URL, workspace, last error, retry, settings and disconnect.
- Workspace-scoped session and loop support for the daemon 0.8.0 API, including `exhausted` and `stalled` loop outcomes in the catalog and automation history.
- Animated tab transitions between Sessions, Agents, Loops and Automations.
- Settings reorganized as a category index — Daemon, Appearance, Language, Onboarding and About — with each category on its own subpage, fully bilingual copy across the area, workspace selection from the daemon-reported catalog, and an About page with version, MIT license and repository link.

### Removed

- Web target (the client ships for Android and desktop only).

### Changed

- Bumped the app version to 0.2.0.

### Fixed

- About now shows the daemon version reported by `GET /api/status`; the row stays hidden when the daemon is unreachable instead of showing a fabricated value.
- The compact theme toggle in the shell header localizes its "Switch to Dark Mode" / "Switch to Light Mode" tooltip in English and Brazilian Portuguese.
- A question with fixed choices can now be answered with free text: an "Other answer" affordance reveals the field beside the options, and the choice plus the typed answer are sent together when both are present.

## [0.1.0] - 2026-11-26

### Added

- Theme-aware CompozyOS design system (`CompozyPalette`, `CompozyTheme`) with dark, light, and system modes.
- First-run daemon connection gate (`ConnectionGate`, `DaemonSetupScreen`) with URL validation, live `/api/openapi.json` health check, and offline session bypass.
- Session board and triage with search/filtering, workspace switcher (`WorkspaceMenuSheet`), and live streaming chat over SSE with tool-call badges, subagent hierarchy drawer, and decision/permission approval cards.
- Agent presence hub combining registered agent definitions with cross-workspace session status (`Needs you`, `Working`, `Idle`) and recent activity.
- Loops catalog and run launcher sheet, plus Automations tab for scheduled jobs, triggers, run history, and scheduler status.
- Persistent daemon settings screen (`SettingsScreen`) with Base URL, optional Bearer token, active workspace ID, live connection test, and an About version footer (`lib/core/app_info.dart`).
- Official Compozy app icon, splash screen, and branded header mark.
- Public beta repository packaging (`LICENSE`, `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, CI workflow, issue forms, PR checklist, and synthetic demo screenshots).

### Changed

- Standardized all user-facing copy and connect-screen flows to English for the public beta release.

### Fixed

- Normalized Android emulator loopback hosts (`localhost`, `127.0.0.1`, `[::1]` to `10.0.2.2`) while preserving port and path.
- Resolved mobile bottom navigation bar overflow and aligned light-mode status bar overlay and agent avatar contrast.

### Security

- Added `SECURITY.md` documenting private vulnerability reporting, beta support scope, local-only token storage, and demo-only screenshot rules.
