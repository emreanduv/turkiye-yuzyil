// swift-tools-version:5.9
// Gece Ufku ortak Swift kodu için denetim testleri (ChatGPT bağımsız denetimi, P0: K-02…K-05).
// Ortak/*.swift dosyaları derlemeden önce iş akışında buraya kopyalanır (tek kaynak Ortak/).
import PackageDescription

let package = Package(
    name: "GeceUfkuTestleri",
    platforms: [.macOS(.v14)],
    dependencies: [.package(url: "https://github.com/batoulapps/adhan-swift", from: "1.5.0")],
    targets: [
        .executableTarget(name: "GeceUfkuTestleri",
                          dependencies: [.product(name: "Adhan", package: "adhan-swift")],
                          path: "Sources/GeceUfkuTestleri"),
    ]
)
