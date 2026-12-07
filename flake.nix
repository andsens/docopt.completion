{
  description = "Shell completion generated from docopt help texts";
  inputs = {
    systems.url = "github:nix-systems/default-linux";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };
  outputs =
    { systems, flake-parts, ... }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { self, ... }:
      {
        systems = import systems;
        flake.homeModules.default = import ./nix/home-module.nix { inherit self; };
        perSystem =
          { pkgs, self', ... }:
          {
            packages.default = pkgs.callPackage ./nix/package.nix { };
            # The tests that drive bash and zsh in a pty, kept out of the package build
            checks.pty = self'.packages.default.overridePythonAttrs {
              disabledTestMarks = [ ];
              enabledTestMarks = [ "pty" ];
            };
          };
      }
    );
}
