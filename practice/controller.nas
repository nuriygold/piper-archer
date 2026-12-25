# Consume semantic macOS gamepad input from the loopback-only local bridge.
var was_active = 0;
var last = {};
var previous_time = systime();
var raw = func(name) {
    var value = getprop('/sim/kfty-controller/' ~ name);
    return value == nil ? 0 : value;
};
var axis = func(name) {
    var value = raw(name);
    var deadzone = getprop('/sim/kfty-controller/deadzone');
    if (deadzone == nil) deadzone = 0.12;
    if (abs(value) <= deadzone) return 0;
    return value > 0 ? (value-deadzone)/(1-deadzone) : (value+deadzone)/(1-deadzone);
};
var edge = func(name) {
    var pressed = raw(name) > 0.5;
    var rising = pressed and (!contains(last, name) or !last[name]);
    last[name] = pressed;
    return rising;
};
var mapped_button = func(role) {
    var name = getprop('/sim/kfty-controller/map/' ~ role);
    return name == nil or name == '' ? 0 : raw(name);
};
var update = func {
    var now = systime();
    var dt = now - previous_time;
    previous_time = now;
    if (dt < 0) dt = 0;
    if (dt > 0.1) dt = 0.1;
    var active = getprop('/sim/kfty-controller/enabled') and raw('connected')
                 and now - raw('heartbeat') < 0.5
                 and getprop('/sim/kfty-practice/engine-index') != nil;
    if (active) {
        if (!was_active) {
            foreach (var name; ['menu', 'dpad-up', 'dpad-down'])
                last[name] = raw(name) > 0.5;
        }
        setprop('/controls/flight/aileron', axis('left-x'));
        setprop('/controls/flight/elevator', axis('left-y'));
        setprop('/controls/flight/rudder', axis('right-x'));
        setprop('/controls/gear/steering', axis('right-x'));
        kfty_practice.power((raw('right-bumper')-raw('left-bumper')) * 0.25 * dt);
        if (edge('dpad-up')) controls.flapsDown(-1);
        if (edge('dpad-down')) controls.flapsDown(1);
        var brake = mapped_button('brake') > 0.5;
        setprop('/controls/gear/brake-left', brake);
        setprop('/controls/gear/brake-right', brake);
        kfty_practice.trim((mapped_button('trim-down')-mapped_button('trim-up')) * 0.2 * dt);
        if (edge('menu')) fgcommand('pause');
        setprop('/sim/kfty-controller/status', 'Controller active');
    } else {
        if (was_active) {
            setprop('/controls/flight/aileron', 0);
            setprop('/controls/flight/elevator', 0);
            setprop('/controls/flight/rudder', 0);
            setprop('/controls/gear/steering', 0);
            setprop('/controls/gear/brake-left', 0);
            setprop('/controls/gear/brake-right', 0);
            setprop('/sim/freeze/clock', 1);
        }
        last = {};
        setprop('/sim/kfty-controller/status', raw('connected')
                ? 'Controller connected - bindings pending verification'
                : 'Controller not connected');
    }
    was_active = active;
    settimer(update, 0.04, 1);
};
settimer(update, 1, 1);
