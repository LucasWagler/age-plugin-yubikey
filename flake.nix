{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    crane.url = "github:ipetkov/crane";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      crane,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        craneLib = crane.mkLib pkgs;

        crate = craneLib.buildPackage {
          src = craneLib.cleanCargoSource ./.;

          # Add extra inputs here or any other derivation settings
          # doCheck = true;
          buildInputs = [
            pkgs.pcsclite
            pkgs.openssl
          ];
          nativeBuildInputs = [ pkgs.pkg-config ];
        };
      in
      {
        packages.default = crate;
        devShells.default = craneLib.devShell {
          inputsFrom = [ crate ];
          # packages = [ pkgs.rust-analyzer ];
        };
      }
    );
}
