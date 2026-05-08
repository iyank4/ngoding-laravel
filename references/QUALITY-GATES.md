# Quality Gates Reference

Use these gates for enterprise Laravel work. Run narrower checks for small changes and the full gate for shared behavior, upgrade work, security/auth, data migrations, or release preparation.

## Required Tools

- Laravel Boost: AI-assisted Laravel documentation and application tooling.
- Deptrac: architecture boundary and dependency rule checks.
- PHPMD: maintainability, complexity, naming, unused code, and design checks.
- Rector: automated modernization and safe refactoring, normally in dry-run during QA.
- Laravel Pint: PHP style formatting.
- ESLint: frontend JavaScript/TypeScript linting.
- Pest: PHP test runner.

## Recommended Commands

```bash
composer validate --strict
php artisan about
vendor/bin/pint --test
vendor/bin/pest
vendor/bin/phpstan analyse --memory-limit=1G
vendor/bin/deptrac analyse deptrac.yaml
vendor/bin/phpmd app text phpmd.xml
vendor/bin/rector process --dry-run
npm run prettier:check
npm run lint
```

Adjust paths and config names to match the repository.

## Configuration Expectations

- Use `scripts/scaffold-quality-configs.sh` to create missing starter configs, then tune them after inspecting project structure and current failures.
- Deptrac config should define layers around domain, application, infrastructure, HTTP, console, jobs, events, models, and shared libraries where applicable.
- PHPMD config should be tuned to the project so it catches real complexity without blocking on noisy false positives.
- Rector config should target the installed PHP and Laravel version, with risky rules enabled only by conscious team decision.
- Pint should be the formatting source of truth for PHP.
- PHPStan should be the static analysis source of truth for PHP type and framework contract errors.
- ESLint should match frontend stack conventions and avoid fighting Prettier or project formatting rules.
- Pest should include feature tests for HTTP behavior and unit tests for domain logic.
- Prettier should use project scripts or `.prettierignore`; avoid broad write globs that touch generated files, vendor assets, or unrelated docs.

## Minimal Config Scaffold

When a Laravel repository lacks quality-tool configuration, create conservative starter files:

- `pint.json`: Laravel preset with generated/cache paths excluded.
- `phpstan.neon`: Larastan include, level 5, app/config/database/resources/views/routes/tests paths, `treatPhpDocTypesAsCertain: false`, cache under `storage/framework/cache/phpstan`.
- `phpmd.xml`: conservative complexity, design, naming, clean-code, and unused-code rules with Laravel-friendly exclusions for generated/cache/scaffold paths.
- `rector.php`: app/config/database/resources/views/routes/tests paths with Rector Laravel sets. Adjust the Laravel level set for Laravel 13 after checking installed `driftingly/rector-laravel` support.
- `deptrac.yaml`: initial `EntryPoint`, `Application`, `DomainData`, `Infrastructure`, and `Support` layers inspired by SurV and GAIKINDO modular-monolith boundaries; adjust collectors to the project’s actual directories.
- `eslint.config.js`: flat ESLint config for `resources/` with generated folders ignored.
- `.prettierrc.json` and `.prettierignore`: repo-safe formatting defaults that avoid vendor, cache, build, and dump paths.

Do not overwrite existing project configs unless the user asks or `--force` is used. Existing configs are project contracts and should be reviewed before replacement.

## Failure Handling

- Fix deterministic style, lint, and test failures before finalizing.
- For architecture or static-analysis failures, decide whether to fix code, adjust boundaries, or document a legitimate exception.
- Do not hide failures by weakening rules unless the rule is wrong for the architecture and the reason is documented.
- For flaky tests, isolate the flake and document reproduction, probable cause, and temporary release risk.

## CI Guidance

Enterprise CI should have separate jobs for:

- Composer validation and dependency audit;
- Pint style check;
- Pest tests with coverage where useful;
- PHPStan static analysis;
- Deptrac architecture check;
- PHPMD maintainability check;
- Rector dry-run;
- Prettier, ESLint, and frontend build;
- container build and scan for deployable services.

Quality gates should fail fast on syntax, dependency, and style issues, then run tests and deeper analysis.
