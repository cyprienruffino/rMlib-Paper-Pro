# The example app: $out is its AppLoad app folder
{
  stdenv,
  cmake,
  ninja,
  rmlib-paper-pro,
}:

stdenv.mkDerivation {
  pname = "rmlib-hello";
  version = "0.1.0";
  src = ./.;

  strictDeps = true;
  nativeBuildInputs = [
    cmake
    ninja
  ];
  buildInputs = [ rmlib-paper-pro ];

  postInstall = ''
    mv $out/bin/rmlib-hello $out/
    rmdir $out/bin
    cp ${./external.manifest.json} $out/external.manifest.json
  '';
  # The binary is at the top, which stdenv doesn't strip by default
  stripDebugList = [ "." ];
}
