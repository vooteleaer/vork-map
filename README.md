# vØrk Map

A map on [vØrk storage](https://github.com/vooteleaer/vork-storage): every record that says where it is (`geo`, or a labelled `geo:<label>` such as a contact's home, ADR-0027), whatever it is: photos, contacts, events, saved places. The map owns none of them; it shows them, and lets you place a contact or an event whose address has no coordinates yet.

> A demo app of [vØrk storage](https://github.com/vooteleaer/vork-storage), part of its test release. To try it, start with [getting started](https://github.com/vooteleaer/vork-storage/blob/main/docs/getting-started.md). The ADRs named here are vØrk storage's, in [docs/adr](https://github.com/vooteleaer/vork-storage/tree/main/docs/adr).
>
> **Get it** from the [releases](https://github.com/vooteleaer/vork-map/releases): Android (`.apk`), Windows (`.exe`), Debian and Ubuntu (`.deb`, Debian 13 / Ubuntu 24.04 and newer) and Haiku (`.hpkg`), beside vØrk and [vØrk storage](https://github.com/vooteleaer/vork-storage/releases).

- **No internet services.** The map itself is a vØrk storage library too (ADR-0028): vector tiles as records, followed like any library and kept or fetched as needed, so it works offline and over vØrk alone. Addresses and places to search come from libraries as well (built from OpenStreetMap with `import/`).
- **Libraries, not layers:** the sidebar lists your libraries (with the public ones heard announced above them); each is shown or not, with how many places it has.
- **Search** in the bar at the top: addresses and places in the libraries shown, as you type.
- Markers grouped by zoom (tens of thousands of photos stay usable); a photo's marker opens it, a contact's or an event's shows what it is.

`core/` talks to `vorkd` through libvork. Front ends:
- `gtk/`: Linux (GTK 4, libadwaita, libshumate). Build on Linux (or WSL): `cargo build -p vork-map-gtk`.
- `android/`: the phone app (Kotlin, Compose, the core through JNI). It asks the vØrk storage app (`org.vork.storage`) for each connection to `vorkd`, like the other vØrk storage apps. Build: `powershell -ExecutionPolicy Bypass -File android\build-apk.ps1 [-Abis arm64-v8a]` (NDK 27, JDK 17, vork next to this repository).
- `windows/`: Windows (plain Win32, Direct2D). Build: `cargo build -p vork-map-win`.
- `haiku/`: a BeAPI app over the core's C API.

## Making map libraries

`import/` builds them:

```sh
# tiles (from tilemaker) into a library, one record per tile, then publish it
vork-map-import tiles DIR --ns eesti-kaart --name "Eesti" --style styles/osm-light.json
# places and addresses from an OpenStreetMap extract
osmium export poi.osm.pbf -f geojsonseq -a type,id | import/osm-places.py > places.jsonl
vork-map-import places places.jsonl --ns eesti-kohad
```

Announce the library (`vork-storage library announce NS`) and every vØrk storage node that hears it can follow it.

## License

[MIT](LICENSE)
