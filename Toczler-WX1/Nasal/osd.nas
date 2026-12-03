# FPV on-screen display (OSD) for the Toczler WX-1, in the style of an analog FPV camera overlay.
# Shown in the cockpit view (view 0) while /sim/wx1/osd/enabled is true (menu WX-1 -> FPV OSD on/off).
# Left: airspeed tape (km/h), right: altitude tape (m above ground), centre: aircraft symbol and horizon,
# bottom: compass strip, corners: satellites, distance home, course, flight time, GPS, current and mAh.

var FONT = "LiberationFonts/LiberationMono-Bold.ttf";
var PACK_V = 22.2;            # assumed battery voltage (6S) for the current/mAh readout
var PACK_MAH = 16000;         # assumed pack capacity
var KAMERA_NEIGUNG = 12;      # FPV camera tilt down in degrees (view 0 pitch-offset-deg in toczler-wx1-set.xml)

var desk = nil; var g = nil; var el = {};
var heim = nil; var mah = 0; var t0 = nil;

var schrift = func(parent, size, align) {
    var s = parent.createChild("text").setFont(FONT).setFontSize(size, 1.0).setAlignment(align).setColor(0, 0, 0, 0.85);
    var t = parent.createChild("text").setFont(FONT).setFontSize(size, 1.0).setAlignment(align).setColor(1, 1, 1, 1);
    return [s, t];
};
var setze = func(p, text, x, y) {
    # an empty text hides the label (setText("") alone left the old value at 0,0 - it flickered top left)
    var sichtbar = size(text) > 0;
    p[0].setVisible(sichtbar); p[1].setVisible(sichtbar);
    if (!sichtbar) return;
    p[0].setText(text).setTranslation(x + 2, y + 2);
    p[1].setText(text).setTranslation(x, y);
};
var linie = func(parent, breite) {
    return parent.createChild("path").setColor(1, 1, 1, 1).setStrokeLineWidth(breite);
};

var bauen = func {
    desk = canvas.getDesktop();
    g = desk.createChild("group", "wx1-osd");
    foreach (var n; ["sat", "dis", "crs", "alt", "zeit", "lat", "lon", "amp", "mah", "v", "h", "vs"])
        el[n] = schrift(g, 22, "left-center");
    el.crs = schrift(g, 22, "center-center");
    el.alt = schrift(g, 22, "right-center");
    el.lon = schrift(g, 22, "right-center");
    el.mah = schrift(g, 22, "right-center");
    el.h = schrift(g, 22, "right-center");
    el.vs = schrift(g, 20, "right-center");
    el.v_band = []; el.h_band = []; el.k_band = [];
    for (var i = 0; i < 9; i += 1) {
        append(el.v_band, schrift(g, 18, "right-center"));
        append(el.h_band, schrift(g, 18, "left-center"));
    }
    for (var i = 0; i < 9; i += 1) append(el.k_band, schrift(g, 18, "center-center"));
    el.striche = linie(g, 2);
    el.rahmen = linie(g, 2);
    el.symbol = linie(g, 3);
    el.horizont = g.createChild("group");
    el.horizont_linie = linie(el.horizont, 2);
    el.pfeil_g = g.createChild("group");
    el.pfeil = linie(el.pfeil_g, 3);
    el.akku = linie(g, 2);
};

var kompass_text = func(h) {
    var r = math.mod(math.round(h), 360);
    if (r == 0) return "N"; if (r == 90) return "E"; if (r == 180) return "S"; if (r == 270) return "W";
    return sprintf("%d", r);
};

var aktualisieren = func {
    var an = getprop("/sim/wx1/osd/enabled") and getprop("/sim/current-view/view-number") == 0;
    g.setVisible(an);
    if (!an) return;
    var W = getprop("/sim/startup/xsize") or 1280; var H = getprop("/sim/startup/ysize") or 720;
    var cx = W / 2; var cy = H / 2; var rand = 40;

    var v = (getprop("/velocities/airspeed-kt") or 0) * 1.852;
    var hoehe = (getprop("/position/altitude-agl-ft") or 0) * 0.3048;
    var kurs = getprop("/orientation/heading-deg") or 0;
    var nick = getprop("/orientation/pitch-deg") or 0;
    var roll = getprop("/orientation/roll-deg") or 0;
    var vs = (getprop("/velocities/vertical-speed-fps") or 0) * 0.3048;
    var lat = getprop("/position/latitude-deg"); var lon = getprop("/position/longitude-deg");
    var pos = geo.aircraft_position();
    if (heim == nil) heim = geo.Coord.new(pos);
    var dist = heim.distance_to(pos);
    var zu_hause = pos.course_to(heim);
    var dt = getprop("/sim/time/delta-sec") or 0;
    var watt = (getprop("/fdm/jsbsim/propulsion/engine/power-hp") or 0) * 745.7;
    var amp = watt / PACK_V;
    mah += amp * dt / 3.6;
    var t = (getprop("/sim/time/elapsed-sec") or 0) - t0;

    # corner texts
    setze(el.sat, "SAT 14", rand, rand);
    setze(el.dis, sprintf("DIS %d Hm", dist), rand + 140, rand);
    setze(el.crs, sprintf("CRS %03d", math.mod(math.round(kurs), 360)), cx, rand);
    setze(el.alt, sprintf("ALT %d", hoehe), W - rand - 70, rand);
    setze(el.zeit, sprintf("%02d:%02d", int(t / 60), math.mod(int(t), 60)), rand, rand + 70);
    setze(el.lat, sprintf("%.5f", lat), rand, H - rand - 40);
    setze(el.lon, sprintf("%.5f", lon), W - rand, H - rand - 40);
    setze(el.amp, sprintf("Amp %.1f", amp), rand, H - rand);
    setze(el.mah, sprintf("mAh %d", mah), W - rand, H - rand);
    setze(el.vs, sprintf("%+.1f", vs), W - rand, cy + 40);

    # battery bars top right
    var rest = math.max(0, 1 - mah / PACK_MAH);
    var bx = W - rand - 50; var by = rand - 10;
    el.akku.reset();
    for (var i = 0; i < 3; i += 1) {
        var y = by + i * 10;
        el.akku.rect(bx, y, 46, 6);
        if (rest > (2 - i) / 3) el.akku.rect(bx + 3, y + 2, 40, 2);
    }

    # tapes: speed left, altitude right (one label per 10 units, 6 px per unit)
    var px = 6; var lx = rand + 90; var rx = W - rand - 90;
    el.striche.reset();
    var basis_v = math.round(v / 10) * 10;
    var basis_h = math.round(hoehe / 10) * 10;
    for (var i = 0; i < 9; i += 1) {
        var wert_v = basis_v + (i - 4) * 10;
        var y = cy - (wert_v - v) * px;
        if (wert_v >= 0 and y > cy - 160 and y < cy + 160 and abs(y - cy) > 22) setze(el.v_band[i], sprintf("%d", wert_v), lx - 12, y);
        else setze(el.v_band[i], "", 0, 0);
        el.striche.moveTo(lx - 6, y).lineTo(lx, y);
        var wert_h = basis_h + (i - 4) * 10;
        var yh = cy - (wert_h - hoehe) * px;
        if (yh > cy - 160 and yh < cy + 160 and (yh < cy - 22 or yh > cy + 60)) setze(el.h_band[i], sprintf("%d", wert_h), rx + 12, yh);
        else setze(el.h_band[i], "", 0, 0);
        el.striche.moveTo(rx, yh).lineTo(rx + 6, yh);
    }
    # current values in boxes
    setze(el.v, sprintf("%3d", v), lx - 70, cy);
    setze(el.h, sprintf("%d", hoehe), rx + 70, cy);
    el.rahmen.reset();
    el.rahmen.rect(lx - 78, cy - 15, 74, 30).rect(rx + 4, cy - 15, 74, 30);

    # compass strip bottom: one label per 15 deg, 5 px per deg
    var ky = H - rand - 90; var kpx = 5;
    var basis_k = math.round(kurs / 15) * 15;
    for (var i = 0; i < 9; i += 1) {
        var k = basis_k + (i - 4) * 15;
        var x = cx + (k - kurs) * kpx;
        if (abs(x - cx) < 300) setze(el.k_band[i], kompass_text(k), x, ky);
        else setze(el.k_band[i], "", 0, 0);
        el.striche.moveTo(x, ky + 14).lineTo(x, ky + 22);
    }
    el.striche.moveTo(cx, ky - 26).lineTo(cx - 8, ky - 16).moveTo(cx, ky - 26).lineTo(cx + 8, ky - 16);

    # aircraft symbol and horizon line. The camera looks KAMERA_NEIGUNG degrees down, so the aircraft's
    # longitudinal axis (symbol) sits that far above the screen centre; pixels per degree from the field of view.
    var hfov = getprop("/sim/current-view/field-of-view") or 100;
    var vfov = 2 * math.atan2(math.tan(hfov * D2R / 2) * H / W, 1) * R2D;
    var ppg = H / vfov;
    var sy = cy - KAMERA_NEIGUNG * ppg;
    el.symbol.reset();
    el.symbol.moveTo(cx - 40, sy).lineTo(cx - 14, sy).lineTo(cx, sy + 10).lineTo(cx + 14, sy).lineTo(cx + 40, sy);
    el.horizont_linie.reset();
    el.horizont_linie.moveTo(-200, 0).lineTo(-60, 0).moveTo(60, 0).lineTo(200, 0);
    el.horizont.setTranslation(cx, sy + nick * ppg);
    el.horizont.setRotation(-roll * D2R);

    # home arrow next to the distance
    var rel = (zu_hause - kurs) * D2R;
    el.pfeil.reset();
    el.pfeil.moveTo(0, -10).lineTo(6, 8).lineTo(0, 4).lineTo(-6, 8).close();
    el.pfeil_g.setTranslation(rand + 330, rand).setRotation(rel);
};

var timer = maketimer(0.05, aktualisieren);
setlistener("/sim/signals/fdm-initialized", func(n) {
    if (!n.getBoolValue()) return;
    if (g == nil) bauen();
    heim = nil; mah = 0; t0 = getprop("/sim/time/elapsed-sec") or 0;
    timer.start();
}, 1, 0);

var umschalten = func {
    var an = !getprop("/sim/wx1/osd/enabled");
    setprop("/sim/wx1/osd/enabled", an);
    gui.popupTip(an ? "FPV OSD on (cockpit view)" : "FPV OSD off", 3);
};
