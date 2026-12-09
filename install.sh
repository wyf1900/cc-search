#!/usr/bin/env bash
# Install cc-search onto your PATH via a symlink.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)/cc-search"
dest="${1:-$HOME/.local/bin}"

mkdir -p "$dest"
chmod +x "$src"
ln -sf "$src" "$dest/cc-search"

echo "Linked $dest/cc-search -> $src"
case ":$PATH:" in
  *":$dest:"*) echo "'$dest' is on your PATH. Run: cc-search <query>" ;;
  *) echo "NOTE: '$dest' is not on your PATH. Add it, e.g.:"
     echo "  echo 'export PATH=\"$dest:\$PATH\"' >> ~/.zshrc" ;;
esac
