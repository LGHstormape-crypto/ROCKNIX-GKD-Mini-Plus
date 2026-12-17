#!/bin/bash
# Clean exact ROCKNIX package stamps and install_pkg directories without wildcard sibling collisions.
# Usage: clean-pkg.sh [--dry-run] <pkg> [<pkg>...]
set -euo pipefail

DRY_RUN=0
PKGS=()

usage() {
  echo "Usage: $(basename "$0") [--dry-run] <pkg> [<pkg>...]" >&2
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run|-n)
      DRY_RUN=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    -*)
      echo "ERROR: unknown option: $1" >&2
      usage
      exit 1
      ;;
    *)
      PKGS+=("$1")
      shift
      ;;
  esac
done

if [ ${#PKGS[@]} -eq 0 ]; then
  echo "ERROR: at least one exact package name is required" >&2
  usage
  exit 1
fi

for pkg in "${PKGS[@]}"; do
  case "$pkg" in
    ""|"."|".."|*'*'*|*'?'*|*'['*|*']'*|*'/'*|*'\\'*|*' '*|*$'\t'*)
      echo "ERROR: invalid package name (wildcards/paths/whitespace forbidden): $pkg" >&2
      exit 1
      ;;
  esac
  if [[ ! "$pkg" =~ ^[A-Za-z0-9._+-]+$ ]]; then
    echo "ERROR: unsupported characters in package name: $pkg" >&2
    exit 1
  fi
done

find_build_dirs() {
  if [ -d "$PWD" ] && compgen -G "$PWD/build.*" >/dev/null 2>&1; then
    printf '%s\n' "$PWD"/build.*
  elif [ -d "$HOME/gkd-rocknix/distribution" ] && compgen -G "$HOME/gkd-rocknix/distribution/build.*" >/dev/null 2>&1; then
    printf '%s\n' "$HOME/gkd-rocknix/distribution"/build.*
  fi
}

mapfile -t BUILD_DIRS < <(find_build_dirs)
if [ ${#BUILD_DIRS[@]} -eq 0 ]; then
  echo "ERROR: no build.* directory found under $PWD or ~/gkd-rocknix/distribution" >&2
  exit 1
fi

remove_target() {
  local p="$1"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] rm -rf $p"
  else
    rm -rf -- "$p"
    echo "removed: $p"
  fi
}

for bdir in "${BUILD_DIRS[@]}"; do
  [ -d "$bdir" ] || continue
  for pkg in "${PKGS[@]}"; do
    matched=0

    if [ -e "$bdir/.stamps/$pkg" ]; then
      remove_target "$bdir/.stamps/$pkg"
      matched=$((matched + 1))
    fi

    if [ -d "$bdir/install_pkg" ]; then
      for entry in "$bdir/install_pkg/$pkg" "$bdir/install_pkg/${pkg}-"*; do
        [ -e "$entry" ] || continue
        base=$(basename "$entry")
        if [ "$base" = "$pkg" ] || [ "$base" = "${pkg}-" ]; then
          remove_target "$entry"
          matched=$((matched + 1))
        else
          rest="${base#"${pkg}-"}"
          # Match numeric versions (1.2.3), v-prefixed (v1.2), or 7..40-char hex git SHAs; never sibling names like pkg-joypad/pkg-config/pkg-abc
          if [[ "$rest" =~ ^[0-9] || "$rest" =~ ^v[0-9] || "$rest" =~ ^[0-9a-fA-F]{7,40}($|-) ]]; then
            remove_target "$entry"
            matched=$((matched + 1))
          fi
        fi
      done
    fi

    if [ "$matched" -eq 0 ]; then
      echo "note: nothing matched for '$pkg' in $bdir"
    fi
  done
done
