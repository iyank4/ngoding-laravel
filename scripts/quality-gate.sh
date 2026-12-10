#!/usr/bin/env bash
set -euo pipefail

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

FIX=0
MODE="full"
CURRENT_STEP=0
TOTAL_STEPS=0

declare -a INPUT_TARGETS=()
declare -a ALL_TARGETS=()
declare -a PHP_TARGETS=()
declare -a PHP_SOURCE_TARGETS=()
declare -a PHP_LINT_TARGETS=()
declare -a TEST_TARGETS=()
declare -a PRETTIER_TARGETS=()
declare -a ESLINT_TARGETS=()

usage() {
  cat <<'EOF'
Usage:
  ./quality-gate.sh                 Run full check-only quality gate
  ./quality-gate.sh --fix           Run full quality gate with safe autofix steps
  ./quality-gate.sh --changed       Run targeted check-only gate for changed files
  ./quality-gate.sh --changed --fix Run targeted gate with autofix for changed files
  ./quality-gate.sh <path...>       Run targeted check-only gate for specific paths

Default mode is check-only. Use --fix when you want Rector, Pint, Prettier, and ESLint to modify files.
Run this script from the Laravel application root.
EOF
}

info() {
  echo -e "${BLUE}$1${NC}"
}

success() {
  echo -e "${GREEN}[OK]${NC} $1"
}

warn() {
  echo -e "${YELLOW}[WARN]${NC} $1"
}

fail() {
  echo -e "${RED}[ERROR]${NC} $1" >&2
  exit 1
}

step() {
  CURRENT_STEP=$((CURRENT_STEP + 1))
  echo
  echo -e "${BLUE}[${CURRENT_STEP}/${TOTAL_STEPS}]${NC} $1"
}

run_step() {
  local label="$1"
  shift
  step "$label"
  "$@"
  success "$label"
}

has_command() {
  command -v "$1" >/dev/null 2>&1
}

has_composer_bin() {
  [[ -x "vendor/bin/$1" ]]
}

has_npm_script() {
  [[ -f package.json ]] && has_command npm && npm run 2>/dev/null | grep -E "^[[:space:]]+$1$" >/dev/null 2>&1
}

contains() {
  local needle="$1"
  shift
  local item
  for item in "$@"; do
    [[ "$item" == "$needle" ]] && return 0
  done
  return 1
}

append_unique() {
  local array_name="$1"
  local value="$2"
  eval "local current=(\"\${${array_name}[@]-}\")"
  if ! contains "$value" "${current[@]-}"; then
    eval "${array_name}+=(\"\$value\")"
  fi
}

is_php_file() {
  [[ "$1" == *.php || "$1" == *.blade.php ]]
}

is_blade_file() {
  [[ "$1" == *.blade.php ]]
}

is_test_file() {
  [[ "$1" == tests/* || "$1" == ./tests/* ]] && [[ "$1" == *.php ]]
}

is_js_file() {
  [[ "$1" == *.js || "$1" == *.mjs || "$1" == *.cjs || "$1" == *.vue || "$1" == *.ts || "$1" == *.tsx ]]
}

is_prettier_file() {
  [[ "$1" == *.md || "$1" == *.json || "$1" == *.js || "$1" == *.mjs || "$1" == *.cjs || "$1" == *.vue || "$1" == *.ts || "$1" == *.tsx || "$1" == *.css || "$1" == *.scss || "$1" == *.yml || "$1" == *.yaml ]]
}

is_php_source_path() {
  case "$1" in
    app|./app|app/*|./app/*|\
    bootstrap|./bootstrap|bootstrap/*|./bootstrap/*|\
    config|./config|config/*|./config/*|\
    database|./database|database/*|./database/*|\
    routes|./routes|routes/*|./routes/*)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

has_files_matching() {
  local dir="$1"
  shift
  grep -q . < <(find "$dir" -type f "$@" -print -quit 2>/dev/null)
}

collect_changed_targets() {
  local path

  while IFS= read -r -d '' path; do
    [[ -n "$path" ]] && append_unique ALL_TARGETS "$path"
  done < <(git diff --name-only -z)

  while IFS= read -r -d '' path; do
    [[ -n "$path" ]] && append_unique ALL_TARGETS "$path"
  done < <(git diff --cached --name-only -z)

  while IFS= read -r -d '' path; do
    [[ -n "$path" ]] && append_unique ALL_TARGETS "$path"
  done < <(git ls-files --others --exclude-standard -z)
}

collect_input_targets() {
  local target
  for target in "${INPUT_TARGETS[@]}"; do
    if [[ -e "$target" ]]; then
      append_unique ALL_TARGETS "$target"
    else
      warn "Skipping missing target: $target"
    fi
  done
}

classify_file() {
  local target="$1"

  if is_php_file "$target"; then
    append_unique PHP_TARGETS "$target"
    append_unique PHP_LINT_TARGETS "$target"
    if is_test_file "$target"; then
      append_unique TEST_TARGETS "$target"
    fi
    if ! is_blade_file "$target" && is_php_source_path "$target"; then
      append_unique PHP_SOURCE_TARGETS "$target"
    fi
  fi

  if is_prettier_file "$target"; then
    append_unique PRETTIER_TARGETS "$target"
  fi

  if is_js_file "$target" && [[ "$target" == resources/* || "$target" == ./resources/* ]]; then
    append_unique ESLINT_TARGETS "$target"
  fi
}

classify_directory() {
  local target="$1"

  if has_files_matching "$target" -name '*.php'; then
    append_unique PHP_TARGETS "$target"
    if is_php_source_path "$target"; then
      append_unique PHP_SOURCE_TARGETS "$target"
    fi
    if [[ "$target" == tests || "$target" == ./tests || "$target" == tests/* || "$target" == ./tests/* ]]; then
      append_unique TEST_TARGETS "$target"
    fi
  fi

  if has_files_matching "$target" \( -name '*.md' -o -name '*.json' -o -name '*.js' -o -name '*.mjs' -o -name '*.cjs' -o -name '*.vue' -o -name '*.ts' -o -name '*.tsx' -o -name '*.css' -o -name '*.scss' -o -name '*.yml' -o -name '*.yaml' \); then
    append_unique PRETTIER_TARGETS "$target"
  fi

  if [[ "$target" == resources || "$target" == ./resources || "$target" == resources/* || "$target" == ./resources/* ]] &&
    has_files_matching "$target" \( -name '*.js' -o -name '*.mjs' -o -name '*.cjs' -o -name '*.vue' -o -name '*.ts' -o -name '*.tsx' \); then
    append_unique ESLINT_TARGETS "$target"
  fi
}

classify_targets() {
  local target
  for target in "${ALL_TARGETS[@]}"; do
    [[ -e "$target" ]] || continue
    if [[ -d "$target" ]]; then
      classify_directory "$target"
    else
      classify_file "$target"
    fi
  done
}

parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --fix)
        FIX=1
        ;;
      --changed)
        MODE="changed"
        ;;
      --help|-h)
        usage
        exit 0
        ;;
      *)
        MODE="targets"
        INPUT_TARGETS+=("$1")
        ;;
    esac
    shift
  done
}

prepare_mode() {
  case "$MODE" in
    full)
      TOTAL_STEPS=10
      ;;
    changed)
      has_command git || fail "Required command not found: git"
      collect_changed_targets
      classify_targets
      if [[ ${#ALL_TARGETS[@]} -eq 0 ]]; then
        echo -e "${GREEN}[DONE]${NC} No changed files detected"
        exit 0
      fi
      TOTAL_STEPS=9
      ;;
    targets)
      collect_input_targets
      classify_targets
      if [[ ${#ALL_TARGETS[@]} -eq 0 ]]; then
        echo -e "${GREEN}[DONE]${NC} No valid targets detected"
        exit 0
      fi
      TOTAL_STEPS=9
      ;;
    *)
      fail "Unsupported mode: $MODE"
      ;;
  esac
}

run_composer_validate() {
  has_command composer || fail "Required command not found: composer"
  composer validate --strict
}

run_laravel_about() {
  if [[ -f artisan ]]; then
    php artisan about || true
  else
    warn "Skipping Laravel about: artisan not found"
  fi
}

run_pint_full() {
  if ! has_composer_bin pint; then
    warn "Skipping Pint: vendor/bin/pint not found"
    return 0
  fi

  if [[ "$FIX" -eq 1 ]]; then
    vendor/bin/pint
  else
    vendor/bin/pint --test
  fi
}

run_pint_targeted() {
  if [[ ${#PHP_TARGETS[@]} -eq 0 ]]; then
    success "Pint skipped (no matching PHP/Blade targets)"
    return 0
  fi
  if ! has_composer_bin pint; then
    warn "Skipping Pint: vendor/bin/pint not found"
    return 0
  fi

  if [[ "$FIX" -eq 1 ]]; then
    vendor/bin/pint "${PHP_TARGETS[@]}"
  else
    vendor/bin/pint --test "${PHP_TARGETS[@]}"
  fi
}

run_php_lint_targeted() {
  if [[ ${#PHP_LINT_TARGETS[@]} -eq 0 ]]; then
    success "PHP syntax lint skipped (no matching PHP targets)"
    return 0
  fi

  local file
  for file in "${PHP_LINT_TARGETS[@]}"; do
    if [[ -f "$file" && ! "$file" == *.blade.php ]]; then
      php -l "$file" >/dev/null
    fi
  done
}

run_pest_full() {
  if has_composer_bin pest; then
    vendor/bin/pest
  elif [[ -f artisan ]]; then
    php artisan test
  else
    warn "Skipping tests: Pest and artisan test are unavailable"
  fi
}

run_pest_targeted() {
  if [[ ${#TEST_TARGETS[@]} -eq 0 ]]; then
    success "Pest skipped (no changed test targets)"
    return 0
  fi
  if has_composer_bin pest; then
    vendor/bin/pest "${TEST_TARGETS[@]}"
  elif [[ -f artisan ]]; then
    php artisan test "${TEST_TARGETS[@]}"
  else
    warn "Skipping tests: Pest and artisan test are unavailable"
  fi
}

run_deptrac_full() {
  if ! has_composer_bin deptrac; then
    warn "Skipping Deptrac: vendor/bin/deptrac not found"
    return 0
  fi

  if [[ -f deptrac.yaml ]]; then
    vendor/bin/deptrac analyse deptrac.yaml
  elif [[ -f deptrac.yml ]]; then
    vendor/bin/deptrac analyse deptrac.yml
  else
    warn "Skipping Deptrac: no deptrac.yaml or deptrac.yml found"
  fi
}

run_deptrac_targeted() {
  success "Deptrac skipped in targeted mode (run full gate for architecture rules)"
}

phpmd_file_targets() {
  local target
  local file

  for target in "$@"; do
    if [[ -f "$target" && "$target" == *.php && ! "$target" == *.blade.php ]]; then
      printf '%s\n' "$target"
      continue
    fi

    if [[ -d "$target" ]]; then
      while IFS= read -r file; do
        printf '%s\n' "$file"
      done < <(find "$target" -type f -name '*.php' ! -name '*.blade.php' ! -path '*/vendor/*' ! -path '*/node_modules/*' ! -path '*/database/dumps/*' ! -path '*/tests/coverage/*' | sort)
    fi
  done
}

run_phpmd_for_targets() {
  local -a files=()
  local file

  while IFS= read -r file; do
    [[ -n "$file" ]] && append_unique files "$file"
  done < <(phpmd_file_targets "$@")

  if [[ ${#files[@]} -eq 0 ]]; then
    success "PHPMD skipped (no matching PHP source targets)"
    return 0
  fi

  if [[ -f phpmd.xml ]]; then
    vendor/bin/phpmd "$(IFS=,; echo "${files[*]}")" text phpmd.xml --exclude vendor,node_modules,database/dumps,tests/coverage
  else
    vendor/bin/phpmd "$(IFS=,; echo "${files[*]}")" text cleancode,codesize,controversial,design,naming,unusedcode --exclude vendor,node_modules,database/dumps,tests/coverage
  fi
}

run_phpmd_full() {
  if ! has_composer_bin phpmd; then
    warn "Skipping PHPMD: vendor/bin/phpmd not found"
    return 0
  fi

  local -a targets=()
  local dir
  for dir in app bootstrap config database routes; do
    [[ -d "$dir" ]] && targets+=("$dir")
  done

  if [[ ${#targets[@]} -eq 0 ]]; then
    warn "Skipping PHPMD: no standard Laravel source directories found"
    return 0
  fi

  run_phpmd_for_targets "${targets[@]}"
}

run_phpmd_targeted() {
  if [[ ${#PHP_SOURCE_TARGETS[@]} -eq 0 ]]; then
    success "PHPMD skipped (no matching PHP source targets)"
    return 0
  fi
  if ! has_composer_bin phpmd; then
    warn "Skipping PHPMD: vendor/bin/phpmd not found"
    return 0
  fi

  run_phpmd_for_targets "${PHP_SOURCE_TARGETS[@]}"
}

run_phpstan_full() {
  if ! has_composer_bin phpstan; then
    warn "Skipping PHPStan: vendor/bin/phpstan not found"
    return 0
  fi

  if [[ -f phpstan.neon ]]; then
    vendor/bin/phpstan analyse --memory-limit=1G
  else
    vendor/bin/phpstan analyse app routes config database --memory-limit=1G
  fi
}

run_phpstan_targeted() {
  if [[ ${#PHP_SOURCE_TARGETS[@]} -eq 0 ]]; then
    success "PHPStan skipped (no matching PHP source targets)"
    return 0
  fi
  if ! has_composer_bin phpstan; then
    warn "Skipping PHPStan: vendor/bin/phpstan not found"
    return 0
  fi

  vendor/bin/phpstan analyse --memory-limit=1G "${PHP_SOURCE_TARGETS[@]}"
}

run_rector_full() {
  if ! has_composer_bin rector; then
    warn "Skipping Rector: vendor/bin/rector not found"
    return 0
  fi
  if [[ ! -f rector.php ]]; then
    warn "Skipping Rector: rector.php not found"
    return 0
  fi

  if [[ "$FIX" -eq 1 ]]; then
    vendor/bin/rector process
  else
    vendor/bin/rector process --dry-run
  fi
}

run_rector_targeted() {
  if [[ ${#PHP_SOURCE_TARGETS[@]} -eq 0 ]]; then
    success "Rector skipped (no matching PHP source targets)"
    return 0
  fi
  if ! has_composer_bin rector; then
    warn "Skipping Rector: vendor/bin/rector not found"
    return 0
  fi
  if [[ ! -f rector.php ]]; then
    warn "Skipping Rector: rector.php not found"
    return 0
  fi

  if [[ "$FIX" -eq 1 ]]; then
    vendor/bin/rector process "${PHP_SOURCE_TARGETS[@]}"
  else
    vendor/bin/rector process --dry-run "${PHP_SOURCE_TARGETS[@]}"
  fi
}

run_prettier_full() {
  if [[ ! -f package.json ]]; then
    success "Prettier skipped (package.json not found)"
    return 0
  fi
  if ! has_command npm; then
    warn "Skipping Prettier: npm not found"
    return 0
  fi

  if has_npm_script prettier && [[ "$FIX" -eq 1 ]]; then
    npm run prettier
  elif has_npm_script "prettier:check" && [[ "$FIX" -eq 0 ]]; then
    npm run prettier:check
  elif [[ -x node_modules/.bin/prettier ]]; then
    if [[ "$FIX" -eq 1 ]]; then
      node_modules/.bin/prettier --write --ignore-path=.prettierignore .
    else
      node_modules/.bin/prettier --check --ignore-path=.prettierignore .
    fi
  else
    warn "Skipping Prettier: no npm script or local prettier binary found"
  fi
}

run_prettier_targeted() {
  if [[ ${#PRETTIER_TARGETS[@]} -eq 0 ]]; then
    success "Prettier skipped (no matching text targets)"
    return 0
  fi
  if [[ ! -f package.json ]]; then
    success "Prettier skipped (package.json not found)"
    return 0
  fi
  if ! has_command npm; then
    warn "Skipping Prettier: npm not found"
    return 0
  fi
  if [[ ! -x node_modules/.bin/prettier ]]; then
    warn "Skipping Prettier: node_modules/.bin/prettier not found"
    return 0
  fi

  if [[ "$FIX" -eq 1 ]]; then
    node_modules/.bin/prettier --write --ignore-path=.prettierignore "${PRETTIER_TARGETS[@]}"
  else
    node_modules/.bin/prettier --check --ignore-path=.prettierignore "${PRETTIER_TARGETS[@]}"
  fi
}

run_eslint_full() {
  if [[ ! -f package.json ]]; then
    success "ESLint skipped (package.json not found)"
    return 0
  fi
  if ! has_command npm; then
    warn "Skipping ESLint: npm not found"
    return 0
  fi

  if [[ "$FIX" -eq 1 ]] && has_npm_script "lint:fix"; then
    npm run lint:fix
  elif has_npm_script lint; then
    npm run lint
  elif [[ -x node_modules/.bin/eslint ]]; then
    if [[ "$FIX" -eq 1 ]]; then
      node_modules/.bin/eslint resources --fix
    else
      node_modules/.bin/eslint resources
    fi
  else
    warn "Skipping ESLint: no npm script or local eslint binary found"
  fi
}

run_eslint_targeted() {
  if [[ ${#ESLINT_TARGETS[@]} -eq 0 ]]; then
    success "ESLint skipped (no matching JS targets)"
    return 0
  fi
  if [[ ! -f package.json ]]; then
    success "ESLint skipped (package.json not found)"
    return 0
  fi
  if ! has_command npm; then
    warn "Skipping ESLint: npm not found"
    return 0
  fi
  if [[ ! -x node_modules/.bin/eslint ]]; then
    warn "Skipping ESLint: node_modules/.bin/eslint not found"
    return 0
  fi

  if [[ "$FIX" -eq 1 ]]; then
    node_modules/.bin/eslint "${ESLINT_TARGETS[@]}" --fix
  else
    node_modules/.bin/eslint "${ESLINT_TARGETS[@]}"
  fi
}

run_frontend_targeted() {
  run_prettier_targeted
  run_eslint_targeted
}

ensure_project_root() {
  [[ -f composer.json ]] || fail "Run this script from a Laravel/PHP project root."
  [[ -f artisan ]] || warn "artisan not found; running generic PHP/Laravel-adjacent checks only"
}

parse_args "$@"
ensure_project_root
prepare_mode

info "Mode: ${MODE}; autofix: $([[ "$FIX" -eq 1 ]] && echo yes || echo no)"

if [[ "$MODE" = "full" ]]; then
  run_step "Composer validation" run_composer_validate
  run_step "Laravel application info" run_laravel_about
  run_step "Rector" run_rector_full
  run_step "Laravel Pint" run_pint_full
  run_step "Pest / Laravel tests" run_pest_full
  run_step "PHPStan analysis" run_phpstan_full
  run_step "Deptrac architecture check" run_deptrac_full
  run_step "PHPMD maintainability" run_phpmd_full
  run_step "Prettier" run_prettier_full
  run_step "ESLint" run_eslint_full
else
  run_step "Composer validation" run_composer_validate
  run_step "Rector targeted" run_rector_targeted
  run_step "Laravel Pint targeted" run_pint_targeted
  run_step "PHP syntax lint targeted" run_php_lint_targeted
  run_step "Pest targeted" run_pest_targeted
  run_step "PHPStan targeted" run_phpstan_targeted
  run_step "Deptrac targeted" run_deptrac_targeted
  run_step "PHPMD targeted" run_phpmd_targeted
  run_step "Prettier and ESLint targeted" run_frontend_targeted
fi

echo
echo -e "${GREEN}[DONE]${NC} quality-gate.sh completed successfully"
