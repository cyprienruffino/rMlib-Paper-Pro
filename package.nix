# rMlib for the reMarkable Paper Pro family, for callPackage. Cross-compiles
# like any nixpkgs package: build tools in nativeBuildInputs, the tablet's
# libraries in buildInputs.
#
# emulate: for a PC instead, the screen and input in an SDL window (the unit
# tests run as part of that build)
{
  lib,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  xxd,
  tl-expected,
  utf8cpp,
  libevdev,
  udev,
  sdl2-compat,
  catch2_3,
  emulate ? false,
}:

stdenv.mkDerivation {
  pname = "rmlib-paper-pro" + lib.optionalString emulate "-emulator";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./CMakeLists.txt
      ./cmake
      ./libs
      ./vendor
      ./test
    ];
  };

  strictDeps = true;
  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    xxd
  ];
  buildInputs = [ utf8cpp ] ++ lib.optionals (!emulate) [ libevdev udev ];
  # In rMlib's public headers
  propagatedBuildInputs = [ tl-expected ] ++ lib.optional emulate sdl2-compat;

  cmakeFlags = [
    (lib.cmakeBool "EMULATE" emulate)
    (lib.cmakeBool "BUILD_TESTS" emulate)
  ];

  doCheck = emulate;
  checkInputs = [ catch2_3 ];

  meta = {
    description = "rMlib, from rM2-stuff, for the reMarkable Paper Pro family";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
