{
  description = "Cytrence Kiwi - Native-like KVM development tool";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
      in
      {
        packages.default = self.packages.${system}.cytrencekiwi;
        packages.cytrencekiwi = pkgs.callPackage ./default.nix { };
      });
}
