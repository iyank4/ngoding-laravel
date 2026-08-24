# Changelog

All notable changes to `ngoding-laravel` are documented here.

## [0.0.2] - 2026-08-24

### Changed

- Narrowed implicit activation to code-centered Laravel work instead of activating for every Laravel-related repository task.
- Added explicit exclusions for standalone documentation, generic DevOps or infrastructure work, general planning, and unrelated tooling.
- Made user instructions and project instructions authoritative when they differ from skill defaults.
- Made dependency installation, lockfile changes, scaffolding, overwrite operations, and `--fix` actions opt-in with explicit approval.
- Updated the agent default prompt to focus on Laravel implementation, debugging, review, testing, and upgrade work.

### Removed

- Removed internal coupling to another documentation skill from the Laravel skill guidance.

### Verification

- `quick_validate.py` passed.
- Markdown lint passed.
- `bash -n scripts/*.sh` passed.

## [0.0.1] - 2026-05-08

### Added

- Initial published version with Laravel 12 and Laravel 13 enterprise programming guidance.
- Repository inspection, architecture, testing, security, quality-gate, upgrade, and container deployment references.
- Scripts for quality-tool installation, configuration scaffolding, quality gates, and Laravel 12 to 13 preflight checks.
