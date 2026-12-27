# Gretchens Salon

Ein Spiel für ein Kind ab etwa 7 Jahren: Rauhaardackel-Dame Gretchen war im Gatsch und wird gebürstet, gebadet, geföhnt,
gekämmt und dann angezogen. Die kleine Schwester von [Meine kleine Küche](https://github.com/kuenstl/cooking-app).
Privat, ohne Internet, ohne Werbung, ohne Zeitdruck und ohne Verlieren.

- **Baden:** Bürste, Brause, Shampoo, Handtuch, Föhn, Kamm, Schere und Leckerli. Jedes Werkzeug geht jederzeit. Das gelbe hilft
  als Nächstes, und eine Hand zeigt, wie es geht.
- **Packerl:** Nach jedem Bad gibt es etwas Neues für den Kasten.
- **Anziehen:** Hauben, Brillen, Halstücher, Gewand, Schuhe und sechs Orte. Antippen oder auf Gretchen ziehen.
- **Album:** Mit dem Fotoapparat Bilder machen. Ein Tipp auf ein Foto zieht Gretchen wieder so an.
  Mit dem Mistkübel kommt ein Foto wieder weg. Das Spiel fragt vorher nach.
- **Streicheln:** Geht überall.

Gebaut mit Godot 4.8 und GDScript für das Samsung Galaxy Tab A11+ (11 Zoll, 1920x1200, Querformat).
Die Regeln für die Weiterentwicklung stehen in [CLAUDE.md](CLAUDE.md).

## 1. Öffnen und testen

Mit **Godot 4.8 stable** (Standard, nicht .NET) die Datei `project.godot` importieren. **F5** startet das Spiel, die Maus ist der
Finger, **Esc** ist die Zurück-Taste. Fehlermeldungen zur Schrift beim allerersten Öffnen sind normal.

```bash
tests/run_all.sh /pfad/zu/godot      # prüft alles und spielt das Spiel durch
```

**Spielstand löschen:** In Godot **Project > Open User Data Folder** und dort `gretchen.json` löschen.

## 2. Auf das Tablet

Computer und Tablet einrichten wie in der Anleitung von „Meine kleine Küche“ (Punkt 3). Dann:

1. **Project > Export... > Android > Export Project...** als `build/gretchen.apk` speichern.
2. `adb install -r build/gretchen.apk` (`-r` behält Gewand und Fotos).

**Nicht den Android-Knopf rechts oben in Godot verwenden**, er fügt die Berechtigung INTERNET hinzu.

**APK von GitHub:** Unter **Settings > Secrets and variables > Actions** das Secret `ANDROID_DEBUG_KEYSTORE` mit demselben Schlüssel wie
beim Kochspiel anlegen. Ohne den Schlüssel wird die App nur gebaut und geprüft. Optional: `PRIVATE_WORDS`, ein Wort pro Zeile.

**Website:** **Settings > Pages > Source: GitHub Actions** einschalten. Ab dann wird jede Änderung auf `main` veröffentlicht.

## 3. Bilder durch Zeichnungen ersetzen

Alle Bilder liegen in `art/`. **Gleicher Dateiname, gleiche Bildgröße, fertig.** Der Hintergrund muss durchsichtig sein.

| Datei | Was es ist | Gut zu wissen |
|---|---|---|
| `koerper`, `schwanz` | Gretchen ohne Kopf, ihr Schwanz | 1440x1100, liegen genau übereinander |
| `kopf`, `ohr_links`, `ohr_rechts`, `brauen`, `augen_offen`, `augen_zu`, `mund_zu`, `mund_offen` | ihr Kopf | 720x760, liegen genau übereinander |
| `franse_links`, `franse_rechts`, `franse_bart` | zu lange Haare für die Schere | Gleiche Bildgröße wie `kopf` |
| `halsband`, `halstuch`, `schal`, `mascherl`, `perlenkette`, `kuhglocke`, `leiberl`, `pullover`, `regenmantel`, `dirndl`, `janker`, `bienenkostuem`, `lederhose`, `umhang`, `prinzessinnenkleid`, `socken`, `gummistiefel`, `turnschuhe`, `patschen`, `haferlschuhe` | Hals, Gewand und Schuhe | Gleiche Bildgröße wie `koerper`, an der richtigen Stelle |
| `haube`, `strohhut`, `mascherl_kopf`, `steirerhut`, `blumenkranz`, `krone`, `kochhaube`, `zipfelhaube`, `sonnenbrille`, `brille`, `herzbrille`, `sternbrille`, `schibrille`, `taucherbrille` | Hüte und Brillen | Gleiche Bildgröße wie `kopf`, an der richtigen Stelle |
| `ort_...` | Orte. `ort_bad` ist das Badezimmer | 1920x1200, ohne Durchsichtigkeit |
| `buerste`, `brause`, `shampoo`, `handtuch`, `foehn`, `kamm`, `schere`, `leckerli` | Werkzeuge | 320x400, Griff unten |
| `gatsch_...`, `schaum_...`, `zottel_...`, `blatt_...`, `klette`, `zweigerl` | was im Fell hängt | Quadratisch. Das Spiel verteilt es selbst |
| `tropfen`, `seifenblase`, `luft`, `haarschnipsel`, `herz`, `funkeln`, `schein` | was herumfliegt | |
| `wanne`, `packerl`, `packerl_deckel` | Badewanne, Packerl und Deckel | `packerl` und `packerl_deckel` in gleicher Bildgröße |
| `symbol_...`, `app_symbol...` | Knöpfe, App-Symbol | |

Die Originale der Platzhalter liegen als SVG in `art_source/` und werden von `tools/draw_art.py` gezeichnet.
Die sieben Orte (`ort_...`) sind gemalt: mit Gemini nach diesen Zeichnungen gemacht und auf 1920x1200 zugeschnitten. Deshalb
`node tools/render_art.mjs ort_...` nicht aufrufen, es würde sie überschreiben.

Auch Gretchen ist mit Gemini gemalt, in genau demselben Umriss wie die Zeichnungen, damit das Gewand passt: `koerper`, `schwanz`, `kopf`,
`ohr_links`, `ohr_rechts`, `brauen`, `franse_...` und `zottel_...`. Ebenso alles, was sie anzieht (Hals, Gewand, Schuhe, Hüte, Brillen),
die Werkzeuge, `wanne`, `packerl`, `packerl_deckel`, `gatsch_...`, `blatt_...`, `klette`, `zweigerl`, `app_symbol` und `app_symbol_vordergrund`.
Auch `augen_offen`, `mund_...`, `schaum_...`, `seifenblase`, `tropfen`, `herz`, `haarschnipsel`, `symbol_wanne`, `symbol_kasten`, `symbol_album` und `symbol_kuebel`
sind gemalt. Diese Namen ebenfalls nicht mit `tools/render_art.mjs` aufrufen. Die übrigen Knöpfe und kleinen Effekte sind noch die Zeichnungen.

Beim Anziehen stehen Gretchens Pfoten 915 Pixel unter dem oberen Bildrand. Der Boden eines Ortes muss darüber beginnen, sonst schwebt sie.

## 4. Stimme

Fehlt eine Datei in `audio/voice/`, liest die deutsche Stimme des Geräts vor. Gibt es auch die nicht, bleibt es still.
Die Sätze dieser Tabelle hat Ingrid (Azure, österreichisch) gesprochen. Noch ohne Datei: `album_kuebel`, `album_frage`,
`schild_behalten`, `schild_wegwerfen` und `foto_weg`. Nach einer Textänderung die alte Datei löschen, dann wird nur das Fehlende neu gemacht:

```bash
az login
AZURE_SPEECH_ID=<Ressourcen-ID> AZURE_SPEECH_REGION=swedencentral python3 tools/make_voices.py
```

Eigene Aufnahmen gehen genauso (`.ogg`, `.mp3` oder `.wav`). Sie werden nie veröffentlicht: `tests/check_private.sh` hält sie auf.

| Dateiname | Text |
|---|---|
| `zimmer_begruessung` | Servus! Was machen wir mit Gretchen? |
| `schild_baden` | Baden |
| `schild_anziehen` | Anziehen |
| `schild_album` | Album |
| `bad_blaetter` | Gretchen war im Gatsch! Bürste die Blätter weg! |
| `bad_nass` | Mach Gretchen mit der Brause nass! |
| `bad_shampoo` | Schäum sie mit dem Shampoo ein! |
| `bad_abbrausen` | Brause den Schaum wieder weg! |
| `bad_beuteln` | Achtung, Gretchen beutelt sich! |
| `bad_handtuch` | Rubbel sie mit dem Handtuch ab! |
| `bad_foehn` | Föhn das Fell trocken! |
| `bad_kamm` | So flauschig! Kämm das Fell schön glatt! |
| `bad_schere` | Sie sieht ja nichts! Schneid die langen Haare ab! |
| `bad_leckerli` | Brav, Gretchen! Gib ihr ein Leckerli! |
| `bad_fertig` | Sauber und flauschig! Gretchen ist fertig. |
| `packerl_zu` | Ein Packerl für Gretchen! Mach es auf! |
| `packerl_offen` | Das hängt jetzt in deinem Kasten! |
| `noch_eingepackt` | Noch eingepackt! Bade Gretchen, dann bekommst du ein Packerl. |
| `kasten_begruessung` | Was soll Gretchen anziehen? |
| `kasten_ort` | Wohin geht Gretchen? |
| `foto_gemacht` | Klick! Das Foto ist im Album. |
| `album_offen` | Das sind deine Fotos von Gretchen! |
| `album_leer` | Noch kein Foto da. Zieh Gretchen an und mach eines! |
| `album_kuebel` | Welches Foto soll in den Mistkübel? |
| `album_frage` | Soll dieses Foto wirklich weg? |
| `schild_behalten` | Behalten |
| `schild_wegwerfen` | Wegwerfen |
| `foto_weg` | Schwupp, das Foto ist weg! |
| `haube` | Die Haube |
| `strohhut` | Der Strohhut |
| `mascherl_kopf` | Das Haarmascherl |
| `steirerhut` | Der Steirerhut |
| `blumenkranz` | Der Blumenkranz |
| `krone` | Die Krone |
| `kochhaube` | Die Kochhaube |
| `zipfelhaube` | Die Zipfelhaube |
| `sonnenbrille` | Die Sonnenbrille |
| `brille` | Die Brille |
| `herzbrille` | Die Herzerlbrille |
| `sternbrille` | Die Sternderlbrille |
| `schibrille` | Die Schibrille |
| `taucherbrille` | Die Taucherbrille |
| `halsband` | Das Halsband |
| `halstuch` | Das Halstuch |
| `schal` | Der Schal |
| `mascherl` | Das Mascherl |
| `perlenkette` | Die Perlenkette |
| `kuhglocke` | Die Kuhglocke |
| `leiberl` | Das Leiberl |
| `pullover` | Der Pullover |
| `regenmantel` | Der Regenmantel |
| `dirndl` | Das Dirndl |
| `janker` | Der Janker |
| `bienenkostuem` | Das Bienenkostüm |
| `lederhose` | Die Lederhose |
| `umhang` | Der Umhang |
| `prinzessinnenkleid` | Das Prinzessinnenkleid |
| `socken` | Die Socken |
| `gummistiefel` | Die Gummistiefel |
| `turnschuhe` | Die Turnschuhe |
| `patschen` | Die Patschen |
| `haferlschuhe` | Die Haferlschuhe |
| `ort_zimmer` | Gretchens Zimmer |
| `ort_wiese` | Die Almwiese |
| `ort_see` | Der See |
| `ort_schnee` | Der Schnee |
| `ort_prater` | Der Prater |
| `ort_markt` | Der Christkindlmarkt |

## 5. Lizenz

Die Schrift Andika von SIL International steht unter der Open Font License (`fonts/OFL.txt`). Alle Bilder und Geräusche wurden eigens
für dieses Spiel und „Meine kleine Küche“ gemacht, die meisten Bilder mit Hilfe von Gemini (Google). Ausnahme ist das Schmatzen (`mampfen`): Es ist aus der gemeinfreien Aufnahme
[Lip smack](https://commons.wikimedia.org/wiki/File:Lip_smack.ogg) von mastermesh (PDSounds) geschnitten.
