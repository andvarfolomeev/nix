# upstream pnpm-deps hash is computed on Linux; on darwin take it from "got:"
inputs: final: prev:
let
  system = final.stdenv.hostPlatform.system;
  upstream = inputs.hermes-agent.packages.${system}.default;
  hermesPkgs = inputs.hermes-agent.inputs.nixpkgs.legacyPackages.${system};
  darwinPnpmDepsHash = "sha256-JjhpuDOffY/o5e2OHZ+xDc+7iraatFwXgu2VTdT/rFw=";
in
{
  hermes-agent =
    if final.stdenv.hostPlatform.isDarwin then
      upstream.override (old: {
        callPackage =
          fn: args:
          old.callPackage fn (
            args
            // final.lib.optionalAttrs (baseNameOf (toString fn) == "lib.nix") {
              fetchPnpmDeps = a: hermesPkgs.fetchPnpmDeps (a // { hash = darwinPnpmDepsHash; });
            }
          );
      })
    else
      upstream;
}
