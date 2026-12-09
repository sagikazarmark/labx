{
  lib,
  callPackage,
  buildGoModule,
  installShellFiles,
  stdenv,
}:

let
  source = callPackage ../source.nix { };
  labctlVersion = callPackage ./version.nix { };
in
buildGoModule (finalAttrs: {
  pname = "labctl";
  inherit (labctlVersion) version;

  # Built from labx's vendored modules: labctl is a Go tool dependency in go.mod.
  inherit (source) src vendorHash overrideModAttrs;

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
    "-X main.commit=${labctlVersion.commit}"
  ]
  ++ lib.optional (labctlVersion.date != null) "-X main.date=${labctlVersion.date}";

  buildPhase = ''
    runHook preBuild
    go build -p "$NIX_BUILD_CORES" -ldflags="''${ldflags[*]}" -o "$GOPATH/bin/labctl" github.com/iximiuz/labctl
    runHook postBuild
  '';

  doCheck = false;

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd labctl \
      --bash <($out/bin/labctl completion bash) \
      --fish <($out/bin/labctl completion fish) \
      --zsh <($out/bin/labctl completion zsh)
  '';

  meta = {
    description = "iximiuz Labs control - start remote microVM playgrounds from the command line";
    homepage = "https://github.com/iximiuz/labctl";
    changelog = lib.optionalString labctlVersion.isRelease "https://github.com/iximiuz/labctl/releases/tag/${labctlVersion.goVersion}";
    license = lib.licenses.asl20;
    mainProgram = "labctl";
  };
})
