# Spores

Katalog des App-Stores von [Mosscode](https://github.com/mosscode-os/mosscode). Jede App liegt hier nur als Verweis auf ihren Quellcode; gebaut, gepackt und signiert wird sie aus genau dieser Quelle. So passt jedes Paket zum Code, aus dem es entstanden ist.

## Aufbau

```
apps/<id>/spore.json   Quelle der App: Repo, Commit, Pfad
sdk.txt                SDK-Version, mit der gebaut wird
tools/build.sh         baut alle Apps und schreibt den signierten Katalog
```

`spore.json`:

```json
{
  "source": "https://github.com/mosscode-os/counter.git",
  "commit": "<voller Commit-Hash>",
  "path": "."
}
```

Jede App hat ihr eigenes Repo; der Commit ist der ihres Versions-Tags. Im Pfad liegen `app.json` (siehe [SDK](https://github.com/mosscode-os/sdk#paket-bauen)), die C-Quellen und optional `assets/`. Der Ordnername unter `apps/` muss die `id` der App sein.

## Katalog bauen

Braucht git, python3, clang mit dem Ziel `wasm32` und das Werkzeug `spore` aus dem OS-Repo (`cmake -S host -B build-host` in `mosscode`).

```sh
tools/build.sh --check          # nur bauen und prüfen (für Pull Requests)
tools/build.sh dist/            # bauen und signieren -> dist/index.json, index.json.sig, *.spore
```

Signiert wird mit dem Katalogschlüssel aus `MC_CATALOG_KEY` (Standard `~/.config/mosscode/keys/catalog-official.key`). Der geheime Schlüssel gehört nie in dieses Repo; das Gerät vertraut dem öffentlichen Schlüssel in `mosscode/main/mc_catalog_keys.h`.

Der Katalog trägt einen Zeitstempel. Ein Gerät lehnt einen Katalog ab, der älter ist als der zuletzt geladene, damit niemand alte, fehlerhafte Versionen zurückspielen kann.

## Auf das Gerät

Bis es WLAN gibt, kommt der Katalog über die SD-Karte: den Inhalt von `dist/` nach `/store/` auf der Karte kopieren. Die Store-App liest `store/index.json`, prüft die Signatur und installiert Pakete aus demselben Ordner nach `/apps/<id>/`.

## App einreichen

Pull Request mit einem neuen Ordner `apps/<id>/spore.json`. Geprüft werden Manifest, Größe und Rechte. Apps mit `LORA_TX`, `SECRETS` oder `BACKGROUND` brauchen ein menschliches Review. Signiert wird erst nach dem Merge.

## Lizenz

Die Werkzeuge stehen unter MIT, siehe [LICENSE](LICENSE). Jede App hat die Lizenz ihres Quell-Repos.
