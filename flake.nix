{
  description = "rMlib for the reMarkable Paper Pro family";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      forAllSystems = lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      # rmlib-paper-pro (the tablet's) and rmlib-paper-pro-emulator
      overlays.default = final: prev: {
        rmlib-paper-pro = final.callPackage ./package.nix { };
        rmlib-paper-pro-emulator = final.callPackage ./package.nix { emulate = true; };
      };

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tablet =
            if system == "aarch64-linux" then
              pkgs.callPackage ./package.nix { }
            else
              pkgs.pkgsCross.aarch64-multiplatform.callPackage ./package.nix { };
        in
        {
          # The library for the tablets: built natively on aarch64, else
          # cross-compiled
          default = tablet;
          rmlib = tablet;
          # The library for this PC, with the SDL emulator
          emulator = pkgs.callPackage ./package.nix { emulate = true; };
          # An example app, for the tablets
          hello = (if system == "aarch64-linux" then pkgs else pkgs.pkgsCross.aarch64-multiplatform)
            .callPackage ./examples/hello/package.nix { rmlib-paper-pro = tablet; };
        }
      );
    };
}
