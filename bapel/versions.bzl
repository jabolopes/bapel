"""Published Bapel compiler release URLs and SHA-256 checksums per platform."""

PLATFORMS = {
    "linux_x86_64": [
        "@platforms//os:linux",
        "@platforms//cpu:x86_64",
    ],
    "linux_arm64": [
        "@platforms//os:linux",
        "@platforms//cpu:arm64",
    ],
    "macos_arm64": [
        "@platforms//os:osx",
        "@platforms//cpu:arm64",
    ],
    "windows_x86_64": [
        "@platforms//os:windows",
        "@platforms//cpu:x86_64",
    ],
}

# Populate when publishing prebuilt `bpl` binaries to GitHub Releases:
#
# BAPEL_VERSIONS = {
#     "0.1.0": {
#         "linux_x86_64": {
#             "url": "https://github.com/bapel-lang/bapel/releases/download/v0.1.0/bpl-linux-x86_64",
#             "sha256": "<64-hex-sha256>",
#         },
#     },
# }
BAPEL_VERSIONS = {}
