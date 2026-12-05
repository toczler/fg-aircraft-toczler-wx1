# Toczler WX-1 – long-range weather drone for FlightGear

**English** · [Deutsch](README.de.md)

A small autonomous weather drone for **FlightGear 2024.1**, modelled on the **Aerosonde "Laima"**. In 1998 Laima became the first unmanned aircraft to cross the Atlantic. It flew from Newfoundland to Benbecula (Scotland), 3,270 km in 26 h 45 min.

Laima was launched from the roof of a moving car. The WX-1 uses a **robotic launch rover** with a tall cradle mast. It releases at 90 km/h and then flies on its own autopilot.

![WX-1 in FlightGear](docs/wx1_flightgear.png)

| | |
|---|---|
| Wingspan | 2.9 m |
| Take-off mass | 13.1 kg |
| Propulsion | 750 W, pusher propeller |
| Cruise speed | 40 kt (~75 km/h) |
| Flight model | JSBSim |
| Status | alpha |

## Installation

1. Click **Code → Download ZIP** at the top right, or download a release, and unzip it.
2. In the FlightGear launcher choose **Add-ons → Aircraft folders → +**. Add the unzipped folder, which is the folder that contains `Toczler-WX1`.
3. In the launcher, search for **Toczler WX-1** under *Aircraft* and select it.

Command line alternative: `fgfs --fg-aircraft=<folder> --aircraft=toczler-wx1`

## Flying

**Launch from the rover:** Start on a runway, for example Erfurt EDDE, runway 28. Then choose **WX-1 → Automatic launch (rover)** in the menu bar.
1. The rover accelerates.
2. The WX-1 releases at 90 km/h.
3. The autopilot climbs 500 ft at full throttle.
4. After that it holds heading, altitude and 40 kt.

**Air start:** Start with `--in-air --altitude=2500 --vc=40`. The autopilot switches itself on after 3 s.

**Wrong start position?** If you started in the air, at a parking spot or on a helipad, choose **WX-1 → Back on the rover (runway)**. The WX-1 is put on the launch rover at the runway of the nearest airport that has the most headwind.

**Drive the rover yourself:** **WX-1 → Drive rover by hand on/off**. Stick or arrow keys up/down set the speed (forward up to 29 km/h, backward up to 11 km/h), left/right steers, B brakes to a stop (it stays stopped until you give speed again). Steering is limited at higher speed so the rover does not tip over. *Automatic launch* also works from here: the rover stops first, then the launch run begins.

**Damage:** The propeller breaks when the WX-1 touches the ground while it turns. A wing breaks when its tip hits the ground hard, above 8 g or above 45 m/s. A hard impact destroys the WX-1. The rover breaks when it tips over (25°); then it can neither drive nor launch. **WX-1 → Back on the rover** repairs everything, **WX-1 → Damage on/off** switches the damage model off.

**WX-1 menu:**
- *Automatic launch (rover)*
- *Drive rover by hand on/off*
- *Back on the rover (runway)*
- *Damage on/off*
- *Select livery*
- *FPV OSD on/off*
- *Autopilot on/off*

**FPV camera:** The cockpit view is a wide-angle camera on the nose with an analog-style FPV on-screen display: airspeed and altitude tapes, horizon line, compass, distance and arrow home, flight time, GPS position, current and used mAh (assumed 6S pack).

![FPV OSD](docs/fpv_osd.png)

**Liveries:**
- **TOCZLER WX-1** (default)
- **Kurs auf Abenteuer (ToczlerYT)**: the livery from our YouTube videos. The German slogan means *Set course for adventure*.

**Autopilot setpoints** (property browser or telnet):
- `/fdm/jsbsim/ap/heading-setpoint-deg`
- `/fdm/jsbsim/ap/altitude-setpoint-ft`
- `/fdm/jsbsim/ap/speed-setpoint-kt`

**For videos:** With `--prop:/sim/wx1/abfahrt-s=20` the rover drives off by itself 20 s after loading.

![Launch rover](docs/launch_rover.png)

## Performance (standalone JSBSim test, no wind)

![Power vs. speed](docs/power.png)

- Most economical speed: 35–40 kt
- Minimum speed: 34 kt
- Range without wind (test flight, 263 W in cruise): about 1,700 km with 4 kg of fuel, about 2,150 km with 5 kg. Laima flew 3,270 km, but with a tailwind.

![Atlantic crossing](docs/atlantic.gif)

![Range vs. tailwind](docs/tailwind.png)

## Assumptions

Many values of the real Laima were never published. Known values:
- wingspan
- masses
- engine power
- distance and flight time

Estimated, among others:
- chord and wing area (0.58 m², aspect ratio 14.5)
- drag (CD0 0.035)
- propeller
- specific fuel consumption (0.70 kg/kWh, derived from the flight duration)

Propulsion is modelled as an electric motor with the same power as the piston engine. The fuel is included as a point mass.

## Sources

- [Wikipedia: AAI Aerosonde](https://en.wikipedia.org/wiki/AAI_Aerosonde)
- [Monash University: Aerosonde Atlantic crossing](https://ctie.monash.edu/hargrave/aerosonde_atlantic.html)
- T. McGeer: *Laima: The First Atlantic Crossing by Unmanned Aircraft* (1999)

"Aerosonde" is a product name of AAI/Textron. This project is not affiliated with them. It is an independent replica made for learning.

## License

[GPL-2.0-or-later](LICENSE), like FlightGear. The propeller tables are based on the two-blade fixed-pitch propeller from [JSBSim](https://github.com/JSBSim-Team/jsbsim) (LGPL). The engine sound uses `engine-prop.wav` from FGData (GPL).

Authors: Toczler, Claude.
