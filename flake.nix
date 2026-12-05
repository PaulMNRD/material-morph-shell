{
  description = "Material Morph Shell: a Material 3 dynamic island for Wayland, built on Quickshell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    quickshell = {
      url = "git+https://git.outfoxxed.me/quickshell/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      quickshell,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        material-morph-shell = pkgs.callPackage ./nix/package.nix {
          quickshell = quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default;
        };
        default = material-morph-shell;
      });

      apps = forAllSystems (pkgs: rec {
        material-morph-shell = {
          type = "app";
          program = nixpkgs.lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.default;
          meta.description = "Run Material Morph Shell";
        };
        default = material-morph-shell;
      });

      checks = forAllSystems (
        pkgs:
        import ./nix/checks.nix {
          inherit pkgs self;
          package = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        }
      );

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
            pkgs.qt6.qtdeclarative # qmllint, qmlformat
            (pkgs.python3.withPackages (ps: [ ps.jsonschema ]))
            pkgs.nixfmt
          ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
