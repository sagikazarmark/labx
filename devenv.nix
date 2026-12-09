{
  pkgs,
  inputs,
  ...
}:

{
  packages = [
    pkgs.just
    pkgs.golangci-lint
    pkgs.goreleaser

    # Built from this repository's flake, at the version required in go.mod.
    inputs.labx.packages.${pkgs.stdenv.hostPlatform.system}.labctl
  ];

  languages = {
    go = {
      enable = true;
      version = "1.27.4";
    };
  };
}
