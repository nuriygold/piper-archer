# Opt-in practice initialization. Only loaded by practice/launch.sh.
# Reapply aircraft configuration after a simulator reset as well as first load.
var panel = nil;
var adjust = func(path, delta, lower, upper) {
    var value = getprop(path) + delta;
    if (value < lower) value = lower;
    if (value > upper) value = upper;
    setprop(path, value);
};
var power = func(delta) {
    var engine = getprop('/sim/kfty-practice/engine-index');
    adjust('/controls/engines/engine[' ~ engine ~ ']/throttle', delta, 0, 1);
};
var trim = func(delta) { adjust('/controls/flight/elevator-trim', delta, -1, 1); };
var elevator = func(delta) { adjust('/controls/flight/elevator', delta, -1, 1); };
var update_readouts = func {
    var engine = getprop('/sim/kfty-practice/engine-index');
    if (engine == nil) engine = 0;
    var throttle = getprop('/controls/engines/engine[' ~ engine ~ ']/throttle');
    var rpm = getprop('/engines/engine[' ~ engine ~ ']/rpm');
    if (throttle != nil and rpm != nil)
        setprop('/sim/kfty-practice/power-label',
                sprintf('Throttle %.0f%%  |  %.0f RPM', throttle * 100, rpm));
    settimer(update_readouts, 0.2, 1);
};

var configure = func {
    # Reset rebuilds the environment; reapply the fixed local practice weather.
    setprop('/environment/params/metar-updates-environment', 0);
    setprop('/environment/realwx/enabled', 0);
    setprop('/environment/config/enabled', 0);
    setprop('/environment/wind-from-heading-deg', 0);
    setprop('/environment/wind-speed-kt', 0);
    setprop('/environment/turbulence/magnitude-norm', 0);
    var mode = getprop('/sim/kfty-practice/start');
    var final = mode == 'final-26' or mode == 'final-08';
    var archer = getprop('/sim/aircraft') == 'piper-archer-cx';
    var engine = archer ? 0 : getprop('/controls/engines/active-engine');
    if (engine == nil) engine = 0;
    setprop('/sim/kfty-practice/engine-index', engine);
    var engine_path = '/controls/engines/engine[' ~ engine ~ ']';
    if (archer) {
        setprop('/controls/fuel-selector', 0);
        setprop('/consumables/fuel/tank[2]/level-gal_us', 0.08);
        setprop('/controls/switches/battery', 1);
        setprop('/controls/switches/alternator', 1);
        setprop('/controls/switches/fuel-pump', 1);
        setprop('/controls/key', 3);
        piper_archer.key(0);
    } else {
        c172p.autostart(0);
        setprop('/controls/fuel/tank-selector', 3);
    }
    setprop('/consumables/fuel/tank[0]/level-gal_us', 18);
    setprop('/consumables/fuel/tank[1]/level-gal_us', 18);
    setprop(engine_path ~ '/mixture', 1);
    setprop(engine_path ~ '/throttle', final ? 0.25 : 0.12);
    if (!archer or !final) setprop('/fdm/jsbsim/propulsion/set-running', engine);
    setprop('/controls/flight/flaps', final ? (archer ? 0.7 : 0.333333) : 0);
    setprop('/controls/flight/elevator-trim', 0);
    setprop('/controls/gear/brake-parking', final ? 0 : 1);
    setprop('/controls/gear/brake-left', 0);
    setprop('/controls/gear/brake-right', 0);
    setprop('/sim/current-view/view-number', 0);
    setprop('/sim/kfty-practice/configured', 1);
    if (panel == nil) {
        panel = gui.Dialog.new('/sim/gui/dialogs/kfty-practice/dialog',
                    getprop('/sim/kfty-practice/resources') ~ '/controls.xml');
    }
    panel.open();
    # Let JSBSim advance briefly so its engine-running flag and idle state
    # settle before handing over the paused practice start.
    if (!archer or !final) {
        setprop('/sim/freeze/clock', 0);
        settimer(func {
            setprop('/sim/freeze/clock', 1);
            setprop('/sim/kfty-practice/engine-ready',
                    getprop('/engines/engine[' ~ engine ~ ']/running'));
        }, archer ? 0.5 : 3.0, 1);
    }
};

var initialize = func { settimer(configure, 0.5, 1); };
setlistener('/sim/signals/fdm-initialized', initialize);
setlistener('/sim/signals/reinit', initialize);
# Local cached scenery can finish FDM initialization before this module loads.
settimer(func {
    if (getprop('/sim/kfty-practice/configured') != 1) initialize();
}, 2, 1);
settimer(update_readouts, 1, 1);
