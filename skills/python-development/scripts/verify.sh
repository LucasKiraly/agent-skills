#!/usr/bin/env bash
set -euo pipefail

# Verify Python code using ruff, ty, and pytest.
# Prefers uv by default, falling back to active venv, .venv/bin, or PATH.
# Usage: verify.sh [paths...]

HAS_UV=0
if command -v uv >/dev/null 2>&1; then
  HAS_UV=1
fi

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
TOOL_CMD=()

resolve_tool() {
  local tool="$1"
  local allow_global="${2:-1}"
  TOOL_CMD=()

  if [ "$HAS_UV" -eq 1 ] && uv run --no-sync "$tool" --version >/dev/null 2>&1; then
    TOOL_CMD=(uv run --no-sync "$tool")
    return 0
  fi

  if [ -n "${VIRTUAL_ENV:-}" ] && [ -x "${VIRTUAL_ENV}/bin/$tool" ]; then
    TOOL_CMD=("${VIRTUAL_ENV}/bin/$tool")
    return 0
  fi

  if [ -x ".venv/bin/$tool" ]; then
    TOOL_CMD=(".venv/bin/$tool")
    return 0
  fi

  if [ "$allow_global" -eq 1 ] && command -v "$tool" >/dev/null 2>&1; then
    TOOL_CMD=("$tool")
    return 0
  fi

  return 1
}

run_check() {
  local label="$1"
  shift
  printf '==> %s\n' "$label"
  if ! "$@"; then
    FAILED=1
  fi
}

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

# 1. Ruff (lint + format)
if resolve_tool ruff; then
  RUFF_CMD=("${TOOL_CMD[@]}")
  run_check "ruff check" "${RUFF_CMD[@]}" check "${TARGETS[@]}"
  run_check "ruff format --check" "${RUFF_CMD[@]}" format --check "${TARGETS[@]}"
else
  printf '[skip] ruff not found\n'
  MISSING_TOOLS+=("ruff")
fi

# 2. ty (type check)
if resolve_tool ty; then
  TY_CMD=("${TOOL_CMD[@]}")
  run_check "ty check" "${TY_CMD[@]}" check "${TARGETS[@]}"
else
  printf '[skip] ty not found\n'
  MISSING_TOOLS+=("ty")
fi

# 3. pytest (unit tests)
PYTEST_ALLOW_GLOBAL=1
if [ -d ".venv" ] || [ -n "${VIRTUAL_ENV:-}" ]; then
  PYTEST_ALLOW_GLOBAL=0
fi

if resolve_tool pytest "$PYTEST_ALLOW_GLOBAL"; then
  PYTEST_CMD=("${TOOL_CMD[@]}")
  if [ "$#" -eq 0 ]; then
    run_pytest "${PYTEST_CMD[@]}"
  elif [ "${#PYTEST_TARGETS[@]}" -gt 0 ]; then
    run_pytest "${PYTEST_CMD[@]}" "${PYTEST_TARGETS[@]}"
  else
    printf '[info] no test paths provided; skipping pytest\n'
  fi
else
  printf '[skip] pytest not found\n'
  MISSING_TOOLS+=("pytest")
fi

if [ "${#MISSING_TOOLS[@]}" -gt 0 ]; then
  printf '\nMissing tools: %s\n' "${MISSING_TOOLS[*]}"
  if [ "$HAS_UV" -eq 1 ]; then
    printf 'Suggested install: uv add --dev %s\n' "${MISSING_TOOLS[*]}"
  else
    printf 'Suggested install: uv add --dev %s (or: pip install %s)\n' "${MISSING_TOOLS[*]}" "${MISSING_TOOLS[*]}"
  fi
fi

exit "$FAILED"
