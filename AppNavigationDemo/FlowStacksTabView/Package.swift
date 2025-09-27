// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "FlowStacksTabView",
  platforms: [.iOS(.v15)],
  products: [
    .library(name: "FlowStacksTabView", targets: ["FlowStacksTabView"])
  ],
  dependencies: [
    .package(url: "https://github.com/johnpatrickmorgan/FlowStacks", from: "0.9.0")
  ],
  targets: [
    .target(
      name: "FlowStacksTabView",
      dependencies: [
        .product(name: "FlowStacks", package: "flowstacks")
      ],
      path: "Sources/FlowStacksTabView"
    )
  ]
)
