#!/bin/sh
# SPDX-License-Identifier: MIT
# Copyright (c) 2026 Indicogni LLC
#
# Install the pinned tools and check every download against tools.lock (AUTHORING §13.9).
# Nothing from a download runs before its SHA-256 matches. No `curl | sh`.
#
#   scripts/get-tools.sh              elan and the pinned Lean toolchain, then a commit check
#   scripts/get-tools.sh --math       also the Mathlib build cache for math/ (lake exe cache get)
#   scripts/get-tools.sh --gitleaks   also gitleaks into .tools/bin/ (CI)
#
# ELAN_HOME (default ~/.elan) says where elan and its toolchains live.
# Needs curl or wget, tar, one of sha256sum/shasum/openssl, and zstd or unzip.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
tools="$root/.tools"
lockfile="$root/tools.lock"
elan_home=${ELAN_HOME:-$HOME/.elan}

want_math=0 want_gitleaks=0
for arg in "$@"; do
  case "$arg" in
    --math) want_math=1 ;;
    --gitleaks) want_gitleaks=1 ;;
    -h|--help) sed -n '5,14p' "$0"; exit 0 ;;
    *) echo "get-tools: unknown option $arg" >&2; exit 2 ;;
  esac
done

die() { echo "get-tools: $*" >&2; exit 2; }

lock() {
  v=$(sed -n "s/^$1[[:space:]]*=[[:space:]]*//p" "$lockfile" | head -n 1)
  [ -n "$v" ] || die "tools.lock has no $1"
  printf '%s' "$v"
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d ' ' -f 1
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d ' ' -f 1
  elif command -v openssl >/dev/null 2>&1; then openssl dgst -sha256 "$1" | sed 's/.*= *//'
  else die "need sha256sum, shasum or openssl"
  fi
}

fetch() { # url dest
  if command -v curl >/dev/null 2>&1; then curl -fsSL --retry 3 --proto '=https' --tlsv1.2 -o "$2" "$1"
  elif command -v wget >/dev/null 2>&1; then wget -q --https-only -O "$2" "$1"
  else die "need curl or wget"
  fi
}

# fetch_verified <sha256> <dest> <url>: download, keep the file only if its checksum matches.
fetch_verified() {
  want=$1 dest=$2 url=$3 tmp="$2.part"
  rm -f "$tmp"
  echo "get-tools: downloading $url"
  fetch "$url" "$tmp" || { rm -f "$tmp"; return 1; }
  got=$(sha256 "$tmp")
  if [ "$got" = "$want" ]; then mv "$tmp" "$dest"; echo "get-tools:   SHA-256 ok ($want)"; return 0; fi
  rm -f "$tmp"
  echo "get-tools:   SHA-256 mismatch: got $got, tools.lock pins $want; discarded" >&2
  return 1
}

platform() {
  os=$(uname -s) arch=$(uname -m)
  case "$os" in Linux) os=linux ;; Darwin) os=mac ;; *) die "no pinned download for $os; on Windows use scripts\\get-tools.ps1" ;; esac
  case "$arch" in x86_64|amd64) arch=x64 ;; aarch64|arm64) arch=aarch64 ;; *) die "no pinned download for $arch" ;; esac
  printf '%s-%s' "$os" "$arch"
}

p=$(platform)
mkdir -p "$tools"

# --- elan ---------------------------------------------------------------------------------
elan="$elan_home/bin/elan"
if [ -x "$elan" ]; then
  echo "get-tools: elan already installed ($("$elan" --version 2>/dev/null || echo "version unknown"))"
else
  archive="$tools/elan.tar.gz"
  fetch_verified "$(lock "elan.$p.sha256")" "$archive" "$(lock "elan.$p.url")" \
    || die "the elan download did not match tools.lock"
  rm -rf "$tools/elan.unpack"; mkdir -p "$tools/elan.unpack"
  tar -xzf "$archive" -C "$tools/elan.unpack"
  ELAN_HOME="$elan_home" "$tools/elan.unpack/elan-init" -y --no-modify-path --default-toolchain none
  rm -rf "$tools/elan.unpack" "$archive"
  echo "get-tools: elan $(lock elan.version) installed into $elan_home"
fi

# --- the Lean toolchain -------------------------------------------------------------------
commit=$(lock lean.commit)
tc="$elan_home/toolchains/$(lock lean.elan-dir)"
tc_commit() { "$tc/bin/lean" --version 2>/dev/null | sed -n 's/.*commit \([0-9a-f]*\).*/\1/p'; }
if [ -x "$tc/bin/lean" ]; then
  [ "$(tc_commit)" = "$commit" ] \
    || die "$tc exists but its lean prints commit '$(tc_commit)', not $commit. Remove that folder and run this script again."
  echo "get-tools: $(lock lean.toolchain) already installed (commit $commit)"
else
  if command -v zstd >/dev/null 2>&1; then
    kind=tar.zst url=$(lock "lean.$p.url") sum=$(lock "lean.$p.sha256")
  elif command -v unzip >/dev/null 2>&1; then
    kind=zip url=$(lock "lean.$p.zip.url") sum=$(lock "lean.$p.zip.sha256")
  else
    die "need zstd (preferred) or unzip to unpack the Lean toolchain"
  fi
  archive="$tools/lean-toolchain.$kind"
  fetch_verified "$sum" "$archive" "$url" || die "the Lean toolchain download did not match tools.lock"
  unpack="$elan_home/toolchains/.unpack-$$"
  rm -rf "$unpack"; mkdir -p "$unpack"
  if [ "$kind" = tar.zst ]; then zstd -dc "$archive" | tar -xf - -C "$unpack"; else unzip -q "$archive" -d "$unpack"; fi
  top=$(find "$unpack" -mindepth 1 -maxdepth 1 -type d | head -n 1)
  [ -x "$top/bin/lean" ] || die "the archive did not contain bin/lean"
  mv "$top" "$tc"
  rm -rf "$unpack" "$archive"
  [ "$(tc_commit)" = "$commit" ] || die "the installed lean prints commit '$(tc_commit)', not $commit"
  echo "get-tools: $(lock lean.toolchain) installed into $tc (commit $commit)"
fi

# --- Mathlib cache (math package) -----------------------------------------------------------
if [ "$want_math" = 1 ]; then
  rev=$(lock mathlib.rev)
  grep -q "\"rev\": \"$rev\"" "$root/math/lake-manifest.json" \
    || die "math/lake-manifest.json does not pin Mathlib $rev (tools.lock)"
  echo "get-tools: fetching the Mathlib build cache for math/ (several GB; see START.md)"
  (cd "$root/math" && PATH="$elan_home/bin:$PATH" lake exe cache get)
fi

# --- gitleaks (CI) --------------------------------------------------------------------------
if [ "$want_gitleaks" = 1 ]; then
  archive="$tools/gitleaks.tar.gz"
  fetch_verified "$(lock "gitleaks.$p.sha256")" "$archive" "$(lock "gitleaks.$p.url")" \
    || die "the gitleaks download did not match tools.lock"
  mkdir -p "$tools/bin"
  tar -xzf "$archive" -C "$tools/bin" gitleaks
  rm -f "$archive"; chmod +x "$tools/bin/gitleaks"
  echo "get-tools: gitleaks $(lock gitleaks.version) in .tools/bin/"
fi

# ./prove finds elan by itself; the line below puts `lake` and `lean` on PATH in every new terminal
case "$(basename "${SHELL:-sh}")" in
  zsh) profile="~/.zprofile" ;;
  bash) if [ "$(uname -s)" = Darwin ]; then profile="~/.bash_profile"; else profile="~/.bashrc"; fi ;;
  *) profile="~/.profile" ;;
esac
case ":$PATH:" in
  *":$elan_home/bin:"*) ;;
  *) echo "get-tools: to have lean and lake in every new terminal, add this line to $profile:"
     echo "  export PATH=\"$elan_home/bin:\$PATH\""
     echo "get-tools: (for this terminal only, run the same line now)" ;;
esac
echo "get-tools: done. Next: ./prove doctor"
