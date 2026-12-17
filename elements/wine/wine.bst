kind: manual

description: |
  Wine for the Amphora engine: Valve Proton Experimental
  (experimental-11.0-20261123b) plus the Android borderless-window patch
  stack maintained in suksesjt12-source/proton-wine. Unix side aarch64 Bionic
  (API 30,
  16 KB pages); PE side aarch64 + arm64ec (ARM64X) + i386.

  The artifact is the unstripped install tree under /opt/wine;
  runtime.bst packages the device archive from it.

depends:
- filename: sdk/toolchain.bst
  type: build
- filename: wine/host-freetype.bst
  type: build
- filename: libs/freetype.bst
  type: build
  config:
    location: /opt/android-sysroot
- filename: libs/gnutls.bst
  type: build
  config:
    location: /opt/android-sysroot
- filename: libs/media.bst
  type: build
  config:
    location: /opt/android-sysroot
- filename: wine/script.bst
  type: build
- filename: tools/ccache.bst
  type: build

sandbox:
  remote-apis-socket:
    path: /tmp/reapi.sock
    action-cache-enable-update: True

sources:
- kind: git
  url: https://github.com/suksesjt12-source/proton-wine.git
  track: fix/borderless-nonclient-view-lifecycle
  ref: 03c8eb1506f94de2b9d97c729bba33e833a4a775
  checkout-submodules: false

environment:
  TARGET_TRIPLE: "%{target-triple}"
  ANDROID_NDK_HOME: "%{ndk-root}"
  LLVM_MINGW_ROOT: /opt/llvm-mingw
  TARGET_SYSROOT: /opt/android-sysroot
  HOST_FREETYPE: /opt/host-freetype
  LD_LIBRARY_PATH: /opt/host-freetype/lib
  WINE_PREFIX: /opt/wine
  INSTALL_ROOT: "%{install-root}"
  JOBS: "%{max-jobs}"

environment-nocache:
- JOBS

config:
  build-commands:
  - bash /opt/amphora/scripts/wine.sh build
  install-commands:
  - bash /opt/amphora/scripts/wine.sh install
  strip-commands: []
