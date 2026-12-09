{
  lib,
  callPackage,
  buildGoModule,
  installShellFiles,
  makeBinaryWrapper,
  stdenv,
  labctl,
  version ? "dev",
}:

let
  source = callPackage ./source.nix { };
in
buildGoModule {
  pname = "labx";
  inherit version;

  inherit (source) src vendorHash overrideModAttrs;

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${version}"
  ];

  # Integration tests shell out to labctl and require network access.
  checkFlags = [ "-short" ];

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
  ];

  # labx shells out to labctl at runtime. Append it to PATH so a labctl
  # already installed by the user takes precedence.
  postInstall = ''
    wrapProgram $out/bin/labx --suffix PATH : ${lib.makeBinPath [ labctl ]}
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd labx \
      --bash <($out/bin/labx completion bash) \
      --fish <($out/bin/labx completion fish) \
      --zsh <($out/bin/labx completion zsh)
  '';

  meta = {
    description = "Opinionated tools for iximiuz Labs content";
    homepage = "https://github.com/sagikazarmark/labx";
    mainProgram = "labx";
  };
}
