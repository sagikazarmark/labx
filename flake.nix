{
  description = "labx - opinionated tools for iximiuz Labs content";

  nixConfig = {
    extra-substituters = [ "https://iximiuz-labs.cachix.org" ];
    extra-trusted-public-keys = [
      "iximiuz-labs.cachix.org-1:oOfdiTM2+1QEESIjRY3S9HOopvInfI9wHfnIbMDtKlg="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      revision = self.shortRev or self.dirtyShortRev or "dirty";
      labxVersion = "0-unstable-${lib.substring 0 8 (self.lastModifiedDate or "19700101")}-${revision}";
    in
    {
      overlays.default = final: _prev: {
        labctl = final.callPackage ./nix/labctl/package.nix { };
        labctl-bin = final.callPackage ./nix/labctl/bin.nix { };
        labx = final.callPackage ./nix/labx.nix { version = labxVersion; };
      };

      packages = forAllSystems (
        pkgs:
        let
          pkgs' = pkgs.extend self.overlays.default;
        in
        {
          inherit (pkgs') labctl labctl-bin labx;
          default = pkgs'.labx;
        }
      );

      checks = forAllSystems (
        pkgs:
        let
          labctlVersion = pkgs.callPackage ./nix/labctl/version.nix { };
          binVersion = (lib.importJSON ./nix/labctl/bin-sources.json).version;
        in
        {
          inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) labctl labctl-bin labx;

          # Release binaries only exist for tags: when go.mod requires a commit, labctl-bin stays on the last pinned release.
          labctl-bin-version =
            if labctlVersion.isRelease && labctlVersion.version != binVersion then
              throw "labctl-bin is pinned to ${binVersion}, but go.mod requires ${labctlVersion.goVersion}: run nix/labctl/update-bin.sh"
            else
              pkgs.emptyFile;
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
