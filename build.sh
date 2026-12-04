#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

# Build script for floria-toolkit supporting FPC, Blaise, tests, and examples

TARGET="${1:-fpc}"

find_fpcres() {
  if command -v fpcres >/dev/null 2>&1; then
    command -v fpcres
  else
    local fpc_bin
    fpc_bin="$(command -v fpc 2>/dev/null || true)"
    if [ -n "${fpc_bin}" ] && [ -x "$(dirname "${fpc_bin}")/fpcres" ]; then
      echo "$(dirname "${fpc_bin}")/fpcres"
    elif [ -x "${HOME}/fpcup/files/fpc/bin/x86_64-linux/fpcres" ]; then
      echo "${HOME}/fpcup/files/fpc/bin/x86_64-linux/fpcres"
    fi
  fi
}

ensure_icons_res() {
  local res_file="src/main/pascal/ft_icons.res"
  local icon_dir="src/main/resources/icons"
  local need_rebuild=0

  if [ ! -d "${icon_dir}" ]; then
    return 0
  fi

  if [ ! -f "${res_file}" ]; then
    need_rebuild=1
  elif [ -n "$(find "${icon_dir}" -maxdepth 1 -name '*.svg' -newer "${res_file}" -print -quit)" ]; then
    need_rebuild=1
  fi

  if [ "${need_rebuild}" -eq 1 ]; then
    local fpcres_bin
    fpcres_bin="$(find_fpcres)"
    if [ -z "${fpcres_bin}" ]; then
      echo "Error: fpcres binary not found in PATH or FPC bin directory" >&2
      exit 1
    fi
    echo "==> Compiling SVG icon resources into ${res_file}..."
    mkdir -p target
    local rc_file="target/ft_icons.rc"
    : > "${rc_file}"
    for svg in "${icon_dir}"/*.svg; do
      [ -e "${svg}" ] || continue
      local stem res_id
      stem="$(basename "${svg}" .svg)"
      res_id="FT_ICON_$(printf '%s' "${stem}" | tr '[:lower:]-' '[:upper:]_')"
      printf '%s RCDATA "../%s"\n' "${res_id}" "${svg}" >> "${rc_file}"
    done
    "${fpcres_bin}" -of res "${rc_file}" -o "${res_file}"
    touch src/main/pascal/ft.icons.pas
  fi
}

# Locate Blaise binary
BLAISE_BIN="$(which blaise 2>/dev/null || true)"
if [ -z "${BLAISE_BIN}" ] || [ ! -x "${BLAISE_BIN}" ]; then
  if [ -x "${HOME}/blaise/files/releases/v0.15.0-pre/blaise" ]; then
    BLAISE_BIN="${HOME}/blaise/files/releases/v0.15.0-pre/blaise"
  fi
fi

case "${TARGET}" in
  blaise)
    ensure_icons_res
    if [ -z "${BLAISE_BIN}" ]; then
      echo "Error: Blaise compiler binary not found in PATH or ~/blaise/files/releases/v0.15.0-pre/blaise" >&2
      exit 1
    fi
    echo "==> Compiling with Blaise Compiler (${BLAISE_BIN})..."
    shift 1 || true
    pasbuild compile --compiler "${BLAISE_BIN}" "$@"
    ;;
  test)
    ensure_icons_res
    echo "==> Running tests with FPC..."
    shift 1 || true
    pasbuild test "$@"
    ;;
  examples)
    echo "==> Building C examples..."
    shift 1 || true
    ./build_examples.sh "$@"
    ;;
  clean)
    echo "==> Cleaning target artifacts..."
    shift 1 || true
    pasbuild clean "$@"
    ;;
  fpc|*)
    ensure_icons_res
    echo "==> Compiling with Free Pascal Compiler (FPC)..."
    if [ "${TARGET}" = "fpc" ]; then
      shift 1 || true
    fi
    pasbuild compile "$@"
    ;;
esac
