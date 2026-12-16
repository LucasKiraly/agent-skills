#!/usr/bin/env bash
set -euo pipefail

# Automated verification for uv-managed Python projects (ruff, ty, and pytest).
# Skips cleanly when uv is unavailable or the directory is not a uv project
# (requires both pyproject.toml and uv.lock).
# Usage: verify.sh [paths...]

# 1. Pre-checks: only run in uv-managed projects so legacy/pip repos are left untouched.
if ! command -v uv >/dev/null 2>&1; then
  printf '[skip] uv is not installed. Skipping automated verification.\n'
  exit 0
fi

MISSING_PROJECT_FILES=()
if [ ! -f "pyproject.toml" ]; then
  MISSING_PROJECT_FILES+=("pyproject.toml")
fi
if [ ! -f "uv.lock" ]; then
  MISSING_PROJECT_FILES+=("uv.lock")
fi

if [ "${#MISSING_PROJECT_FILES[@]}" -gt 0 ]; then
  if [ "${#MISSING_PROJECT_FILES[@]}" -eq 2 ]; then
    missing_desc="pyproject.toml and uv.lock"
  else
    missing_desc="${MISSING_PROJECT_FILES[0]}"
  fi
  printf '[skip] Not a uv project (missing %s). Skipping automated verification.\n' "$missing_desc"
  exit 0
fi

# 2. Target selection: ruff and ty inspect all given paths (or "." if none are given),
# while pytest only receives test files or test directories so passing production files
# alone does not fail with empty test collection.
TARGETS=()
PYTEST_TARGETS=()
if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
  for path in "$@"; do
    base="$(basename "$path")"
    if [ -d "$path" ]; then
      case "$path" in
        .|./|tests|tests/*|*/tests|*/tests/*)
          PYTEST_TARGETS+=("$path")
          ;;
      esac
    else
      case "$base" in
        test_*.py|*_test.py)
          PYTEST_TARGETS+=("$path")
          ;;
      esac
    fi
  done
else
  TARGETS=(".")
fi

MISSING_TOOLS=()
FAILED=0

# Check whether a tool is installed in the project's uv environment without syncing
# or modifying dependencies on the fly (--no-sync).
has_tool() {
  local tool="$1"
  uv run --no-sync "$tool" --version >/dev/null 2>&1
}

# Run a check and record failure instead of exiting immediately, so all available
# checks report their results in a single pass.
run_check() {
  local label="$1"
  shift
  printf '==> %s\n' "$label"
  if ! "$@"; then
    FAILED=1
  fi
}

# Run pytest and treat exit code 5 ("no tests collected") as a skip rather than an error.
run_pytest() {
  printf '==> pytest\n'
  set +e
  "$@"
  local rc=$?
  set -e
  if [ "$rc" -eq 5 ]; then
    printf '[skip] no tests collected\n'
  elif [ "$rc" -ne 0 ]; then
    FAILED=1
  fi
}

# 3. Ruff: lint rules and code formatting check.
if has_tool ruff; then
  run_check "ruff check" uv run --no-sync ruff check "${TARGETS[@]}"
  run_check "ruff format --check" uv run --no-sync ruff format --check "${TARGETS[@]}"
else
  printf '[skip] ruff not found\n'
  MISSING_TOOLS+=("ruff")
fi

# 4. ty: static type checking.
if has_tool ty; then
  run_check "ty check" uv run --no-sync ty check "${TARGETS[@]}"
else
  printf '[skip] ty not found\n'
  MISSING_TOOLS+=("ty")
fi

# 5. pytest: unit tests for the repository (no args) or the matching test paths.
if has_tool pytest; then
  if [ "$#" -eq 0 ]; then
    run_pytest uv run --no-sync pytest
  elif [ "${#PYTEST_TARGETS[@]}" -gt 0 ]; then
    run_pytest uv run --no-sync pytest "${PYTEST_TARGETS[@]}"
  else
    printf '[info] no test paths provided, skipping pytest\n'
  fi
else
  printf '[skip] pytest not found\n'
  MISSING_TOOLS+=("pytest")
fi

# 6. Report any missing dev tools so the user can confirm before installing them.
if [ "${#MISSING_TOOLS[@]}" -gt 0 ]; then
  printf '\nMissing tools: %s\n' "${MISSING_TOOLS[*]}"
  printf 'Suggested install: uv add --dev %s\n' "${MISSING_TOOLS[*]}"
fi

exit "$FAILED"
