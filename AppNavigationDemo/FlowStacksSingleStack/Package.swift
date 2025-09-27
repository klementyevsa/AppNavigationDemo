// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "FlowStacksSingleStack",
  platforms: [.iOS(.v15)],
  products: [
    .library(name: "FlowStacksSingleStack", targets: ["FlowStacksSingleStack"])
  ],
  dependencies: [
    .package(url: "https://github.com/johnpatrickmorgan/FlowStacks", from: "0.9.0")
  ],
  targets: [
    .target(
      name: "FlowStacksSingleStack",
      dependencies: [
        .product(name: "FlowStacks", package: "flowstacks")
      ],
      path: "Sources/FlowStacksSingleStack"
    )
  ]
)
