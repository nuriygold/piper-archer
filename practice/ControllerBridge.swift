import Foundation
import GameController

// Read the OS's semantic gamepad input. FlightGear's older HID joystick
// driver does not expose the analog axes of this controller on this Mac.
GCController.shouldMonitorBackgroundEvents = true
let endpoint = URL(string: "http://127.0.0.1:8099/json/sim/kfty-controller")!
let configuration = URLSessionConfiguration.ephemeral
configuration.timeoutIntervalForRequest = 0.3
configuration.timeoutIntervalForResource = 0.5
let session = URLSession(configuration: configuration)
var pending = false
var announced = false
var previous: [String: Double] = [:]
var lastController: GCController?

func transmit(_ values: [String: Double]) {
    guard !pending else { return }
    pending = true
    let children: [[String: Any]] = values.sorted { $0.key < $1.key }.map {
        ["name": $0.key, "value": $0.value]
    }
    var request = URLRequest(url: endpoint)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try? JSONSerialization.data(withJSONObject: ["children": children])
    session.dataTask(with: request) { _, _, _ in
        DispatchQueue.main.async { pending = false }
    }.resume()
}

let timer = Timer.scheduledTimer(withTimeInterval: 0.04, repeats: true) { _ in
    guard let controller = GCController.controllers().first(where: { $0.extendedGamepad != nil }),
          let pad = controller.extendedGamepad else {
        transmit(["connected": 0, "heartbeat": Date().timeIntervalSince1970])
        return
    }
    if lastController !== controller { lastController = controller; announced = false }
    if !announced {
        print("Connected: \(controller.vendorName ?? "gamepad")")
        for (key, button) in [("a", pad.buttonA), ("b", pad.buttonB),
                              ("x", pad.buttonX), ("y", pad.buttonY)] {
            print("Face input \(key): \(button.localizedName ?? "unlabelled")")
        }
        fflush(stdout)
        announced = true
    }
    let values: [String: Double] = [
        "connected": 1,
        "heartbeat": Date().timeIntervalSince1970,
        "left-x": Double(pad.leftThumbstick.xAxis.value),
        "left-y": Double(pad.leftThumbstick.yAxis.value),
        "right-x": Double(pad.rightThumbstick.xAxis.value),
        "right-y": Double(pad.rightThumbstick.yAxis.value),
        "left-bumper": Double(pad.leftShoulder.value),
        "right-bumper": Double(pad.rightShoulder.value),
        "dpad-up": Double(pad.dpad.up.value),
        "dpad-down": Double(pad.dpad.down.value),
        "a": Double(pad.buttonA.value), "b": Double(pad.buttonB.value),
        "x": Double(pad.buttonX.value), "y": Double(pad.buttonY.value),
        "menu": Double(pad.buttonMenu.value),
        "options": Double(pad.buttonOptions?.value ?? 0)
    ]
    for (key, value) in values where key != "heartbeat" {
        if abs(value - (previous[key] ?? 0)) > 0.25 {
            print("\(key)=\(String(format: "%.2f", value))")
            fflush(stdout)
        }
    }
    previous = values
    transmit(values)
}
RunLoop.main.add(timer, forMode: .common)
RunLoop.main.run()
