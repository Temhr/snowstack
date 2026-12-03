# Re-exports lib values that moved to snowbank, under their old names (the stack's CI uses them).
{inputs, ...}: {
  flake.lib.alloyRendered = inputs.snowbank.lib.snow.alloyRendered;
  flake.lib.lokiRendered = inputs.snowbank.lib.snow.lokiRendered;
  flake.lib.grafanaDashboards = inputs.snowbank.lib.snow.grafanaDashboards;
  flake.lib.prometheusRendered = inputs.snowbank.lib.snow.prometheusRendered;
  flake.lib.prometheusMaintenanceAlerts = import ../maintenance/alerts.nix;
  flake.lib.maintenanceLoggerScript = inputs.snowbank.lib.snow.maintenanceLoggerScript;
}
