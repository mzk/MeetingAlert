// swift-tools-version:6.0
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
        // Swift Testing (works with Command Line Tools alone, no Xcode needed).
        .testTarget(name: "MeetingAlertCoreTests", dependencies: ["MeetingAlertCore"]),
    ],
    swiftLanguageModes: [.v5]
)
