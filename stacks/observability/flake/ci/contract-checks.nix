{
  self,
  inputs,
  lib,
  ...
}: {
  perSystem = {system, ...}: let
    harness = import ./_harness {inherit inputs self;};
  in {
    checks = lib.optionalAttrs (system == "x86_64-linux") {
      # Importing individual modules on top of the stack must be harmless.
      double-import =
        (harness.mkTestHost {
          modules = [
            harness.minimalStack
            inputs.snowbank.nixosModules.servc--loki
            inputs.snowbank.nixosModules.servc--grafana
            inputs.snowbank.nixosModules.servc--prometheus
          ];
        }).config.system.build.toplevel;
    };
  };
}
