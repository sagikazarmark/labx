# labctl version as required in go.mod: either a release tag (v0.1.121)
# or a pseudo-version pointing to a commit (v0.1.122-0.20261201120000-abcdef123456).
{ lib }:

let
  module = "github.com/iximiuz/labctl";

  requirements = lib.filter (m: m != null) (
    map (builtins.match "[[:space:]]*(require[[:space:]]+)?${lib.escapeRegex module}[[:space:]]+(v[^[:space:]]+).*") (
      lib.splitString "\n" (builtins.readFile ../../go.mod)
    )
  );

  goVersion =
    if requirements == [ ] then
      throw "${module} is not required in go.mod"
    else
      lib.elemAt (lib.head requirements) 1;

  pseudo = builtins.match "v.*[-.]([0-9]{4})([0-9]{2})([0-9]{2})([0-9]{2})([0-9]{2})([0-9]{2})-([0-9a-f]{12})" goVersion;
  part = lib.elemAt pseudo;
in
{
  inherit goVersion;

  version = lib.removePrefix "v" goVersion;

  isRelease = pseudo == null;

  # Tag for releases, abbreviated commit hash for pseudo-versions.
  commit = if pseudo == null then goVersion else part 6;

  # Commit time for pseudo-versions, unknown for releases.
  date =
    if pseudo == null then null else "${part 0}-${part 1}-${part 2}T${part 3}:${part 4}:${part 5}Z";
}
