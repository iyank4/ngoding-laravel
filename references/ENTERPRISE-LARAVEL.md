# Enterprise Laravel Reference

Use this reference for Laravel 12 and 13 implementation, review, and refactoring work.

## Repository Inspection

Inspect these first:

- framework and packages: `composer.json`, `composer.lock`, `artisan`, `bootstrap/`, `config/`
- HTTP surface: `routes/web.php`, `routes/api.php`, controllers, middleware, Form Requests, Resources
- domain behavior: services, actions, jobs, listeners, events, policies, gates, commands, observers
- data model: models, casts, scopes, relationships, migrations, seeders, factories
- async/runtime: queues, scheduler, notifications, mail, broadcasts, cache, storage, external integrations
- verification: `tests/Feature`, `tests/Unit`, `tests/Pest.php`, factories, fixtures, CI outputs
- frontend: `package.json`, `resources/js`, `resources/css`, Vite config, ESLint config
- operations: Dockerfile, Compose, Kubernetes, Helm, CI/CD, `.env.example`, logging and monitoring config

If the project has non-standard folders, follow actual registration and runtime wiring instead of forcing Laravel defaults.

## Architecture

- Keep controllers and console commands as orchestration boundaries.
- Put business rules in project-approved domain/application classes.
- Use Form Requests for HTTP validation where the project already follows that style.
- Use policies/gates for authorization and avoid scattering permission checks.
- Use API Resources or established serializers for response shape.
- Keep transactions explicit around multi-write workflows.
- Make queued jobs idempotent where retry can duplicate side effects.
- Use events/listeners for decoupling only when it improves ownership or async behavior.
- Avoid service classes that become generic dumping grounds; name classes around business capability.

## Data And Database

- Derive data contracts from migrations, models, casts, relationships, factories, and tests.
- Migrations should be forward-safe for production-sized tables. Consider lock time, backfill strategy, nullable phases, indexes, and rollback behavior.
- For high-volume changes, prefer expand-contract migrations and background backfills.
- Avoid unbounded `all()`, large in-memory collections, or eager loading that grows without limits.
- Validate N+1 risk on list endpoints and API Resources.
- Treat destructive migrations, type changes, and unique constraints as release risks until data is profiled.

## Security

- Validate all external inputs and file uploads.
- Enforce authorization at route, controller, policy, or service boundary.
- Keep secrets in environment/secret stores, never in repository files.
- Verify CSRF, CORS, session, cookie, Sanctum/Passport, guard, and middleware behavior when changing auth or cross-origin flows.
- Avoid logging tokens, passwords, personal data, or full request bodies unless explicitly redacted.
- Check dependency and container vulnerability scanning in CI for release work.

## Testing

Use Pest as the preferred test runner when available.

- Feature tests: HTTP routes, auth, validation, persistence, queues/events faked when appropriate.
- Unit tests: pure domain logic, policies, value objects, services with minimal framework coupling.
- Integration tests: external adapters through fakes, contracts, or test containers when local dependencies matter.
- Regression tests: one focused test for each fixed bug or risky migration behavior.

Test names should describe behavior, not implementation internals.

## Documentation

When a change alters external behavior, update or create the relevant docs:

- API contract: endpoints, request, response, validation, auth, errors, side effects.
- Data contract: tables, fields, relationships, indexes, lifecycle, migration notes.
- Runbook: commands, queues, scheduler, workers, deployment, rollback, environment variables.
- QA evidence: test commands, scenarios covered, skipped checks, known risks.

Use Indonesian for narrative docs when the repository follows Indonesian documentation conventions; keep technical terms in English when clearer.
