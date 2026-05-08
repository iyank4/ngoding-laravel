#!/usr/bin/env bash
set -euo pipefail

FORCE=0

usage() {
  cat <<'EOF'
Usage:
  ./scaffold-quality-configs.sh         Create missing minimal quality-tool configs
  ./scaffold-quality-configs.sh --force Overwrite existing generated config files

Creates conservative starter configs for:
  deptrac.yaml, phpmd.xml, phpstan.neon, rector.php, pint.json,
  eslint.config.js, .prettierrc.json, .prettierignore

Run this script from the Laravel application root.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --force)
      FORCE=1
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
  shift
done

if [[ ! -f composer.json ]]; then
  echo "Run this script from a Laravel/PHP project root." >&2
  exit 1
fi

write_file() {
  local path="$1"
  if [[ -e "$path" && "$FORCE" -ne 1 ]]; then
    echo "skip: $path already exists"
    return 0
  fi

  mkdir -p "$(dirname "$path")"
  cat >"$path"
  echo "write: $path"
}

write_file "pint.json" <<'EOF'
{
  "preset": "laravel",
  "exclude": [
    "bootstrap/cache",
    "storage",
    "vendor"
  ]
}
EOF

write_file "phpstan.neon" <<'EOF'
includes:
    - vendor/larastan/larastan/extension.neon

parameters:
    paths:
        - app/
        - config/
        - database/
        - resources/views/
        - routes/
        - tests/

    level: 5
    treatPhpDocTypesAsCertain: false

    excludePaths:
        - bootstrap/cache
        - database/dumps
        - resources/views/vendor
        - storage
        - vendor

    tmpDir: storage/framework/cache/phpstan

    parallel:
        processTimeout: 300.0
EOF

write_file "phpmd.xml" <<'EOF'
<?xml version="1.0"?>
<ruleset name="Laravel Enterprise Minimal Rules"
         xmlns="http://pmd.sf.net/ruleset/1.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://pmd.sf.net/ruleset/1.0.0 https://pmd.github.io/schema/ruleset_xml_schema.xsd">
    <description>Conservative PHPMD baseline for Laravel applications.</description>

    <exclude-pattern>*/vendor/*</exclude-pattern>
    <exclude-pattern>*/node_modules/*</exclude-pattern>
    <exclude-pattern>*/storage/*</exclude-pattern>
    <exclude-pattern>*/bootstrap/cache/*</exclude-pattern>
    <exclude-pattern>*/database/dumps/*</exclude-pattern>
    <exclude-pattern>*/tests/coverage/*</exclude-pattern>

    <exclude-pattern>*/database/factories/*</exclude-pattern>
    <exclude-pattern>*/database/seeders/*</exclude-pattern>

    <rule ref="rulesets/cleancode.xml"/>
    <rule ref="rulesets/design.xml">
        <exclude name="CouplingBetweenObjects"/>
        <exclude name="NumberOfChildren"/>
    </rule>
    <rule ref="rulesets/design.xml/CouplingBetweenObjects">
        <priority>3</priority>
        <properties>
            <property name="maximum" value="16"/>
        </properties>
    </rule>
    <rule ref="rulesets/codesize.xml/CyclomaticComplexity">
        <priority>3</priority>
        <properties>
            <property name="reportLevel" value="12"/>
        </properties>
    </rule>
    <rule ref="rulesets/codesize.xml/NPathComplexity">
        <priority>3</priority>
        <properties>
            <property name="minimum" value="300"/>
        </properties>
    </rule>
    <rule ref="rulesets/codesize.xml/ExcessiveMethodLength">
        <priority>3</priority>
        <properties>
            <property name="minimum" value="100"/>
        </properties>
    </rule>
    <rule ref="rulesets/codesize.xml/ExcessiveClassLength">
        <priority>3</priority>
        <properties>
            <property name="minimum" value="900"/>
        </properties>
    </rule>
    <rule ref="rulesets/codesize.xml/TooManyMethods">
        <priority>3</priority>
        <properties>
            <property name="maxmethods" value="30"/>
            <property name="ignorepattern" value="/^(set|get|scope|boot|booted|as[A-Z])/"/>
        </properties>
    </rule>
    <rule ref="rulesets/naming.xml">
        <exclude name="ShortVariable"/>
        <exclude name="LongVariable"/>
        <exclude name="ShortMethodName"/>
    </rule>
    <rule ref="rulesets/naming.xml/ShortVariable">
        <properties>
            <property name="exceptions" value="id,to,db,ip,q,v,up"/>
        </properties>
    </rule>
    <rule ref="rulesets/unusedcode.xml"/>
</ruleset>
EOF

write_file "rector.php" <<'EOF'
<?php

declare(strict_types=1);

use Rector\Config\RectorConfig;
use RectorLaravel\Set\LaravelLevelSetList;
use RectorLaravel\Set\LaravelSetList;

return RectorConfig::configure()
    ->withPaths([
        __DIR__ . '/app',
        __DIR__ . '/config',
        __DIR__ . '/database',
        __DIR__ . '/resources/views',
        __DIR__ . '/routes',
        __DIR__ . '/tests',
    ])
    ->withSkip([
        __DIR__ . '/bootstrap/cache',
        __DIR__ . '/storage',
        __DIR__ . '/vendor',
    ])
    ->withPhpSets(php83: true)
    ->withSets([
        LaravelLevelSetList::UP_TO_LARAVEL_120,
        LaravelSetList::LARAVEL_ELOQUENT_MAGIC_METHOD_TO_QUERY_BUILDER,
        LaravelSetList::LARAVEL_FACADE_ALIASES_TO_FULL_NAMES,
        LaravelSetList::LARAVEL_TYPE_DECLARATIONS,
        LaravelSetList::LARAVEL_IF_HELPERS,
        LaravelSetList::LARAVEL_TESTING,
        LaravelSetList::LARAVEL_CODE_QUALITY,
    ]);
EOF

write_file "deptrac.yaml" <<'EOF'
deptrac:
  paths:
    - ./app

  exclude_files:
    - '#.*Test\.php$#'
    - '#.*\.blade\.php$#'
    - '#app/helpers\.php#'

  layers:
    - name: EntryPoint
      collectors:
        - type: classLike
          value: App\\Http\\.*
        - type: classLike
          value: App\\Console\\.*
        - type: classLike
          value: App\\Livewire\\.*

    - name: Application
      collectors:
        - type: classLike
          value: App\\Actions\\.*
        - type: classLike
          value: App\\Services\\.*
        - type: classLike
          value: App\\Jobs\\.*
        - type: classLike
          value: App\\Events\\.*
        - type: classLike
          value: App\\Listeners\\.*

    - name: DomainData
      collectors:
        - type: classLike
          value: App\\Models\\.*
        - type: classLike
          value: App\\Enums\\.*
        - type: classLike
          value: App\\DTOs\\.*
        - type: classLike
          value: App\\ValueObjects\\.*
        - type: classLike
          value: App\\Domain\\.*

    - name: Infrastructure
      collectors:
        - type: classLike
          value: App\\Repositories\\.*
        - type: classLike
          value: App\\Integrations\\.*
        - type: classLike
          value: App\\Adapters\\.*
        - type: classLike
          value: App\\Channels\\.*
        - type: classLike
          value: App\\Mail\\.*
        - type: classLike
          value: App\\Notifications\\.*
        - type: classLike
          value: App\\Providers\\.*
        - type: classLike
          value: App\\Contracts\\.*
        - type: classLike
          value: App\\Facades\\.*

    - name: Support
      collectors:
        - type: classLike
          value: App\\Support\\.*
        - type: classLike
          value: App\\Helpers\\.*
        - type: classLike
          value: App\\Rules\\.*
        - type: classLike
          value: App\\Traits\\.*

  ruleset:
    EntryPoint:
      - Application
      - DomainData
      - Infrastructure
      - Support

    Application:
      - DomainData
      - Infrastructure
      - Support

    Infrastructure:
      - DomainData
      - Support

    DomainData:
      - Support

    Support:
      - DomainData

  formatters:
    graphviz:
      hidden_layers: []
EOF

write_file "eslint.config.js" <<'EOF'
import js from '@eslint/js';
import globals from 'globals';

export default [
  {
    ignores: [
      'bootstrap/cache/**',
      'public/build/**',
      'public/hot',
      'storage/**',
      'vendor/**',
      'node_modules/**',
      'coverage/**',
      'database/dumps/**',
      '**/*.min.js',
    ],
  },
  js.configs.recommended,
  {
    files: ['resources/**/*.{js,mjs,cjs,vue,ts,tsx}'],
    languageOptions: {
      ecmaVersion: 'latest',
      sourceType: 'module',
      globals: {
        ...globals.browser,
        ...globals.node,
      },
    },
    rules: {
      'no-console': 'warn',
      'no-debugger': 'error',
      'no-var': 'error',
      'prefer-const': 'error',
      'eqeqeq': ['error', 'always'],
      'no-duplicate-imports': 'error',
      'no-unused-vars': ['warn', {
        argsIgnorePattern: '^_',
        varsIgnorePattern: '^_',
        caughtErrorsIgnorePattern: '^_'
      }],
    },
  },
];
EOF

write_file ".prettierrc.json" <<'EOF'
{
  "singleQuote": true,
  "semi": true,
  "printWidth": 100,
  "trailingComma": "es5"
}
EOF

write_file ".prettierignore" <<'EOF'
vendor/
node_modules/
storage/
bootstrap/
public/build/
public/hot
coverage/
database/dumps/
package-lock.json
composer.lock
.env*
*.log
*.sqlite
*.db
*.php
*.blade.php
*.min.js
*.min.css
EOF

if [[ -f package.json ]]; then
  cat <<'NOTE'

Recommended package.json scripts:
  "lint": "eslint resources/",
  "lint:fix": "eslint resources/ --fix",
  "prettier": "prettier --write --ignore-path=.prettierignore .",
  "prettier:check": "prettier --check --ignore-path=.prettierignore ."

Add them manually if they are missing, keeping existing project conventions intact.
NOTE
fi

if [[ -f artisan && ! -f tests/Pest.php ]]; then
  cat <<'NOTE'

Pest is not initialized. After installing Pest, run:
  php artisan pest:install
NOTE
fi

echo
echo "Minimal quality-tool configs are ready."
