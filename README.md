# rMlib-Paper-Pro

rMlib, the C++ library for reMarkable apps from Timothy Werquin's
[rM2-stuff](https://github.com/timower/rM2-stuff), ported to the reMarkable
Paper Pro and Paper Pro Move, for apps that draw their own screen, like
[reTerm](https://github.com/cyprienruffino/reTerm). It's a fork: it
supports only the Paper Pro family.

What it gives an app:
- **The screen**, through [AppLoad](https://github.com/asivery/rm-appload)'s
  qtfb: apps run as AppLoad apps, inside xochitl.
- **Input**: touch, pen and rotation from AppLoad; the power key and
  keyboards (the Type Folio and other input devices) read directly, with
  hot-plugging through udev.
- **A widget toolkit** (`UI/`): text, buttons, flex layouts, navigation,
  gestures.
- **unistdpp**, rMlib's C++ wrappers for POSIX calls.

## Differences from rM2-stuff's rMlib

- The Paper Pro family only: no reMarkable 1 or 2 (their framebuffers,
  input devices, battery paths).
- Drawing through AppLoad's qtfb.
- A library of its own: shared libraries, install rules and a CMake package
  (`find_package(rMlib-Paper-Pro)`), with its dependencies from the system.
- The emulator emulates a Paper Pro (or a Move, with `RMLIB_EMULATE=move`).
  The uinput emulation is gone.

## Using it

With Nix, `package.nix` is for `callPackage`, and the flake's overlay adds
`rmlib-paper-pro` and `rmlib-paper-pro-emulator`. In an app's CMake:

```cmake
find_package(rMlib-Paper-Pro REQUIRED)
target_link_libraries(myapp PRIVATE rMlib::rMlib)
```

then include `<UI.h>`, `<FrameBuffer.h>`, `<Input.h>`...

## Building

There are two builds: one for the tablets, and the emulator, for a PC,
which draws in an SDL window and is the one the unit tests need.

```sh
nix build .#emulator    # for this PC; runs the unit tests
nix build .#rmlib       # for the tablets (cross-compiled on a PC)
```

Without Nix, CMake needs tl-expected, utf8cpp, libevdev and libudev (SDL2
and Catch2 for the emulator and tests):

```sh
cmake -B build -G Ninja -DEMULATE=ON -DBUILD_TESTS=ON   # the emulator, with the tests
cmake --build build && ctest --test-dir build
```

`RMLIB_SHOW_UPDATES=1` makes the emulator show each screen update.

## Licence

GNU General Public License, version 3 ([LICENSE](LICENSE)), as rM2-stuff.
Built into the library, each under its own licence ([LICENSES](LICENSES)):
[stb](https://github.com/nothings/stb) (MIT or public domain) and the Noto
Sans Mono font (SIL Open Font License 1.1).

The history of rMlib's files in rM2-stuff is kept: `git log` shows who
wrote what.
