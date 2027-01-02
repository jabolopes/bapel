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

BAPEL_VERSIONS = {
    "0.1.0": {
        "linux_x86_64": {
            "url": "https://github.com/bapel-lang/bapel/releases/download/v0.1.0/bpl-linux-x86_64",
            "sha256": "928d27a1ab80ca04ead1a3d4f18312341fd91740640de0353a5185fab3ae0584",
        },
    },
    "0.2.0": {
        "linux_x86_64": {
            "url": "https://github.com/bapel-lang/bapel/releases/download/v0.2.0/bpl-linux-x86_64",
            "sha256": "4cf512a372eb460361dd7013d98c3473ee2eec87ea5b743f4c6e87e238a4ea35",
        },
    },
}
