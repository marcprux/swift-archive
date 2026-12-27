// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "Archive",
    platforms: [.macOS(.v13), .iOS(.v15), .tvOS(.v15), .watchOS(.v10)],
    products: [
        .library(name: "Archive", targets: ["Archive"]),
    ],
    traits: [
        // On macOS, zlib, bzip2 and liblzma are in the SDK, and zstd is built
        // from source. On Linux, dev packages (liblzma-dev, libbz2-dev,
        // libzstd-dev) must be installed separately, so compression traits
        // are not enabled by default.
        .trait(name: "GzipSupport", description: "Enable gzip compression (zlib)"),
        .trait(name: "Bzip2Support", description: "Enable bzip2 compression"),
        .trait(name: "LZMASupport", description: "Enable lzma compression (requires liblzma)"),
        .trait(name: "ZstdSupport", description: "Enable Zstandard compression (requires libzstd)"),
        .default(enabledTraits: [/*"GzipSupport"*/]),
    ],
    dependencies: [
        // Only used on macOS, where the SDK has no libzstd.
        .package(url: "https://github.com/facebook/zstd", from: "1.5.7"),
    ],
    targets: [
        .target(
            name: "CArchive",
            dependencies: [
                .target(name: "Cliblzma", condition: .when(platforms: [.linux, .windows], traits: ["LZMASupport"])),
                .target(name: "Clibzstd", condition: .when(platforms: [.linux, .windows], traits: ["ZstdSupport"])),
                .product(name: "libzstd", package: "zstd", condition: .when(platforms: [.macOS], traits: ["ZstdSupport"])),
            ],
            path: "libarchive",
            exclude: [ "test" ],
            publicHeadersPath: ".",
            cSettings: [
                .headerSearchPath("../contrib/android/include", .when(platforms: [.android])),
                // The macOS SDK has liblzma, but not its headers.
                .headerSearchPath("../Sources/CLZMAHeaders/include", .when(platforms: [.macOS], traits: ["LZMASupport"])),
                .define("PLATFORM_CONFIG_H", to: "\"config_spm.h\""),
                .define("HAVE_ZLIB_H", .when(traits: ["GzipSupport"])),
                .define("HAVE_LIBZ", .when(traits: ["GzipSupport"])),
                .define("HAVE_BZLIB_H", .when(platforms: [.macOS, .linux, .windows], traits: ["Bzip2Support"])),
                .define("HAVE_LIBBZ2", .when(platforms: [.macOS, .linux, .windows], traits: ["Bzip2Support"])),
                .define("HAVE_LZMA_H", .when(platforms: [.macOS, .linux, .windows], traits: ["LZMASupport"])),
                .define("HAVE_LIBLZMA", .when(platforms: [.macOS, .linux, .windows], traits: ["LZMASupport"])),
                // Not on macOS: its liblzma has the multi-threaded encoder only since macOS 14.
                .define("HAVE_LZMA_STREAM_ENCODER_MT", .when(platforms: [.linux, .windows], traits: ["LZMASupport"])),
                .define("HAVE_ZSTD_H", .when(platforms: [.macOS, .linux, .windows], traits: ["ZstdSupport"])),
                .define("HAVE_LIBZSTD", .when(platforms: [.macOS, .linux, .windows], traits: ["ZstdSupport"])),
                .define("HAVE_ZSTD_compressStream", .when(platforms: [.macOS, .linux, .windows], traits: ["ZstdSupport"])),
            ],
            linkerSettings: [
                .linkedLibrary("z", .when(traits: ["GzipSupport"])),
                .linkedLibrary("bz2", .when(platforms: [.macOS, .linux, .windows], traits: ["Bzip2Support"])),
                .linkedLibrary("lzma", .when(platforms: [.macOS, .linux, .windows], traits: ["LZMASupport"])),
                .linkedLibrary("zstd", .when(platforms: [.linux, .windows], traits: ["ZstdSupport"])),
                .linkedLibrary("iconv", .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS])),
                .linkedLibrary("crypto", .when(platforms: [.linux])),
            ]
        ),
        .systemLibrary(
            name: "Cliblzma",
            pkgConfig: "liblzma",
            providers: [
                .apt(["liblzma-dev"])
            ]
        ),
        .systemLibrary(
            name: "Clibzstd",
            pkgConfig: "libzstd",
            providers: [
                .apt(["libzstd-dev"])
            ]
        ),
        .target(
            name: "Archive",
            dependencies: ["CArchive"]
        ),
        .testTarget(
            name: "ArchiveTests",
            dependencies: ["Archive"]
        ),
    ]
)
