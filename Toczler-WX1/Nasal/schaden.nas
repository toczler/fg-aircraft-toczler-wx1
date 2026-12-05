# Damage model of the WX-1 and its launch rover (namespace "schaden").
#
# Drone (only when flying free, phase 2 – on the rover the rover takes the knocks):
#  - propeller breaks when a skid, the tail or a wing touches the ground while it turns (pusher propeller below the boom line)
#  - a wing breaks when its tip hits the ground hard, above 8 g, or above 45 m/s (flutter)
#  - destroyed when it hits the ground at more than 6 m/s sink or 25 m/s ground speed
# Rover (phases 0, 1, 3 – drone in the cradle):
#  - tips over above 25° bank or pitch, or is damaged by a drop of more than 3 m/s onto its wheels
#  - a damaged rover can neither drive nor launch; the drone on it loses the propeller (if turning) and the low wing
# Effects in the flight model: Systems/schaden.xml (no thrust, less lift, roll moment); 3D model: parts disappear.
# Menu WX-1 → Back on the rover repairs everything. Menu WX-1 → Damage on/off (/sim/wx1/schaden/aktiv).

var S = "/fdm/jsbsim/schaden/";
var W = "/sim/wx1/schaden/";
var P = "/fdm/jsbsim/start/phase";
var G = "/fdm/jsbsim/gear/unit[";

var SINK_ZERSTOERT = 6.0;      # m/s
var FAHRT_ZERSTOERT = 25.0;    # m/s ground speed
var SINK_FLUEGEL = 1.5;        # m/s, wing tip touches the ground
var FAHRT_FLUEGEL = 8.0;       # m/s
var G_MAX = 8.0;               # load factor
var V_MAX = 45.0;              # m/s true airspeed
var KIPP_DEG = 25.0;           # rover tips over
var SINK_ROVER = 3.0;          # m/s onto the rover wheels

var ruhe_bis = 0;              # no damage checks until this time (after loading or putting it back on the rover)

var zeit = func getprop("/sim/time/elapsed-sec") or 0;
var aktiv = func getprop(W ~ "aktiv") != 0;
var rover_kaputt = func getprop(W ~ "rover") or 0;

# short crash sound (Sounds/wx1-sound.xml plays crash.wav on the rising edge)
var knall = func {
    setprop(W ~ "knall", 1);
    settimer(func setprop(W ~ "knall", 0), 1.5);
};
var melden = func(text) {
    gui.popupTip(text, 5);
    print("WX-1 damage: " ~ text);
    setprop(W ~ "letzte-meldung", text);
};

var propeller = func {
    if (getprop(S ~ "propeller")) return;
    setprop(S ~ "propeller", 1);
    knall(); melden("Propeller broken – no thrust");
};
var fluegel = func(seite) {                # "l" or "r"
    if (getprop(S ~ "fluegel-" ~ seite)) return;
    setprop(S ~ "fluegel-" ~ seite, 1);
    knall(); melden((seite == "l" ? "Left" : "Right") ~ " wing broken");
};
var zerstoert = func(grund) {
    if (getprop(W ~ "zerstoert")) return;
    setprop(W ~ "zerstoert", 1);
    foreach (var k; ["propeller", "fluegel-l", "fluegel-r"]) setprop(S ~ k, 1);
    setprop("/fdm/jsbsim/ap/enabled", 0);
    setprop("/controls/engines/engine[0]/throttle", 0);
    knall(); melden("WX-1 destroyed (" ~ grund ~ ") – menu WX-1 → Back on the rover");
};
var rover_beschaedigt = func(grund, gekippt = 0) {
    if (rover_kaputt()) return;
    setprop(W ~ "rover", 1);
    wx1.bereit = 0;                          # no launch from a damaged rover
    # hand driving ends, the rover brakes. A launch run (phase 1, up to 25 m/s) is only stopped when the rover has tipped
    # over: braking from launch speed (about 1 g at the drone's CG) would itself flip it over.
    if (getprop(P) == 3 or (getprop(P) == 1 and gekippt)) setprop(P, 0);
    knall(); melden("Launch rover damaged (" ~ grund ~ ") – menu WX-1 → Back on the rover");
};

var reparieren = func {
    foreach (var k; ["propeller", "fluegel-l", "fluegel-r"]) setprop(S ~ k, 0);
    setprop(W ~ "zerstoert", 0);
    setprop(W ~ "rover", 0);
    setprop(W ~ "letzte-meldung", "");
    ruhe_bis = zeit() + 5;
    zuruecksetzen();
};

var umschalten = func {
    var an = !aktiv();
    setprop(W ~ "aktiv", an);
    gui.popupTip(an ? "Damage model on" : "Damage model off (already broken parts stay broken until Back on the rover)", 4);
};

# Evaluation, 20 times per second, of the values held by the flight model (Systems/schaden.xml, 120 Hz)
var L = ["k-skid", "k-fl-l", "k-fl-r", "sink-max", "fahrt-max", "rpm-max", "nz-max", "rover-sink-max"];
var zuruecksetzen = func foreach (var k; L) setprop(S ~ k, 0);
var pruefen = func {
    if (!aktiv() or zeit() < ruhe_bis or getprop("/sim/freeze/master") or getprop("/fdm/jsbsim/forces/hold-down")
        or getprop("/sim/wx1/rover-bereit") == 0) {     # "Back on the rover" under way
        zuruecksetzen(); return;
    }
    var w = {};
    foreach (var k; L) w[k] = getprop(S ~ k) or 0;
    zuruecksetzen();
    var ph = getprop(P);
    if (ph == 2) {
        var beruehrt = w["k-skid"] or w["k-fl-l"] or w["k-fl-r"];
        if (beruehrt) {
            if (w["sink-max"] > SINK_ZERSTOERT or w["fahrt-max"] > FAHRT_ZERSTOERT)
                zerstoert(sprintf("impact %.1f m/s down, %.0f km/h", w["sink-max"], w["fahrt-max"] * 3.6));
            else {
                var hart = w["sink-max"] > SINK_FLUEGEL or w["fahrt-max"] > FAHRT_FLUEGEL;
                if (w["k-fl-l"] and hart) fluegel("l");
                if (w["k-fl-r"] and hart) fluegel("r");
                if (w["rpm-max"] > 300) propeller();     # pusher propeller hits the ground while it turns
            }
        }
        var heil = !getprop(S ~ "fluegel-l") or !getprop(S ~ "fluegel-r");
        var tas = (getprop("/fdm/jsbsim/velocities/vtrue-kts") or 0) * KT2MPS;
        if (heil and w["nz-max"] > G_MAX) { melden(sprintf("Wings broken by overload (%.1f g)", w["nz-max"])); fluegel("l"); fluegel("r"); }
        elsif (heil and tas > V_MAX) { melden(sprintf("Wings broken by flutter at %.0f km/h", tas * 3.6)); fluegel("l"); fluegel("r"); }
    } else {
        # on the rover: tipping over (slow, the attitude is enough) and drops onto the rover wheels
        var roll = getprop("/orientation/roll-deg") or 0;
        var nick = getprop("/orientation/pitch-deg") or 0;
        if (math.abs(roll) > KIPP_DEG or math.abs(nick) > KIPP_DEG) {
            rover_beschaedigt(sprintf("tipped over, %.0f° bank, %.0f° pitch", roll, nick), 1);
            if ((getprop("/fdm/jsbsim/propulsion/engine/propeller-rpm") or 0) > 300) propeller();
            if (roll < -KIPP_DEG) fluegel("l");
            if (roll > KIPP_DEG) fluegel("r");
        }
        if (w["rover-sink-max"] > SINK_ROVER) rover_beschaedigt(sprintf("dropped at %.1f m/s", w["rover-sink-max"]));
    }
};

if (getprop(W ~ "aktiv") == nil) setprop(W ~ "aktiv", 1);
reparieren();
var takt = maketimer(0.05, pruefen);
takt.start();
