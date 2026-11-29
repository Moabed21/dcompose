#!/bin/sh
# Install dcompose on Linux or macOS:
#
#   curl -fsSL https://raw.githubusercontent.com/Moabed21/dcompose/main/install.sh | sh
#
# Options (environment variables):
#   DCOMPOSE_VERSION      version to install, e.g. v1.0.0 (default: latest release)
#   DCOMPOSE_INSTALL_DIR  where to put the binary (default: /usr/local/bin if
#                         writable, otherwise ~/.local/bin)
set -eu

REPO="Moabed21/dcompose"

say() { printf '%s\n' "$*"; }
fail() { printf 'dcompose install: %s\n' "$*" >&2; exit 1; }

fetch() { # fetch URL [OUTPUT]
	if command -v curl >/dev/null 2>&1; then
		if [ $# -eq 2 ]; then curl -fsSL -o "$2" "$1"; else curl -fsSL "$1"; fi
	elif command -v wget >/dev/null 2>&1; then
		if [ $# -eq 2 ]; then wget -qO "$2" "$1"; else wget -qO- "$1"; fi
	else
		fail "curl or wget is required"
	fi
}

case "$(uname -s)" in
	Linux) os=linux ;;
	Darwin) os=darwin ;;
	*) fail "unsupported OS $(uname -s); on Windows use install.ps1 (see the README)" ;;
esac
case "$(uname -m)" in
	x86_64 | amd64) arch=amd64 ;;
	aarch64 | arm64) arch=arm64 ;;
	*) fail "unsupported CPU $(uname -m); build from source instead (see the README)" ;;
esac

version="${DCOMPOSE_VERSION:-}"
if [ -z "$version" ]; then
	if command -v curl >/dev/null 2>&1; then
		# The latest-release page redirects to .../releases/tag/<version>.
		url=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest") || url=""
		version="${url##*/}"
	else
		version=$(fetch "https://api.github.com/repos/$REPO/releases/latest" |
			sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1) || version=""
	fi
	case "$version" in
		v*) ;;
		*) fail "could not find the latest release (is there one yet?)" ;;
	esac
fi

name="dcompose_${version}_${os}_${arch}"
base="https://github.com/$REPO/releases/download/$version"
tmp=$(mktemp -d 2>/dev/null || mktemp -d -t dcompose)
trap 'rm -rf "$tmp"' EXIT INT TERM

say "Downloading dcompose $version for $os/$arch..."
fetch "$base/$name.tar.gz" "$tmp/$name.tar.gz" || fail "download failed: $base/$name.tar.gz"
fetch "$base/checksums.txt" "$tmp/checksums.txt" || fail "download failed: $base/checksums.txt"

expected=$(awk -v f="$name.tar.gz" '$2 == f { print $1 }' "$tmp/checksums.txt")
[ -n "$expected" ] || fail "$name.tar.gz is not listed in checksums.txt"
if command -v sha256sum >/dev/null 2>&1; then
	actual=$(sha256sum "$tmp/$name.tar.gz" | awk '{ print $1 }')
else
	actual=$(shasum -a 256 "$tmp/$name.tar.gz" | awk '{ print $1 }')
fi
[ "$expected" = "$actual" ] || fail "checksum mismatch; the download may be corrupted, please try again"

tar -xzf "$tmp/$name.tar.gz" -C "$tmp"

dir="${DCOMPOSE_INSTALL_DIR:-}"
if [ -z "$dir" ]; then
	if [ -d /usr/local/bin ] && [ -w /usr/local/bin ]; then
		dir=/usr/local/bin
	else
		dir="$HOME/.local/bin"
	fi
fi
mkdir -p "$dir"
cp "$tmp/$name/dcompose" "$dir/dcompose.new"
chmod 755 "$dir/dcompose.new"
mv -f "$dir/dcompose.new" "$dir/dcompose"

say "Installed $("$dir/dcompose" --version) to $dir/dcompose"
case ":$PATH:" in
	*":$dir:"*) say "Run it with: dcompose" ;;
	*)
		say ""
		say "$dir is not on your PATH yet. Add this line to your shell profile"
		say "(~/.bashrc, ~/.zshrc, ...), then open a new terminal:"
		say "  export PATH=\"$dir:\$PATH\""
		;;
esac
