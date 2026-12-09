# Go sources and vendored modules shared by labx and labctl.
#
# labctl is declared as a Go tool dependency in go.mod, so labx's vendored
# modules contain everything needed to build it at exactly that version.
{ lib }:

{
  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../go.mod
      ../go.sum
      ../main.go
      ../version.go
      ../cmd
      ../core
      ../extended
      ../internal
      ../labx
      ../pkg
    ];
  };

  vendorHash = "sha256-8WetrMeLyyecyX6mYQRgv/AenHDnkDDsVepAAw4qv/I=";

  # A fixed-output derivation's store path depends only on its name and hash,
  # so giving both packages the same name lets them share the vendored modules.
  # The name includes a digest of go.mod and go.sum: otherwise a stale vendorHash
  # would silently reuse previously fetched modules instead of failing with a hash mismatch.
  overrideModAttrs = _: {
    name = "labx-go-modules-${
      builtins.substring 0 12 (
        builtins.hashString "sha256" (builtins.readFile ../go.mod + builtins.readFile ../go.sum)
      )
    }";
  };
}
