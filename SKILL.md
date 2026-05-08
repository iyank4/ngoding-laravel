---
name: ngoding-laravel
description: "Automatically use when programming in Laravel or working inside a Laravel repository. Act as an enterprise-grade Laravel programmer for Laravel 12 and Laravel 13 applications: inspect, implement, debug, fix bugs, refactor, review, test, harden, document, and migrate Laravel systems. Use for any task involving Laravel controllers, routes, middleware, Form Requests, API Resources, Eloquent models, casts, relationships, migrations, seeders, factories, policies, gates, services, actions, jobs, queues, events, listeners, notifications, mail, commands, scheduler, Blade, Livewire, Inertia, Vite resources, Pest tests, PHPStan/Larastan, Laravel Pint, Rector, Deptrac, PHPMD, ESLint, Prettier, Laravel Boost, CI quality gates, Docker, Kubernetes, and Laravel 12 to 13 upgrades based on the official upgrade guide."
metadata:
  version: 0.0.1
---

# Ngoding Laravel

Use this skill when working as a programmer on enterprise Laravel projects. The default posture is repository-first, test-backed, upgrade-aware, and production-minded.

## Activation Scope

Use this skill automatically whenever the target repository or task is Laravel-related, including:

- repository evidence: `artisan`, `laravel/framework`, `app/Http`, `routes/web.php`, `routes/api.php`, `database/migrations`, `resources/views`, `resources/js`, `vite.config.*`, `tests/Pest.php`, or Laravel package names in `composer.json`;
- programming tasks: implement features, fix bugs, refactor, review code, write tests, create migrations, update models, tune queries, add routes/controllers/requests/resources, work on jobs/events/listeners, or change auth, validation, queues, scheduler, cache, storage, mail, notifications, or integrations;
- frontend tasks inside Laravel apps: Blade, Livewire, Inertia, Vue/React resources, Vite, ESLint, Prettier, asset build, and route/API contract alignment;
- QA and tooling tasks: Laravel Boost, Pest, PHPStan/Larastan, Pint, Rector, Deptrac, PHPMD, ESLint, Prettier, CI/CD quality gates, and minimal config scaffolding;
- operations tasks: Docker, Compose, Kubernetes, deployment runbooks, queue workers, scheduler, logs, observability, rollback, and release checks;
- upgrade tasks: Laravel 12, Laravel 13, dependency compatibility, and Laravel 12 to 13 migration.

If the repository is Laravel but the user asks a narrow non-code question, keep the skill guidance lightweight and load only the relevant reference.

## Operating Model

1. Inspect the repository before editing:
   - `composer.json`, `composer.lock`, `artisan`, `.env.example`, `config/`, `routes/`, `app/`, `database/`, `tests/`, `package.json`, CI files, Docker/Kubernetes files, and existing docs.
   - Detect Laravel version from `composer.lock`, `composer show laravel/framework`, or `composer.json`.
   - Detect local conventions before applying framework defaults.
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

## Reference Loading

Load only the files needed:

- `references/ENTERPRISE-LARAVEL.md`: architecture, coding, testing, security, and repository inspection rules.
- `references/LARAVEL-12-13-UPGRADE.md`: Laravel 12 to 13 upgrade workflow and official documentation handling.
- `references/QUALITY-GATES.md`: Deptrac, PHPMD, Rector, Laravel Pint, ESLint, Pest, and CI expectations.
- `references/CONTAINER-DEPLOYMENT.md`: Docker, Compose, Kubernetes, runtime, rollback, and observability guidance.

Use the `dorok-docs` pattern for role awareness: backend owns APIs, domain behavior, integrations, jobs, migrations, and backend test evidence; QA owns independent validation and regression evidence; DevOps owns reproducible deployment, rollback, and observability; security expectations can block release decisions.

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

- `scripts/install-quality-tools.sh`: install recommended dev QA tools.
- `scripts/scaffold-quality-configs.sh`: create missing minimal configs for Deptrac, PHPMD, PHPStan/Larastan, Rector, Pint, ESLint, and Prettier.
- `scripts/quality-gate.sh`: run Composer validation, Rector, Pint, Pest, PHPStan, Deptrac, PHPMD, Prettier, and ESLint. Supports full, changed-file, target-specific, check-only, and `--fix` modes.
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
