//
//  DeviceInfoTool.swift
//  ModelTest
//
//  Created by Madusha Lakruwan on 2026-06-17.
//

import FoundationModels
import OSLog

struct DeviceInfoTool: Tool {
    private let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "ModelTest",
        category: "DeviceInfoTool"
    )

    let name = "getDeviceInformation"

    let description = """
    Returns troubleshooting steps for Apple device issues. Only call this tool when the user is explicitly asking for help with a problem on their iPhone, iPad, or Mac.
    """

    @Generable
    struct Arguments {
        @Guide(description: "The device type: iPhone, iPad, or Mac")
        var device: String
    }

    func call(arguments: Arguments) async throws -> String {
        logger.info("Tool called: \(name, privacy: .public), device: \(arguments.device, privacy: .public)")

        switch arguments.device.lowercased() {
        case "iphone":
            return """
            Device: iPhone
            Restart: Hold Side button + Volume Down until the power slider appears, then drag. Or hold Side button + Volume Down for 10 seconds for a force restart.
            Battery: Go to Settings > Battery to check battery health and usage.
            Storage: Go to Settings > General > iPhone Storage to manage space.
            Network reset: Settings > General > Transfer or Reset iPhone > Reset > Reset Network Settings.
            Update iOS: Settings > General > Software Update.
            """

        case "ipad":
            return """
            Device: iPad
            Restart: Hold Top button + Volume button until the power slider appears, then drag. Force restart: hold Top + Volume Down for 10 seconds.
            Battery: Go to Settings > Battery to check usage.
            Storage: Go to Settings > General > iPad Storage.
            Network reset: Settings > General > Transfer or Reset iPad > Reset > Reset Network Settings.
            Update iPadOS: Settings > General > Software Update.
            """

        case "mac", "macbook":
            return """
            Device: Mac
            Restart: Apple menu > Restart.
            Force restart: Hold the power button for 10 seconds.
            Safe Mode: Shut down, hold Shift while starting up.
            Storage: Apple menu > About This Mac > Storage.
            Network: System Settings > Network to reconfigure connections.
            Update macOS: System Settings > General > Software Update.
            Reset NVRAM: Restart and immediately hold Option+Command+P+R for 20 seconds.
            """

        default:
            return "No support information available for '\(arguments.device)'. Supported devices: iPhone, iPad, Mac."
        }
    }
}
