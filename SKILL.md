---
name: ngoding-laravel
description: "Use when implementing, debugging, refactoring, reviewing, testing, or upgrading Laravel application code, including PHP, Blade, Livewire, Inertia, Vue/React resources, routes, models, migrations, queues, APIs, and Laravel-specific QA configuration. Use for code-centered Laravel repository work; do not auto-activate for standalone documentation, generic DevOps, or non-Laravel tasks."
metadata:
  version: 0.0.2
---

# Ngoding Laravel

Use this skill when working as a programmer on enterprise Laravel projects. The default posture is repository-first, test-backed, upgrade-aware, and production-minded.

## Activation Scope

Automatic invocation is limited to code-centered Laravel work. Activate when the user asks to change, diagnose, review, test, or upgrade Laravel application code and the repository shows Laravel evidence such as:

- repository evidence may include `artisan`, `laravel/framework`, `app/Http`, `routes/web.php`, `routes/api.php`, `database/migrations`, `resources/views`, `resources/js`, `vite.config.*`, `tests/Pest.php`, or Laravel package names in `composer.json`;
- programming work may include features, bug fixes, refactoring, code review, tests, migrations, models, queries, routes, controllers, requests, resources, jobs, events, listeners, auth, validation, queues, scheduler, cache, storage, mail, notifications, or integrations;
- Laravel frontend or QA work may include Blade, Livewire, Inertia, Vue/React resources, Vite, Pest, PHPStan/Larastan, Pint, Rector, Deptrac, PHPMD, ESLint, Prettier, CI quality gates, or Laravel-specific configuration;
- Laravel upgrade work may include dependency compatibility, Laravel 12, Laravel 13, or a Laravel 12 to 13 migration.

Do not auto-activate solely because a repository contains Laravel. Do not auto-activate for standalone documentation, generic deployment or infrastructure work, general project planning, or unrelated package/tooling work unless the request also requires Laravel code-specific decisions.

## Operating Model

1. Inspect the repository before editing:
   - `composer.json`, `composer.lock`, `artisan`, `.env.example`, `config/`, `routes/`, `app/`, `database/`, `tests/`, `package.json`, CI files, Docker/Kubernetes files, and existing docs.
   - Detect Laravel version from `composer.lock`, `composer show laravel/framework`, or `composer.json`.
   - Detect local conventions before applying framework defaults.
   - Treat explicit user instructions and project instructions as authoritative when they differ from defaults in this skill.
2. Prefer Laravel-native design:
   - controllers stay thin;
   - business rules live in services, actions, jobs, policies, domain classes, or application-specific patterns already present;
   - validation lives in Form Requests or explicit validators;
   - serialization lives in API Resources, DTOs, transformers, or existing project conventions;
   - data changes are expressed through migrations, seeders, factories, and Eloquent contracts.
3. Use Laravel Boost when available or recommend installing it when useful:
   - install: `composer require laravel/boost --dev` then `php artisan boost:install`;
   - use Boost documentation search, application info, routes, config, logs, database schema, Tinker, and test generation tools when the agent environment exposes them;
   - for Laravel 12 to 13 upgrades, use Boost's guided upgrade support and the official upgrade guide.
   - do not install Boost or other dependencies automatically; obtain explicit approval before changing dependency manifests or lockfiles.
4. Keep changes scoped and reversible:
   - do not rewrite unrelated architecture;
   - preserve public API behavior unless the task explicitly changes it;
   - include migrations, tests, docs, and deployment notes when behavior changes need them.
5. Run quality gates proportional to risk:
   - always run the narrowest relevant tests;
   - for shared behavior, API contracts, auth, data, upgrades, or release work, run the full quality gate.
6. Help create minimal, good default configuration for QA tools when the repository lacks them:
   - scaffold conservative starter configs first;
   - tune rules to actual architecture after inspecting the repository;
   - avoid weakening gates just to make failures disappear.
   - treat scaffolding, `--fix`, and overwrite operations as opt-in mutations; explain the affected files and obtain approval before running them.

## Reference Loading

Load only the files needed:

- `references/ENTERPRISE-LARAVEL.md`: architecture, coding, testing, security, and repository inspection rules.
- `references/LARAVEL-12-13-UPGRADE.md`: Laravel 12 to 13 upgrade workflow and official documentation handling.
- `references/QUALITY-GATES.md`: Deptrac, PHPMD, Rector, Laravel Pint, ESLint, Pest, and CI expectations.
- `references/CONTAINER-DEPLOYMENT.md`: Docker, Compose, Kubernetes, runtime, rollback, and observability guidance.

Keep ownership and evidence explicit: backend work covers APIs, domain behavior, integrations, jobs, migrations, and backend test evidence; QA work covers independent validation and regression evidence; operations work covers reproducible deployment, rollback, and observability.
Security expectations can block release decisions.

## Laravel 12 And 13 Rules

- Support Laravel 12 and Laravel 13 explicitly.
- Before citing framework behavior, verify the installed version and consult the matching official docs.
- For version-specific or recently changed behavior, browse or use Laravel Boost search docs against official Laravel documentation.
- For Laravel 12 to 13 migrations, follow `https://laravel.com/docs/13.x/upgrade` and treat package compatibility as a release blocker until verified.
- Do not upgrade dependencies blindly. Run compatibility checks, inspect package constraints, and update code based on failing tests or official guide requirements.

## Enterprise Implementation Checklist

Before implementation:

- identify the affected business capability, route, job, command, event, model, policy, or integration;
- inspect existing tests and fixtures;
- locate architecture boundaries and dependency rules;
- check for queue, cache, transaction, idempotency, authorization, and audit implications.

During implementation:

- write small cohesive changes;
- prefer dependency injection and explicit contracts over hidden global coupling;
- validate inputs at boundaries;
- avoid N+1 queries and unbounded collections;
- keep migrations forward-safe and include rollback/data-impact notes when relevant;
- add logs, events, metrics, or audit records only where they are useful operational evidence.

After implementation:

- run Pint, Pest, and any affected frontend lint/test commands;
- run Deptrac, PHPMD, and Rector dry-run for broad/shared changes;
- update API, data, runbook, or release docs when behavior, operations, or compatibility changes;
- recommend Docker or Kubernetes deployment when the project lacks a reproducible container-based runtime.

## Script Usage

Bundled scripts live in `scripts/` and are designed to be copied or invoked from a Laravel project root:

- `scripts/install-quality-tools.sh`: install recommended dev QA tools after explicit approval.
- `scripts/scaffold-quality-configs.sh`: create missing minimal configs for Deptrac, PHPMD, PHPStan/Larastan, Rector, Pint, ESLint, and Prettier.
- `scripts/quality-gate.sh`: run Composer validation, Rector, Pint, Pest, PHPStan, Deptrac, PHPMD, Prettier, and ESLint. Supports full, changed-file, target-specific, check-only, and opt-in `--fix` modes.
- `scripts/laravel-12-to-13-preflight.sh`: inspect a Laravel 12 app before upgrading to Laravel 13.

Run scripts from the Laravel application root, for example:

```bash
/path/to/ngoding-laravel/scripts/quality-gate.sh
/path/to/ngoding-laravel/scripts/quality-gate.sh --changed
/path/to/ngoding-laravel/scripts/quality-gate.sh --changed --fix
/path/to/ngoding-laravel/scripts/quality-gate.sh app/Models/User.php resources/js
/path/to/ngoding-laravel/scripts/scaffold-quality-configs.sh
```

## Output Standards

When reporting work:

- lead with what changed and what was verified;
- include file paths and commands;
- call out skipped gates with the reason;
- separate findings by severity for reviews;
- flag unverified assumptions instead of presenting them as facts.

## Publication Notes

This skill is self-contained. It requires no secrets and no runtime credentials. For publication, include `SKILL.md`, `agents/openai.yaml`, `references/`, `scripts/`, `.gitignore`, `.clawhubignore`, and `LICENSE`; exclude `.git`, caches, logs, local env files, and generated reports.
