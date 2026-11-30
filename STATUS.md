# STATUS – Spores (Store-Katalog)

## Aktueller Stand
- Katalog mit vier Apps aus ihren eigenen Repos (`counter`, `reader`, `radiolog`, `40c3-namebadge`, Commit des Versions-Tags): `org.mosscode.counter` (Zähler), `org.mosscode.reader` (Leser 1.1.0), `org.mosscode.radiolog` (Funkbuch 1.0.0, braucht Gate-ABI 0.8, Rechte `LORA_RX`/`LORA_TX`) und `org.mosscode.namebadge` („40C3_Namebadge“ 1.1.0, braucht Gate-ABI 0.12, Recht `CANVAS`, bringt Assets mit); gebaut mit SDK v0.9.0 (`--check` grün, `dist/` signiert).
- `tools/build.sh` baut jede App aus ihrer Quelle mit der SDK-Version aus `sdk.txt`, prüft die `id` und schreibt `index.json` + `index.json.sig` mit dem Katalogschlüssel. Lokal getestet; das Gerät (Simulator) installiert daraus.

## Offene Aufgaben
- Signieren im CI nach dem Merge (Gitea-Actions auf git.krabe.lol oder GitHub), Schlüssel als Secret.
- Veröffentlichen als Release (`releases/latest/download`, so steht es in den URLs des Katalogs).
- Prüfungen für Pull Requests: Größe, Rechte, Simulator-Lauf; Review-Pflicht für `LORA_TX`, `SECRETS`, `BACKGROUND`.
- Mehrere Versionen pro App (der Plan nennt die letzten drei).

## Entscheidungen
- Der Katalog verweist auf Quellcode statt Binärdateien; gebaut wird reproduzierbar (feste Commits, feste SDK-Version).
- Kein eigener Versionsstand für das Repo: Der Zeitstempel im Katalog zählt.
- Geheimer Katalogschlüssel nur außerhalb des Repos (`~/.config/mosscode/keys/`), später als CI-Secret.

## Bekannte Probleme
- Das Paket-Werkzeug `spore` kommt aus dem OS-Repo; ein Build braucht beide Repos nebeneinander.
