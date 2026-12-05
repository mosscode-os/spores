# Spores

**English** · [Deutsch](README.de.md)

> [!WARNING]
> **Never tested on real hardware.** Mosscode has so far only run in the desktop simulator and in host tests. The drivers for the M5Stack PaperMono (e-paper, touch, LoRa, NFC, power) have not run on a real device yet; hardware bring-up starts in mid-December 2026. Flashing may fail or leave the device in a state that needs recovery. Use at your own risk.

Catalog of the app store of [Mosscode](https://github.com/mosscode-os/mosscode). Each app is only a reference to its source code here; it is built, packed and signed from exactly that source. This way every package matches the code it was made from.

This is what the store looks like in the simulator (German UI):

<table>
<tr><td align="center"><img src="docs/images/07-store.png" width="200" alt="Store"><br>Store</td><td align="center"><img src="docs/images/85-store-suche.png" width="200" alt="Store: search"><br>Store: search</td><td align="center"><img src="docs/images/08-store-details.png" width="200" alt="Store: details"><br>Store: details</td><td align="center"><img src="docs/images/09-store-rechte.png" width="200" alt="Store: capabilities when installing"><br>Store: capabilities when installing</td></tr>
</table>

## Layout

```
apps/<id>/spore.json   source of the app: repo, commit, path
sdk.txt                SDK version used for building
tools/build.sh         builds all apps and writes the signed catalog
```

`spore.json`:

```json
{
  "source": "https://github.com/mosscode-os/counter.git",
  "commit": "<full commit hash>",
  "path": "."
}
```

Each app has its own repo; the commit is that of its version tag. The path contains `app.json` (see [SDK](https://github.com/mosscode-os/sdk/blob/main/README.md#building-a-package)), the C sources and optionally `assets/`. The folder name under `apps/` must be the `id` of the app.

## Building the catalog

Needs git, python3, clang with the `wasm32` target and the `spore` tool from the OS repo (`cmake -S host -B build-host` in `mosscode`).

```sh
tools/build.sh --check          # only build and check (for pull requests)
tools/build.sh dist/            # build and sign -> dist/index.json, index.json.sig, *.spore
```

Signing uses the catalog key from `MC_CATALOG_KEY` (default `~/.config/mosscode/keys/catalog-official.key`). The secret key never belongs in this repo; the device trusts the public key in `mosscode/main/mc_catalog_keys.h`.

The catalog carries a timestamp. A device rejects a catalog that is older than the last one it loaded, so nobody can replay old, faulty versions.

## On the device

With Wi-Fi, the store app loads the catalog itself: from `https://github.com/mosscode-os/spores/releases/latest/download` (`index.json`, `index.json.sig`). It replaces the catalog on the card only if it is correctly signed and not older; it downloads packages when installing.

Without a network, the SD card still works: copy the contents of `dist/` to `/store/` on the card. The store app reads `store/index.json`, verifies the signature and installs packages from the same folder to `/apps/<id>/`. Installed apps then look like this in the store:

<table>
<tr><td align="center"><img src="docs/images/10-store-installiert.png" width="200" alt="Store: installed"><br>Store: installed</td></tr>
</table>

## Submitting an app

Pull request with a new folder `apps/<id>/spore.json`. The manifest, size and capabilities are checked. Apps with `LORA_TX`, `SECRETS` or `BACKGROUND` need a human review. Signing happens only after the merge.

## License

The tools are under MIT, see [LICENSE](LICENSE). Each app has the license of its source repo.
