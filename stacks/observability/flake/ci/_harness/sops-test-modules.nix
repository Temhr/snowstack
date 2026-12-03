# Test-only stand-ins for the consumer's sops wiring (the real ones live in the consumer's repo).
{
  config,
  lib,
  ...
}: let
  am = config.snow.services.alertmanager;
  gf = config.snow.services.grafana;
in {
  options.snow.services.alertmanager.secretsFile = lib.mkOption {type = lib.types.path;};
  options.snow.services.grafana.secretsFile = lib.mkOption {type = lib.types.path;};
  config = lib.mkMerge [
    (lib.mkIf am.enable {
      sops.secrets.ALERTMANAGER_ENV = {
        sopsFile = am.secretsFile;
        format = "dotenv";
        restartUnits = ["alertmanager.service"] ++ lib.optional (config.snow.services.ntfy.auth.enable or false) "ntfy-provision.service";
      };
      snow.services.alertmanager.environmentFile = config.sops.secrets.ALERTMANAGER_ENV.path;
    })
    (lib.mkIf gf.enable {
      sops.secrets = let
        common = {
          sopsFile = gf.secretsFile;
          owner = gf.user;
          group = gf.group;
          restartUnits = ["grafana.service"];
        };
      in {
        GRAFANA_ADMIN_PASSWORD = common;
        GRAFANA_SECRET_KEY = common;
      };
      snow.services.grafana = {
        credentialsFile = lib.mkDefault config.sops.secrets.GRAFANA_ADMIN_PASSWORD.path;
        secretKeyFile = lib.mkDefault config.sops.secrets.GRAFANA_SECRET_KEY.path;
      };
    })
  ];
}
