#!/bin/bash
set -e
cd "$(dirname "$0")"

OK=0
DIRS=(
    "${XDG_DATA_HOME:-$HOME/.local/share}/obs-studio"
    "$HOME/.var/app/com.obsproject.Studio/data/obs-studio"
    "$HOME/snap/obs-studio/current/.local/share/obs-studio"
)

for dir in "${DIRS[@]}"; do
    if [ -d "$dir" ]; then
        set -x
        mkdir -p "${dir}/plugins/"
        cp -R droidcam-obs "${dir}/plugins/"
        set +x
        OK=1
    fi
done

if [ $OK == 0 ]; then
    echo "OBS Studio data folder not found!"
    echo "Checked:"
    printf '  %s\n' "${DIRS[@]}"
    exit 1
fi

echo "Done"
