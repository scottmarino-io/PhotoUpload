// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "PhotoUpload",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "PhotoUpload",
            targets: ["PhotoUpload"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/AzureAD/microsoft-authentication-library-for-objc", from: "1.2.0")
    ],
    targets: [
        .target(
            name: "PhotoUpload",
            dependencies: [
                .product(name: "MSAL", package: "microsoft-authentication-library-for-objc")
            ]
        ),
    ]
)
