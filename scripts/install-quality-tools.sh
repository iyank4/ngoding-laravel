#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f artisan || ! -f composer.json ]]; then
  echo "Run this script from a Laravel application root." >&2
  exit 1
fi

echo "Installing PHP development quality tools..."
composer require --dev \
  laravel/boost \
  qossmic/deptrac \
  phpmd/phpmd \
  larastan/larastan \
  rector/rector \
  driftingly/rector-laravel \
  laravel/pint \
  pestphp/pest \
  pestphp/pest-plugin-laravel \
  --with-all-dependencies

if [[ -f artisan ]]; then
  echo "Installing Laravel Boost guidelines..."
  php artisan boost:install --no-interaction || {
    echo "Boost install did not complete automatically. Re-run: php artisan boost:install" >&2
  }

  if [[ ! -f tests/Pest.php ]]; then
    echo "Installing Pest scaffolding..."
    php artisan pest:install --no-interaction || {
      echo "Pest install did not complete automatically. Re-run: php artisan pest:install" >&2
    }
  fi
fi

if [[ -f package.json ]]; then
  if command -v npm >/dev/null 2>&1; then
    if ! npm exec eslint -- --version >/dev/null 2>&1; then
      echo "Installing ESLint and Prettier..."
      npm install --save-dev eslint @eslint/js globals prettier
    fi
  else
    echo "package.json exists, but npm is not available. Install ESLint manually." >&2
  fi
fi

cat <<'NOTE'

Installed recommended tools. Add or tune these config files as needed:
- deptrac.yaml
- phpmd.xml
- phpstan.neon
- rector.php
- pint.json
- eslint.config.js or .eslintrc.*
- .prettierrc.json and .prettierignore

You can generate minimal starter configs with:
  /path/to/lokatemen-laravel/scripts/scaffold-quality-configs.sh

Then run:
  ./vendor/bin/pint --test
  ./vendor/bin/pest
  ./vendor/bin/phpstan analyse --memory-limit=1G
  ./vendor/bin/deptrac analyse deptrac.yaml
  ./vendor/bin/phpmd app text phpmd.xml
  ./vendor/bin/rector process --dry-run
NOTE
