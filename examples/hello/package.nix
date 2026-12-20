# The example app, as an AppLoad app's folder: $out/rmlib-hello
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
    app=$out/rmlib-hello
    mkdir -p $app
    mv $out/bin/rmlib-hello $app/
    rmdir $out/bin
    cp ${./external.manifest.json} $app/external.manifest.json
  '';
}
