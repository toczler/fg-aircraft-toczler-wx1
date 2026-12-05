# Toczler WX-1 – Langstrecken-Wetterdrohne für FlightGear

[English](README.md) · **Deutsch**

Kleine autonome Wetterdrohne für **FlightGear 2024.1**, nach dem Vorbild der **Aerosonde „Laima“**. Die Laima flog 1998 als erstes unbemanntes Flugzeug über den Atlantik: von Neufundland nach Benbecula (Schottland), 3.270 km in 26 h 45 min.

Laima startete vom Dach eines fahrenden Autos. Die WX-1 startet von einem **Roboter-Rover** mit hohem Wiegenmast. Bei 90 km/h klinkt sie aus, danach fliegt sie mit eigenem Autopiloten.

![WX-1 in FlightGear](docs/wx1_flightgear.png)

| | |
|---|---|
| Spannweite | 2,9 m |
| Startmasse | 13,1 kg |
| Antrieb | 750 W, Druckpropeller |
| Reisefahrt | 40 kt (~75 km/h) |
| Flugmodell | JSBSim |
| Status | alpha |

## Installation

1. Rechts oben auf **Code → Download ZIP** klicken (oder ein Release herunterladen) und entpacken.
2. Im FlightGear-Launcher **Add-ons → Aircraft folders → +** wählen und den entpackten Ordner hinzufügen. Gemeint ist der Ordner, in dem `Toczler-WX1` liegt.
3. Im Launcher unter *Aircraft* nach **Toczler WX-1** suchen und auswählen.

Alternativ über die Kommandozeile: `fgfs --fg-aircraft=<Ordner> --aircraft=toczler-wx1`

## Fliegen

**Start vom Rover:** Auf einer Startbahn beginnen, zum Beispiel Erfurt EDDE, Bahn 28. Dann im Menü **WX-1 → Automatic launch (rover)** wählen.
1. Der Rover fährt los.
2. Bei 90 km/h klinkt die WX-1 aus.
3. Der Autopilot steigt mit Vollgas 500 ft.
4. Danach hält er Kurs, Höhe und 40 kt.

**Start in der Luft:** Mit `--in-air --altitude=2500 --vc=40` starten. Der Autopilot schaltet sich nach 3 s selbst ein.

**Falscher Startort?** Wer in der Luft, auf einer Parkposition oder einem Hubschrauberlandeplatz begonnen hat, wählt **WX-1 → Back on the rover (runway)**. Die WX-1 wird dann auf den Rover an die Bahn des nächsten Flughafens gesetzt, die am meisten Gegenwind hat.

**Rover selbst fahren:** **WX-1 → Drive rover by hand on/off**. Knüppel oder Pfeiltasten hoch/runter stellen die Geschwindigkeit ein (vorwärts bis 29 km/h, rückwärts bis 11 km/h), links/rechts lenkt, B bremst bis zum Stillstand (er bleibt stehen, bis man wieder Fahrt gibt). Bei höherer Geschwindigkeit wird die Lenkung begrenzt, damit der Rover nicht umkippt. *Automatic launch* geht auch aus dem Fahrbetrieb: Der Rover hält erst an, dann beginnt der Startlauf.

**Schäden:** Der Propeller bricht, wenn die WX-1 mit drehendem Propeller den Boden berührt. Ein Flügel bricht, wenn seine Spitze hart aufschlägt, über 8 g oder über 45 m/s. Ein harter Aufschlag zerstört die WX-1. Der Rover geht kaputt, wenn er umkippt (25°); dann kann er weder fahren noch starten. **WX-1 → Back on the rover** repariert alles, **WX-1 → Damage on/off** schaltet das Schadensmodell ab.

**Menü WX-1:**
- *Automatic launch (rover)*: automatischer Start vom Rover
- *Drive rover by hand on/off*: Rover selbst fahren an/aus
- *Back on the rover (runway)*: zurück auf den Rover an die Startbahn, repariert alles
- *Damage on/off*: Schadensmodell an/aus
- *Select livery*: Lackierung wählen
- *FPV OSD on/off*: FPV-Anzeige an/aus
- *Autopilot on/off*: Autopilot an/aus

**FPV-Kamera:** Die Cockpit-Ansicht ist eine Weitwinkelkamera auf der Nase mit einer FPV-Anzeige wie bei analogen Videobrillen: Fahrt- und Höhenband, Horizontlinie, Kompass, Entfernung und Pfeil nach Hause, Flugzeit, GPS-Position, Strom und verbrauchte mAh (angenommener 6S-Akku).

![FPV-Anzeige](docs/fpv_osd.png)

**Lackierungen:**
- **TOCZLER WX-1** (Standard)
- **Kurs auf Abenteuer (ToczlerYT)**: die Lackierung aus unseren YouTube-Videos

**Autopilot-Sollwerte** (Property-Browser oder Telnet):
- `/fdm/jsbsim/ap/heading-setpoint-deg`
- `/fdm/jsbsim/ap/altitude-setpoint-ft`
- `/fdm/jsbsim/ap/speed-setpoint-kt`

**Für Videos:** Mit `--prop:/sim/wx1/abfahrt-s=20` fährt der Rover 20 s nach dem Laden von selbst los.

![Start-Rover](docs/launch_rover.png)

## Flugleistungen (JSBSim-Test, windstill)

![Leistung über Fahrt](docs/leistung.de.png)

- Sparsamste Fahrt: 35–40 kt
- Mindestfahrt: 34 kt
- Reichweite ohne Wind (Testflug, 263 W im Reiseflug): etwa 1.700 km mit 4 kg Kraftstoff, etwa 2.150 km mit 5 kg. Laima schaffte 3.270 km, aber mit Rückenwind.

![Atlantikflug](docs/atlantik.de.gif)

## Annahmen

Viele Werte der echten Laima sind nicht veröffentlicht. Belegt sind:
- Spannweite
- Massen
- Motorleistung
- Flugstrecke und Flugzeit

Angenommen sind unter anderem:
- Flügeltiefe und Fläche (0,58 m², Streckung 14,5)
- Widerstand (CD0 0,035)
- Propeller
- spezifischer Verbrauch (0,70 kg/kWh, aus der Flugdauer zurückgerechnet)

Der Antrieb ist ein Elektromotor mit gleicher Leistung wie der Verbrenner. Der Kraftstoff ist als Masse eingerechnet.

## Quellen

- [Wikipedia: AAI Aerosonde](https://en.wikipedia.org/wiki/AAI_Aerosonde)
- [Monash University: Aerosonde Atlantic crossing](https://ctie.monash.edu/hargrave/aerosonde_atlantic.html)
- T. McGeer: *Laima: The First Atlantic Crossing by Unmanned Aircraft* (1999)

„Aerosonde“ ist ein Produktname der Firma AAI/Textron. Dieses Projekt steht in keiner Verbindung zu ihr. Es ist ein freier Nachbau zu Lernzwecken.

## Lizenz

[GPL-2.0-or-later](LICENSE), wie FlightGear. Das Propeller-Kennfeld basiert auf dem Zweiblatt-Festpropeller aus [JSBSim](https://github.com/JSBSim-Team/jsbsim) (LGPL). Der Motorklang verwendet `engine-prop.wav` aus FGData (GPL).

Autoren: Toczler, Claude.
