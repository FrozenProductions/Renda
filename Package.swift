// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "Renda",
  platforms: [.macOS(.v26)],
  dependencies: [
    .package(
      url: "https://github.com/MrKai77/Luminare.git",
      revision: "fe4752dbba51b03f1fda5fb2448773a871c56afc")
  ],
  targets: [
    .executableTarget(name: "Renda", dependencies: ["Luminare"]),
  ]
)
