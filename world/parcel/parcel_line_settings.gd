class_name ParcelLineSettings
extends Resource
## ParcelLineSettings - Werte einer Paketlinie (L4b): wie viele Pakete unterwegs sind.
##
## Dateien: data/world/parcel_line.tres für Band 1, parcel_ring.tres für den Kreis der Bänder,
## coal_line.tres für die Kohle.

## So viele Sekunden liegen zwischen zwei Paketen.
@export_range(0.2, 60.0, 0.1) var interval := 3.2
## Höchstens so viele sind zugleich unterwegs.
@export_range(1, 40) var limit := 5
## So viele Sekunden ist die Linie beim Start schon gelaufen: Dann liegen gleich Pakete auf dem Band.
@export_range(0.0, 60.0, 0.5) var head_start := 0.0
## So weit streut die Lage quer zum Band, in Pixeln.
@export_range(0.0, 16.0, 0.5) var spread := 5.0
## So viele Bilder gibt es zur Auswahl.
@export_range(1, 16) var kinds := 4
## So lange braucht ein Paket zum Erscheinen und Verschwinden, in Sekunden.
@export_range(0.0, 3.0, 0.05) var fade_time := 0.25
