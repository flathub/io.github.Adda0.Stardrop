{
  description = "Development tooling for the Stardrop Flatpak";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";
  };

  outputs =
    inputs@{ self, flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      perSystem =
        { pkgs, ... }:
        let
          tools = with pkgs; [
            appstream
            desktop-file-utils
            flatpak
            flatpak-builder
            just
          ];
        in
        {
          devShells.default = pkgs.mkShell { packages = tools; };

          checks.flatpak-metadata =
            pkgs.runCommand "stardrop-flatpak-metadata"
              {
                nativeBuildInputs = tools;
              }
              ''
                # Even --show-manifest creates a Flatpak Builder state directory.
                cp --recursive ${self}/. .
                just check
                touch "$out"
              '';
        };
    };
}
