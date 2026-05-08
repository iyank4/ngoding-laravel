# Laravel 12 To 13 Upgrade Reference

Use this reference when upgrading Laravel 12 projects to Laravel 13 or reviewing Laravel 13 readiness.

## Sources Of Truth

- Official Laravel 13 upgrade guide: `https://laravel.com/docs/13.x/upgrade`
- Official Laravel Boost docs: `https://laravel.com/docs/13.x/boost`
- Installed package versions from the target repository are more important than generic assumptions.

Because upgrade guidance and package compatibility can change, verify current official documentation before making upgrade claims.

## Preferred Upgrade Path

1. Create or confirm a clean branch.
2. Capture baseline:
   - `php artisan about`
   - `composer show laravel/framework`
   - `composer outdated --direct`
   - `php artisan test` or `vendor/bin/pest`
   - current CI quality gate result
3. Install Laravel Boost when missing:
   - `composer require laravel/boost --dev`
   - `php artisan boost:install`
4. Use Boost's guided Laravel 13 upgrade support when available. Ask Boost search docs for the official upgrade guide and installed package documentation.
5. Run `scripts/laravel-12-to-13-preflight.sh` from the application root.
6. Update dependency constraints:
   - `laravel/framework`
   - first-party Laravel packages such as Sanctum, Passport, Horizon, Telescope, Scout, Cashier, Socialite, Reverb, Octane, Sail, Pint, and Prompts when present
   - testing and QA tools such as Pest, Rector, Deptrac, PHPMD, and frontend tooling
7. Run Composer update in a controlled way and inspect conflicts:
   - `composer why-not laravel/framework ^13`
   - `composer update --with-all-dependencies`
8. Apply required code/config changes from the official guide.
9. Run quality gates and targeted manual verification for auth, CSRF/session behavior, API contracts, jobs, scheduler, queues, mail, file uploads, database writes, and frontend build.
10. Produce upgrade notes with changed dependencies, code changes, failing/fixed tests, unresolved risks, and rollback plan.

## Review Focus Areas

Prioritize official guide items by impact:

- high-impact dependency and framework changes;
- authentication, request forgery protection, session/cookie, and cross-origin behavior;
- database write semantics, especially `upsert`, deletes, joins, ordering, limits, and driver-specific behavior;
- queue event payloads and monitoring integrations;
- route precedence and domain route registration;
- serialization behavior for collections, models, eager-loaded relations, and API Resources;
- application code relying on container call edge cases, manager extension callbacks, pagination view names, or internal framework behavior.

## Compatibility Rules

- Do not assume third-party packages support Laravel 13. Check constraints and release notes.
- Treat unsupported packages as blockers unless a maintained fork, upgrade path, replacement, or pinned framework strategy is approved.
- Keep the upgrade focused. Avoid unrelated modernization unless required by Laravel 13, tests, or security.
- Prefer Rector for mechanical modernization, but review every diff.
- Never run destructive database operations as part of an upgrade without explicit approval and backup/rollback evidence.

## Acceptance Criteria

An upgrade is ready only when:

- Composer dependencies resolve without forced unsafe constraints;
- official upgrade guide items have been checked and documented;
- `vendor/bin/pint --test`, `vendor/bin/pest`, Deptrac, PHPMD, Rector dry-run, and ESLint pass or have documented exceptions;
- API/auth/data/job critical paths have targeted verification;
- deployment artifacts support the target PHP and extension versions;
- rollback and release notes exist.
