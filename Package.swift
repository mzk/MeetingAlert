// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "MeetingAlert",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "MeetingAlert", targets: ["MeetingAlert"]),
        .library(name: "MeetingAlertCore", targets: ["MeetingAlertCore"]),
    ],
    targets: [
        // Pure logic (Foundation only) – fully unit-tested.
        .target(name: "MeetingAlertCore"),
        // The macOS menu bar app (AppKit + EventKit).
        .executableTarget(
            name: "MeetingAlert",
            dependencies: ["MeetingAlertCore"],
            linkerSettings: [
                .linkedFramework("AppKit", .when(platforms: [.macOS])),
                .linkedFramework("EventKit", .when(platforms: [.macOS])),
                .linkedFramework("ServiceManagement", .when(platforms: [.macOS])),
            ]
        ),
        .testTarget(name: "MeetingAlertCoreTests", dependencies: ["MeetingAlertCore"]),
    ]
)
