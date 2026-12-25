# Use FlightGear's maintained FG1000 instead of the upstream static TX screens.
var system = nil;
var initialize = func {
    if (system != nil) return;
    var archer = getprop('/sim/aircraft') == 'piper-archer-cx';
    var directory = getprop('/sim/fg-root') ~ '/Aircraft/Instruments-3d/FG1000/Nasal/';
    if (archer) io.load_nasal(directory ~ 'FG1000.nas', 'fg1000');
    system = fg1000.FG1000.getOrCreateInstance();
    if (archer) {
        system.addPFD(1);
        system.addMFD(2);
        io.load_nasal(directory ~ 'Interfaces/GenericInterfaceController.nas', 'fg1000');
        fg1000.GenericInterfaceController.getOrCreateInstance().start();
        setprop('/sim/kfty-practice/fg1000-prototype-eis', 1);
    }
    setprop('/sim/kfty-practice/fg1000-ready', 1);
};

var show = func(index) {
    initialize();
    system.displayGUI(index, 0.65);
};

setlistener('/sim/signals/fdm-initialized', func {
    if (getprop('/sim/aircraft') == 'piper-archer-cx')
        settimer(func { show(1); }, 4, 1);
});
