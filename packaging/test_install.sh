#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_SH="${SCRIPT_DIR}/install.sh"

assert_eq() {
  local expected="$1"
  local actual="$2"
  local msg="$3"
  if [ "$expected" != "$actual" ]; then
    echo "FAIL: ${msg}: expected '${expected}', got '${actual}'" >&2
    exit 1
  fi
}

check_dry_run() {
  local os_val="$1"
  local arch_val="$2"
  local exp_artifact="$3"
  local out
  out="$(VERSION=1.1.4 GO_ANYTHING_TEST_OS="$os_val" GO_ANYTHING_TEST_ARCH="$arch_val" bash "$INSTALL_SH" --dry-run)"
  local artifact
  artifact="$(printf '%s\n' "$out" | sed -n 's/^artifact=//p')"
  assert_eq "$exp_artifact" "$artifact" "${os_val}/${arch_val}"
}

check_dry_run "Linux" "x86_64" "go-anything_1.1.4_Linux_x86_64.tar.gz"
check_dry_run "Linux" "aarch64" "go-anything_1.1.4_Linux_arm64.tar.gz"
check_dry_run "Darwin" "x86_64" "go-anything_1.1.4_macOS_x86_64.tar.gz"
check_dry_run "Darwin" "arm64" "go-anything_1.1.4_macOS_arm64.tar.gz"

if VERSION=1.1.4 GO_ANYTHING_TEST_OS="Linux" GO_ANYTHING_TEST_ARCH="armv7l" bash "$INSTALL_SH" --dry-run >/dev/null 2>&1; then
  echo "FAIL: expected unsupported architecture armv7l to fail" >&2
  exit 1
fi

echo "PASS: install.sh dry-run platform & architecture matrix verified"
