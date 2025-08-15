// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StickerBlast",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "StickerBlast",
            targets: ["StickerBlast"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/groue/GRDB.swift.git", from: "6.24.0"),
        .package(url: "https://github.com/apple/swift-log.git", from: "1.5.0")
    ],
    targets: [
        .executableTarget(
            name: "StickerBlast",
            dependencies: [
                .product(name: "GRDB", package: "GRDB.swift"),
                .product(name: "Logging", package: "swift-log")
            ],
            path: "Sources",
            exclude: ["TelegramKit/TDLibBridge.h", "TelegramKit/TDLibBridge.mm"],
            sources: [
                "AppCore/",
                "TelegramKit/",
                "StickerStore/",
                "PickerUI/",
                "Inserter/", 
                "SettingsUI/",
                "Utilities/"
            ],
            cSettings: [
                .headerSearchPath("../Vendor/tdlib/include"),
                .headerSearchPath("../Vendor/libwebp/include"),
                .define("HAVE_CONFIG_H", to: "1")
            ],
            linkerSettings: [
                .linkedLibrary("tdclient", .when(platforms: [.macOS])),
                .linkedLibrary("tdjson_static", .when(platforms: [.macOS])),
                .linkedLibrary("tdcore", .when(platforms: [.macOS])),
                .linkedLibrary("tdutils", .when(platforms: [.macOS])),
                .linkedLibrary("tdapi", .when(platforms: [.macOS])),
                .linkedLibrary("tdactor", .when(platforms: [.macOS])),
                .linkedLibrary("tddb", .when(platforms: [.macOS])),
                .linkedLibrary("tdsqlite", .when(platforms: [.macOS])),
                .linkedLibrary("webp", .when(platforms: [.macOS])),
                .linkedLibrary("webpdemux", .when(platforms: [.macOS])),
                .linkedLibrary("webpmux", .when(platforms: [.macOS])),
                .linkedLibrary("sharpyuv", .when(platforms: [.macOS])),
                .unsafeFlags([
                    "-L../Vendor/tdlib/lib",
                    "-L../Vendor/libwebp/lib"
                ])
            ]
        ),
        .target(
            name: "TDLibBridge",
            path: "Sources/TelegramKit",
            sources: ["TDLibBridge.mm"],
            publicHeadersPath: ".",
            cxxSettings: [
                .headerSearchPath("../../Vendor/tdlib/include"),
                .define("HAVE_CONFIG_H", to: "1")
            ]
        )
    ],
    cxxLanguageStandard: .cxx17
)