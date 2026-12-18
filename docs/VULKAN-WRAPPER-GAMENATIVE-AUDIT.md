# Vulkan wrapper source audit: GameNative vs Amphora

Audit date: 2026-12-18

## Scope

This compares the GameNative wrapper source at `leegao/gamenative-wrapper`
branch `wrapper-25` (commit
`8a01bd85f35a626181d7441a67ae7a1ad129c36b`) with the Android wrapper source
pinned by Amphora Engine (commit
`33c6136c1b074a5365b8b6bd479c715145a37471`).

The target is Amphora's ARM64 Android Vulkan path on non-Turnip devices,
including Mali. This is a source/build-architecture audit, not a device
benchmark.

## Findings

### 1. The standalone GameNative package is not an Android HAL build

The upstream GameNative package script
`.github/scripts/build-wrapper-gamenative.sh` configures Mesa with:

- `-Dplatforms=x11`
- `-U__ANDROID__`
- a Termux sysroot and X11 dependencies
- AdrenoTools hook libraries and an ICD JSON package

That package is intended for the GameNative container/driver-manager path.
It is not interchangeable with the Android HAL module loaded by Amphora.

### 2. The upstream GameNative wrapper source lacks the HAL adapter used by Amphora

At `wrapper-25`, `src/vulkan/wrapper/meson.build` links the AdrenoTools
subproject unconditionally and does not add an Android-specific
`wrapper_android.c` source. The corresponding Android HAL adapter is absent
from that source tree.

Amphora's pinned wrapper source has the required platform split:

- AdrenoTools is linked only when the target is not Android.
- `wrapper_android.c` is included for Android.
- The HAL module exports `HAL_MODULE_INFO_SYM` and provides the Android
  Vulkan HAL open/close and dispatch callbacks.
- The wrapper also exports the Vulkan ICD entrypoint used by the runtime's
  loader path.

### 3. Amphora's fork contains fixes and compatibility work absent upstream

The current Amphora-pinned fork has additional wrapper implementation files,
including core-version lowering, SPIR-V lowering, dynamic-stride/divisor
handling, ASTC transcoding, and BCn GPU/cache paths.

One directly verifiable safety/correctness difference is extension blacklist
parsing:

- GameNative `wrapper-25` tokenizes the process environment value in place
  and uses substring matching.
- Amphora's fork copies the environment value, uses `strtok_r`, trims
  whitespace, and compares complete Vulkan extension names.

Replacing the Amphora source with the older upstream branch would therefore
remove Android HAL support and regress existing compatibility behavior unless
those changes were ported and revalidated.

## Existing Android build gates

Amphora's `scripts/wrapper.sh` configures `platforms=android` for an
ARM64 Android NDK target and builds only
`src/vulkan/wrapper/libvulkan_wrapper.so`.

The wrapper's `packaging/check-so.sh` verifies:

- exported `HMI` and `vk_icdGetInstanceProcAddr` symbols;
- no RUNPATH/RPATH;
- no forbidden X11, AdrenoTools, or unrelated Android shared-library
  dependencies;
- 16 KB LOAD-segment alignment;
- strict dynamic-symbol export isolation.

The Amphora runtime build previously completed successfully in GitHub Actions:
https://github.com/suksesjt12-source/amphora-engine/actions/runs/50319328442

This verifies the CI build path only. It does not establish that the wrapper
improves frame rate, fixes the 20 FPS behavior, or is validated on a Mali-G57
device.

## Decision

Keep the current Amphora-pinned Android wrapper as the runtime path. Do not
replace it with the standalone GameNative package or pin the older
`wrapper-25` source directly.

If a future GameNative change is worth adopting, port it as an isolated patch
to the Android-capable fork, preserve the HAL adapter and existing checks, then
run ARM64 CI and on-device Mali validation before considering it for the
LauncherZ runtime.
