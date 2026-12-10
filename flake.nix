{
  description = "Nix packaging scaffold for knip";

  nixConfig = {
    extra-substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://rogernavelsaker.cachix.org"
      "https://nacosolutions.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "rogernavelsaker.cachix.org-1:n1DtzMNhA9Rz4Kg3xlXOi/KceULu8VrMbs9WXyMFQNQ="
      "nacosolutions.cachix.org-1:JzCiW2CLcuLXtwOVAg3SlSK/kpqWbfSFEVenyKVUlug="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, utils }:
    utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        version = "6.55.0";

        src = pkgs.fetchurl {
          url = "https://registry.npmjs.org/knip/-/knip-${version}.tgz";
          hash = "sha256-Ecfe7Q5wBjOG7RTBo71eKfQQHYYpDu4l6dY/C5rfrFc=";
        };

        knip = pkgs.buildNpmPackage {
          pname = "knip";
          inherit version src;
          postPatch = ''
            cp ${./package-lock.json} package-lock.json
          '';
          npmDepsFetcherVersion = 2;
          npmDepsHash = "sha256-C0cwPTgLsPiw/6AXKm8w6gt1YPqi/tJed9Ad2TTfuiI=";
          npmFlags = [
            "--ignore-scripts"
            "--legacy-peer-deps"
          ];
          npmInstallFlags = [ "--include=dev" ];
          npmPruneFlags = [ "--include=dev" ];
          dontNpmBuild = true;

          meta = with pkgs.lib; {
            description = "Find unused files, dependencies and exports in your JavaScript and TypeScript projects";
            homepage = "https://knip.dev";
            license = licenses.isc;
            mainProgram = "knip";
          };
        };
      in
      {
        packages = {
          inherit knip;
          default = knip;
        };
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [ nix-update ];
        };
      }
    );
}
