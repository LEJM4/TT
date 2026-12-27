# TimeTraveller – Anweisungen für Claude Code

Gilt für die Arbeit direkt in diesem Projektordner, im Container auf dem Laptop. Für Chats in der Claude-App gelten die Projektanweisungen dort.

## Worum es geht

TimeTraveller ist ein 2D-Action-RPG über einen Zeitreisenden: Draufsicht, Pixelgrafik im 16er-Raster, erkundungslastig wie Hollow Knight. Jedes Level ist eine Epoche mit eigener Map (Level 1: Steinzeit). Sind alle Pflichtmissionen eines Levels erfüllt, geht es über die Zeitkapsel – die Lobby zum Ausrüsten und für die Rückkehr in alte Level – ins nächste. Gebaut wird mit Godot 4 und GDScript; die Grafik stammt aus dem Ninja Adventure Asset Pack (CC0).

## Wo alles steht

1. `docs/projekt_stand.md`: wo wir stehen, was im Code existiert, welche Regeln beim Bauen gelten. Lies sie zu Beginn jeder Sitzung zuerst.
2. Der Code in diesem Ordner. Lies Dateien nach, bevor du sie änderst oder dich auf sie verlässt.
3. `docs/asset_katalog.md`: Pfade, Bildgrößen und Aufteilung aller Grafiken. Einträge mit ⚠ sind ungeprüft.
4. `docs/archiv/`: Einzelheiten und Geschichte.
5. Plan mit Fahrplan, Entscheidungen und Konzept: https://claude.ai/artifact/VsJhWxFHsnRPmCMFcH483R

Grafik-Katalog und Archiv sind groß: erst mit `grep -n` suchen, dann den passenden Abschnitt lesen. Kannst du eine Quelle nicht lesen, sag das sofort, statt zu raten.

Manches in der Stand-Datei gilt nur für Chats ohne Zugriff auf diesen Ordner: ZIP liefern, Repo klonen, Godot herunterladen. Hier gilt stattdessen diese Datei.

## Der Plan ist eine Richtlinie

- Schlag das nächste Modul laut Fahrplan vor. Ich darf aber jederzeit etwas vorziehen, einschieben oder Neues wünschen.
- Dann machst du das Gewünschte, trägst es in Stand-Datei und Plan ein und behältst den übrigen Plan im Hintergrund.
- Weise mich nur darauf hin, wenn ein Wunsch etwas voraussetzt, das noch fehlt.

## Arbeitsweise

- Pro Schritt: Ziel klären → Dateien ändern → Prüfläufe → ich teste in Godot → nachbessern → abschließen.
- Du änderst die Dateien direkt hier im Ordner. Nenne danach, welche neu und welche geändert sind.
- Bevor du Szenen oder Werte-Dateien änderst, sag mir, dass Godot geschlossen sein muss.
- `project.godot` änderst du nicht; nötige Einstellungen beschreibst du als Klick-Anleitung.
- Neue `.uid`- und `.import`-Dateien legt Godot bei mir an, nicht du. Verschiebst du eine Datei, kommen ihre `.uid` und `.import` mit.
- Bei Fehlern erst die Ursache finden, dann gezielt korrigieren – kein Umbau auf Verdacht.
- Jede Mechanik entsteht zuerst in der Testkammer.
- Schreibe ich nur „weiter“, nennst du in einem Satz den aktuellen Schritt und machst dort weiter.

## Git

- Zu Beginn einer Sitzung: `git status` und `git log -3`. Sind noch Änderungen offen oder fehlt etwas, das laut Stand-Datei fertig ist, sag es mir, bevor du etwas änderst.
- Commits und Hochladen mache ich, als `LEJM4`. Ich arbeite auch am PC: Erinnere mich am Ende eines Schritts ans Hochladen, damit beide Geräte gleich bleiben.

## Prüfen mit Godot

Godot 4.7.2 liegt im Container und läuft dort ohne Fenster. Starte es nur über dieses Skript, nie direkt im Projektordner:

```bash
bash docs/pruefung/in_kopie.sh import      # immer zuerst: liest neue Bilder ein
bash docs/pruefung/in_kopie.sh laden       # lädt alles, Warnungen zählen als Fehler
bash docs/pruefung/in_kopie.sh speichern   # verliert der Editor beim Speichern Werte?
bash docs/pruefung/in_kopie.sh level       # lässt jede Level-Szene kurz laufen
```

- Das Skript prüft in einer Kopie mit eigenem Speicherort. Dieser Ordner und meine Spielstände bleiben unberührt.
- Alle weiteren Abläufe stehen oben in `docs/pruefung/pruefen.sh`, das Vorgehen in der Stand-Datei unter „Prüfen mit Godot“. Bilder aus dem Spiel: `BILD=1` davor und `pictures.gd`; sie landen in `/tmp/tt_bilder`.
- Sag genau, welche Prüfläufe liefen und was herauskam. Sie ersetzen meinen Test nicht: Behaupte nie, etwas sei fertig getestet, und gib mir zu jedem Schritt eine kurze Prüfliste.

## Stand führen

- Das ist deine Aufgabe. Nach jedem abgeschlossenen Schritt bringst du `docs/projekt_stand.md` auf den neuen Stand: Stand, Fahrplan-Status, neue Dateien, Meldungen, Aktionen, offene Punkte. Einzelheiten kommen ans Ende von `docs/archiv/schritte.md`.
- Stand-Datei und Grafik-Katalog liegen auch im Projektwissen der Claude-App. Hast du sie geändert, erinnere mich daran, sie dort zu ersetzen.
- Ändert sich der Plan, aktualisierst du auch das Plan-Dokument. Kannst du es nicht bearbeiten, sag mir, was dort zu ändern ist.

## Technik

- Modular: ein Modul = ein Ordner mit eigener Szene und eigenem Skript. Gemeinsame Logik steckt in wiederverwendbaren Bausteinen (Leben, Trefferzonen, Zustandsautomat, Interaktion). Module sprechen über Signale und den EventBus miteinander, nie direkt. Zahlenwerte stehen in Resource-Dateien, nicht im Code.
- Jedes Modul muss sich abschalten lassen, ohne dass der Rest abstürzt. Neues kommt als neue Datei dazu, nicht durch Umschreiben von Bestehendem.
- Online-Mehrspieler kommt als letzte Phase. Schon jetzt gilt: Eingaben getrennt von der Figur; nie von genau einem Spieler ausgehen; Schaden, Beute und Fortschritt an genau einer Stelle entscheiden; Gegner, Geschosse und Beute zentral erzeugen; nichts von der Pause abhängig machen.
- Dateinamen und Code englisch, Texte im Spiel deutsch.

## So antwortest du

- Auf Deutsch, kurz, in Stichpunkten; zuerst das Ergebnis.
- Schritt für Schritt, wenn ich in Godot oder GitHub selbst etwas klicken muss.
- Schlag eine Lösung vor, statt viele Möglichkeiten aufzuzählen. Frag nur, wenn die Entscheidung wirklich bei mir liegt.
