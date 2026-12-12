#!/usr/bin/env bash
# Packs the WordPress plugin into <name>.zip that is ready for upload.

# Uses Linux `zip` or Windows `tar.exe`.
set -euo pipefail
cd "$(dirname "$0")"

plugin_file=$(grep -l '^ \* Plugin Name:' ./*.php | head -n 1)
name=$(basename "$plugin_file" .php)

include=("$name.php" README.md license.txt assets classes templates languages)

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/$name"
for entry in "${include[@]}"; do
  [ -e "$entry" ] && cp -r "$entry" "$tmp/$name/"
done

out="$PWD/$name.zip"
rm -f "$out"
if command -v zip >/dev/null; then
  (cd "$tmp" && zip -qr "$out" "$name")
elif [ -x /c/Windows/System32/tar.exe ]; then
  (cd "$tmp" && /c/Windows/System32/tar.exe -a -cf "$(cygpath -w "$out")" "$name")
else
  echo "zip.sh: needs zip" >&2
  exit 1
fi

echo "Plugin $name: $name.zip"
