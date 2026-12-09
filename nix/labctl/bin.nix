{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
}:

let
  sources = lib.importJSON ./bin-sources.json;
  platform =
    sources.platforms.${stdenvNoCC.hostPlatform.system}
      or (throw "labctl-bin: unsupported system ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "labctl-bin";
  inherit (sources) version;

  src = fetchurl {
    inherit (platform) url hash;
  };

  sourceRoot = ".";

  nativeBuildInputs = [ installShellFiles ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 labctl $out/bin/labctl
    runHook postInstall
  '';

  postInstall = lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
    installShellCompletion --cmd labctl \
      --bash <($out/bin/labctl completion bash) \
      --fish <($out/bin/labctl completion fish) \
      --zsh <($out/bin/labctl completion zsh)
  '';

  meta = {
    description = "iximiuz Labs control - start remote microVM playgrounds from the command line (prebuilt binary)";
    homepage = "https://github.com/iximiuz/labctl";
    changelog = "https://github.com/iximiuz/labctl/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources.platforms;
    mainProgram = "labctl";
  };
})
