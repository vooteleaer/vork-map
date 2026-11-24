#!/bin/sh
# Makes the vØrk Map package for Haiku (an hpkg) from the app folder
# build.sh made: the app with its library in apps/vork_map, and an
# entry in the Deskbar's Applications menu. vØrk storage itself (the daemon, vorkd) comes
# from vØrk storage's package (vork_storage).
#
#     haiku/build.sh && haiku/package.sh
#     pkgman install haiku/build/vork_map-<version>-x86_64.hpkg
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)
APP=$HERE/build/Map
STAGE=$HERE/build/package
# The revision: the commit count (vØrk storage docs/storage/versioning.md), given as REVISION
# where the sources are copied without .git.
REVISION=${REVISION:-$(git -C "$ROOT" rev-list --count HEAD 2>/dev/null)}
VERSION=$(sed -n 's/^version = "\(.*\)"/\1/p' "$ROOT/Cargo.toml" | head -1 | tr -d '\r')-${REVISION:?no REVISION (the commit count)}
ARCH=x86_64

for f in Map lib/libvork_map.so; do
	[ -f "$APP/$f" ] || { echo "missing $APP/$f: build it first" >&2; exit 1; }
done

rm -rf "${STAGE:?}"
mkdir -p "$STAGE/apps" "$STAGE/data/deskbar/menu/Applications"
cp -a "$APP" "$STAGE/apps/vork_map"
ln -s ../../../../apps/vork_map/Map \
	"$STAGE/data/deskbar/menu/Applications/vØrk Map"

cat > "$STAGE/.PackageInfo" <<EOF
name			vork_map
version			$VERSION
architecture	$ARCH
summary			"Map on vØrk storage"
description		"Map on vØrk storage: every record with a place (photos where they were taken, contacts where they live, events where they happen) on maps from map libraries in vØrk storage, never from the internet; the map drawn by the app from the library's own style. A working prototype."
packager		"vØrk <https://github.com/vooteleaer/vork-map>"
vendor			"vØrk"
licenses {
	"MIT"
}
copyrights {
	"2026 vØrk contributors"
}
provides {
	vork_map = $VERSION
	app:vork_map = $VERSION
}
requires {
	haiku
	vork_storage
	lib:libgcc_s
	lib:libstdc++
}
urls {
	"https://github.com/vooteleaer/vork-map"
}
EOF

PKG=$HERE/build/vork_map-$VERSION-$ARCH.hpkg
rm -f "$PKG"
package create -C "$STAGE" "$PKG"
echo "== $PKG"
package list "$PKG" | tail -12
