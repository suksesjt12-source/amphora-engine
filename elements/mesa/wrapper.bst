kind: manual

description: |
  GameNative/Mesa Vulkan wrapper built in Amphora's Android Bionic HAL
  profile for non-Turnip GPUs (Mali, PowerVR, Xclipse, unsupported Adreno).
  The build exports the Android HAL entry points expected by Wine and
  delegates execution to the device's vendor Vulkan driver. It retains the
  wrapper's Vulkan compatibility, extension filtering, memory-aware pipeline
  compilation, and persistent pipeline-cache behavior.

  Important: the standalone build-wrapper-gamenative.sh package is not a
  drop-in artifact for Amphora. It configures platforms=x11, undefines
  __ANDROID__, and packages an ICD plus AdrenoTools hooks. Amphora instead
  builds platforms=android and installs libvulkan_wrapper.so as a HAL module.
  Do not replace this profile with the standalone X11 archive.

  The artifact is /opt/wrapper/lib/libvulkan_wrapper.so, unstripped.

depends:
- filename: sdk/toolchain.bst
  type: build

sources:
- kind: git
  url: https://github.com/suksesjt12-source/wrapper-bionic.git
  track: sync/upstream-vulkan-compat-2026-12-18
  ref: d7497a7fb276427e67e02c3575118177232c7396
  checkout-submodules: false
- kind: local
  path: scripts/wrapper.sh
  directory: .bst/scripts

environment:
  TARGET_TRIPLE: "%{target-triple}"
  ANDROID_NDK_HOME: "%{ndk-root}"
  WRAPPER_PREFIX: /opt/wrapper
  INSTALL_ROOT: "%{install-root}"
  JOBS: "%{max-jobs}"
  # Checked against the git source ref by ci/lint/check-pins.py.
  WRAPPER_COMMIT: d7497a7fb276427e67e02c3575118177232c7396

environment-nocache:
- JOBS

config:
  build-commands:
  - bash .bst/scripts/wrapper.sh build
  install-commands:
  - bash .bst/scripts/wrapper.sh install
  strip-commands: []
