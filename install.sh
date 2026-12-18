#!/usr/bin/env bash
set -euo pipefail

source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
install_dir="$HOME/.local/share/NullPass"
bin_dir="$HOME/.local/bin"
desktop_dir="$HOME/.local/share/applications"

if ! command -v python3 >/dev/null; then
    printf '%s\n' 'NullPass requires Python 3.' >&2
    exit 1
fi
if ! python3 -c 'import tkinter' >/dev/null 2>&1; then
    printf '%s\n' 'Install Tkinter from your Linux distribution, then run this installer again.' >&2
    exit 1
fi
mkdir -p "$install_dir"
if ! python3 -m venv "$install_dir/.venv"; then
    printf '%s\n' 'Could not create a virtual environment. Check that your Python venv package is installed.' >&2
    exit 1
fi
python="$install_dir/.venv/bin/python"
"$python" -m pip install cryptography argon2-cffi Pillow
cp "$source_dir/nullpass.py" "$install_dir/"
if [[ -f "$source_dir/icon.png" ]]; then
    cp "$source_dir/icon.png" "$install_dir/"
fi

mkdir -p "$bin_dir" "$desktop_dir"
printf '#!/usr/bin/env bash\nexec %q %q "$@"\n' "$python" "$install_dir/nullpass.py" > "$bin_dir/nullpass"
chmod +x "$bin_dir/nullpass"
cat > "$desktop_dir/nullpass.desktop" <<DESKTOP
[Desktop Entry]
Name=NullPass
Comment=Password manager
Exec="$bin_dir/nullpass"
Icon=$install_dir/icon.png
Terminal=false
Type=Application
Categories=Utility;Security;
DESKTOP
printf 'Installed. Run %s\n' "$bin_dir/nullpass"
