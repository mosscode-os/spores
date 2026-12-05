# STATUS – Spores (Store-Katalog)

## Aktueller Stand
- Katalog mit drei Apps aus ihren eigenen Repos (`counter`, `radiolog`, `40c3-namebadge`, Commit des Versions-Tags), alle auf Deutsch und Englisch und mit Gate-ABI 0.14 (Sprachpakete 1.10.0 mit Gate-ABI 0.22, SDK v0.17.0): `org.mosscode.counter` (Zähler 1.1.0), `org.mosscode.radiolog` (Funkbuch 1.1.0, Rechte `LORA_RX`/`LORA_TX`) und `org.mosscode.namebadge` („40C3_Namebadge“ 1.2.0, Recht `CANVAS`, bringt Assets mit); gebaut mit SDK v0.15.0 (`--check` grün, `dist/` signiert). Dazu die Sprachpakete `org.mosscode.lang-fr` (Französisch 1.8.0, mit den Texten von Mosscode 0.36.0) und `org.mosscode.lang-pl` (Polnisch 1.8.0) und die Tastaturpakete `org.mosscode.kbd-fr` (AZERTY 1.0.0) und `org.mosscode.kbd-pl` (Polnisch 1.0.0) aus ihren Repos; gebaut wie Apps über `pack-app.sh`.
- `tools/build.sh` baut jede App aus ihrer Quelle mit der SDK-Version aus `sdk.txt`, prüft die `id` und schreibt `index.json` + `index.json.sig` mit dem Katalogschlüssel. Lokal getestet; das Gerät (Simulator) installiert daraus.

## Offene Aufgaben
- Signieren im CI nach dem Merge (GitHub), Schlüssel als Secret.
- Veröffentlichen als Release (`releases/latest/download`, so steht es in den URLs des Katalogs).
- Prüfungen für Pull Requests: Größe, Rechte, Simulator-Lauf; Review-Pflicht für `LORA_TX`, `SECRETS`, `BACKGROUND`.
- Mehrere Versionen pro App (der Plan nennt die letzten drei).

## Entscheidungen
- Der Katalog verweist auf Quellcode statt Binärdateien; gebaut wird reproduzierbar (feste Commits, feste SDK-Version).
- Kein eigener Versionsstand für das Repo: Der Zeitstempel im Katalog zählt.
- Geheimer Katalogschlüssel nur außerhalb des Repos (`~/.config/mosscode/keys/`), später als CI-Secret.

## Bekannte Probleme
- Das Paket-Werkzeug `spore` kommt aus dem OS-Repo; ein Build braucht beide Repos nebeneinander.
