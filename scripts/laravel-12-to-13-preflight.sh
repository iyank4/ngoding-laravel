#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f artisan || ! -f composer.json ]]; then
  echo "Run this script from a Laravel application root." >&2
  exit 1
fi

echo "Laravel 12 to 13 preflight"
echo "Official guide: https://laravel.com/docs/13.x/upgrade"
echo

echo "==> PHP version"
php -v | head -n 1

echo
echo "==> Laravel version"
if composer show laravel/framework >/dev/null 2>&1; then
  composer show laravel/framework | sed -n '1,12p'
else
  echo "laravel/framework is not installed or Composer dependencies are missing."
fi

echo
echo "==> Application info"
php artisan about || true

echo
echo "==> Direct outdated dependencies"
composer outdated --direct || true

echo
echo "==> Laravel 13 compatibility conflicts"
composer why-not laravel/framework '^13' || true

echo
echo "==> First-party Laravel packages"
composer show --direct | grep -E '^(laravel|pestphp|nunomaduro|spatie|inertiajs|livewire)/' || true

echo
echo "==> Boost status"
if composer show laravel/boost >/dev/null 2>&1; then
  composer show laravel/boost | sed -n '1,10p'
else
  echo "Laravel Boost is not installed. Recommended:"
  echo "  composer require laravel/boost --dev"
  echo "  php artisan boost:install"
fi

echo
echo "==> Upgrade-sensitive files to inspect"
for path in \
  composer.json \
  config/cache.php \
  config/session.php \
  config/cors.php \
  bootstrap/app.php \
  routes/web.php \
  routes/api.php \
  app/Http/Middleware \
  app/Providers \
  database/migrations \
  tests; do
  [[ -e "$path" ]] && echo "$path"
done

echo
echo "==> Local quality tool availability"
for tool in pint pest deptrac phpmd rector; do
  if [[ -x "vendor/bin/$tool" ]]; then
    echo "found: vendor/bin/$tool"
  else
    echo "missing: vendor/bin/$tool"
  fi
done

echo
echo "Preflight finished. Use the official Laravel 13 upgrade guide and Laravel Boost docs search before changing code."
