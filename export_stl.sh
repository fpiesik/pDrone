#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

model=OpenFrame_V2
mkdir -p stl
tmp=$(mktemp -d stl/.export.XXXXXX)
trap 'rm -rf -- "$tmp"' EXIT

# Die Baugruppenansicht enthält auch Platzhalter für die Elektronik.
for part in frame camera gps tray probe contact motor_test; do
    file="${model}_${part}.stl"
    echo "Exportiere $file"
    openscad -D "part=\"$part\"" -o "$tmp/$file" "$model.scad"
    test -s "$tmp/$file"
done

mv -- "$tmp"/*.stl stl/
echo "Export abgeschlossen in $PWD/stl"
