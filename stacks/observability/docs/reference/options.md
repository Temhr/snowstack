## services\.observability\.enable



Whether to enable observability stack (Prometheus + Loki + Grafana + Alertmanager + ntfy)\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.access\.expose



Which services to open on access\.interfaces\.



*Type:*
list of (one of “grafana”, “ntfy”, “alertmanager”, “prometheus”, “loki”)



*Default:*

```nix
[
  "grafana"
  "ntfy"
  "prometheus"
]
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.access\.interfaces



Network interfaces on which the services in ` expose ` are reachable\.
Empty means loopback only\. Names must be non-empty; omit interfaces
the machine does not have\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "eno1"
]
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.dataDir



Root directory; each service gets a subdirectory\.



*Type:*
string



*Default:*

```nix
"/data"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.integrations\.cadvisor\.enable



Whether to enable scraping and alerting for cAdvisor container metrics\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.integrations\.cadvisor\.target



host:port of the cAdvisor container metrics metrics endpoint\.



*Type:*
string



*Default:*

```nix
"127.0.0.1:8080"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.integrations\.nvidia\.enable



Whether to enable the NVIDIA Xid log alert (needs the NVIDIA kernel driver)\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.integrations\.postgres\.enable



Whether to enable scraping and alerting for the PostgreSQL exporter\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.integrations\.postgres\.target



host:port of the the PostgreSQL exporter metrics endpoint\.



*Type:*
string



*Default:*

```nix
"127.0.0.1:9187"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.integrations\.traefik\.enable



Whether to enable scraping and alerting for traefik\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.integrations\.traefik\.target



host:port of the traefik metrics endpoint\.



*Type:*
string



*Default:*

```nix
"127.0.0.1:8082"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.listenAddress



Force one bind address for every service\. Null (the default) binds each
service on its own: services in access\.expose listen on 0\.0\.0\.0 when
access\.interfaces is non-empty; everything else listens on loopback\.



*Type:*
null or string



*Default:*

```nix
null
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.loki\.maintenance\.enable



Whether to enable maintenance task logging integration\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.loki\.retention



Loki log retention period (e\.g\. 744h = 31 days)\.



*Type:*
string



*Default:*

```nix
"744h"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.formatMessages



Use ntfy message templating so notifications show alert summary/description instead of raw JSON\. Requires ntfy >= 2\.10\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.ntfyAuth\.enable



Whether to enable ntfy authentication with an Alertmanager writer and a reader account (needs NTFY_\*_PASSWORD in the alertmanager secrets file)\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.ntfyAuth\.environmentFile



File of KEY=VALUE lines read by ntfy-provision (NTFY_ALERTMANAGER_PASSWORD and friends)\.
Defaults to the Alertmanager environment file; both need the same credentials\.



*Type:*
null or absolute path



*Default:*

```nix
config.snow.services.alertmanager.environmentFile
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.ntfyTopic



ntfy topic that alertmanager will publish to\.



*Type:*
string



*Default:*

```nix
"alerts"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.separateCritical



Route severity=critical to a separate ntfy receiver with max priority and a warning tag\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.topics



Extra ntfy topics, published as \<ntfyTopic>-\<name> (e\.g\. alerts-storage)\.
An alert goes to every topic whose matchers it satisfies\. The catch-all
topic still receives everything unless a matching topic sets
alsoCatchAll = false\. The alertmanager and reader ntfy users are granted
access to each topic automatically\.



*Type:*
attribute set of (submodule)



*Default:*

```nix
{ }
```



*Example:*

```nix
{
  storage = {matchers = ["category=~\"storage|backup\""];};
  security = {matchers = ["category=\"security\""]; priority = 4;};
  urgent = {matchers = ["severity=\"critical\""]; priority = 5; alsoCatchAll = false;};
}

```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.topics\.\<name>\.alsoCatchAll



Also deliver to the catch-all topic\. False keeps matching alerts out of it\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.topics\.\<name>\.matchers



Alertmanager matchers; an alert must satisfy all of them\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "severity=\"critical\""
]
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.topics\.\<name>\.priority



ntfy priority for this topic (1 min … 5 max)\. Null leaves ntfy’s default\.



*Type:*
null or integer between 1 and 5 (both inclusive)



*Default:*

```nix
null
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.topics\.\<name>\.tags



ntfy tags (emoji shortcodes) added to messages on this topic\.



*Type:*
list of string



*Default:*

```nix
[ ]
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.notifications\.useNtfy



Wire alertmanager to send alerts to the local ntfy instance via a
webhook receiver\. Set to false to define your own alertmanager
receivers (Slack, PagerDuty, etc\.) instead — see
snow\.services\.alertmanager\.receivers on the host config\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.ntfy\.cachePersist



Persist ntfy message cache to disk (survives restarts)\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.openFirewall



Open each service’s port on every interface (the old behaviour)\.
Prefer access\.interfaces, which scopes the rules to chosen interfaces\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.probes\.gateway



Address (typically the default gateway) to ICMP-probe, or null\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"192.0.2.1"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.probes\.icmpTargets



Addresses to ICMP-probe in addition to the gateway\. This machine’s own publicHost is excluded\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "192.0.2.20"
]
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.probes\.tcpTargets



host:port TCP probe targets for the blackbox exporter\.



*Type:*
list of string



*Default:*

```nix
[ ]
```



*Example:*

```nix
[
  "127.0.0.1:8123"
]
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.prometheus\.maintenance\.enable



Whether to enable maintenance observability integration\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.prometheus\.maintenance\.exporters\.smartctl\.enable



Enable smartctl disk health exporter\.



*Type:*
boolean



*Default:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.prometheus\.maintenance\.exporters\.systemd



Enable systemd unit exporter\.



*Type:*
boolean



*Default:*

```nix
false
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.prometheus\.retention



Prometheus retention time\.



*Type:*
string



*Default:*

```nix
"15d"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.prometheus\.retentionSize



Prometheus size cap; set on laptops\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"8GB"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.prometheus\.scrapeInterval



Prometheus scrape and evaluation interval\.



*Type:*
string



*Default:*

```nix
"30s"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability\.publicHost



Host name or address that links in notifications and the UIs use\.
Set a name here (or a ` domain ` on a service) once a reverse proxy
fronts it\. Null leaves each service’s own fallback\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"192.0.2.10"
```

*Declared by:*
 - [\<nixpkgs/stacks/observability\.nix, via option flake\.nixosModules\.stack--observability>](https://github.com/NixOS/nixpkgs/blob//stacks/observability.nix, via option flake.nixosModules.stack--observability)



## services\.observability-backup\.enable



Whether to enable consistent copies of the observability stack’s state\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/modules/nixos/observability-backup/default\.nix, via option flake\.nixosModules\.systm--observability-backup>](https://github.com/NixOS/nixpkgs/blob//modules/nixos/observability-backup/default.nix, via option flake.nixosModules.systm--observability-backup)



## services\.observability-backup\.dir

Directory the copies are written to\. Include it in your normal backup (backup-home sources)\.



*Type:*
string



*Example:*

```nix
"/data/backup"
```

*Declared by:*
 - [\<nixpkgs/modules/nixos/observability-backup/default\.nix, via option flake\.nixosModules\.systm--observability-backup>](https://github.com/NixOS/nixpkgs/blob//modules/nixos/observability-backup/default.nix, via option flake.nixosModules.systm--observability-backup)



## services\.observability-backup\.plainFiles



Files or directories copied as they are\.



*Type:*
list of string



*Default:*

```nix
[ ]
```

*Declared by:*
 - [\<nixpkgs/modules/nixos/observability-backup/default\.nix, via option flake\.nixosModules\.systm--observability-backup>](https://github.com/NixOS/nixpkgs/blob//modules/nixos/observability-backup/default.nix, via option flake.nixosModules.systm--observability-backup)



## services\.observability-backup\.sqliteFiles



SQLite databases, copied with sqlite3 \.backup\.



*Type:*
list of string



*Default:*

```nix
[ ]
```

*Declared by:*
 - [\<nixpkgs/modules/nixos/observability-backup/default\.nix, via option flake\.nixosModules\.systm--observability-backup>](https://github.com/NixOS/nixpkgs/blob//modules/nixos/observability-backup/default.nix, via option flake.nixosModules.systm--observability-backup)



## services\.observability-maintenance-log\.enable



Whether to enable maintenance task logging helper\.



*Type:*
boolean



*Default:*

```nix
false
```



*Example:*

```nix
true
```

*Declared by:*
 - [\<nixpkgs/modules/nixos/maintenance-log/default\.nix, via option flake\.nixosModules\.systm--observability-maintenance-log>](https://github.com/NixOS/nixpkgs/blob//modules/nixos/maintenance-log/default.nix, via option flake.nixosModules.systm--observability-maintenance-log)



## services\.observability-maintenance-log\.logPath



Path of the maintenance log (JSON lines)\. Must NOT end in \.log or the /var/log/\*\.log pipeline would ingest it twice\.



*Type:*
string



*Default:*

```nix
"/var/log/maintenance.jsonl"
```

*Declared by:*
 - [\<nixpkgs/modules/nixos/maintenance-log/default\.nix, via option flake\.nixosModules\.systm--observability-maintenance-log>](https://github.com/NixOS/nixpkgs/blob//modules/nixos/maintenance-log/default.nix, via option flake.nixosModules.systm--observability-maintenance-log)



## services\.observability-maintenance-log\.lokiJob



Value of the Loki ` job ` label for this log\. Consumers that ship the file must label it with this\. The bundled system-overview dashboard (panels 431 and 432) queries the default value\.



*Type:*
string



*Default:*

```nix
"maintenance-log"
```

*Declared by:*
 - [\<nixpkgs/modules/nixos/maintenance-log/default\.nix, via option flake\.nixosModules\.systm--observability-maintenance-log>](https://github.com/NixOS/nixpkgs/blob//modules/nixos/maintenance-log/default.nix, via option flake.nixosModules.systm--observability-maintenance-log)



## services\.observability-maintenance-log\.textfileDir



node_exporter textfile directory; when set, completion metrics are written there every 5 minutes\.



*Type:*
null or string



*Default:*

```nix
null
```



*Example:*

```nix
"/var/lib/node_exporter"
```

*Declared by:*
 - [\<nixpkgs/modules/nixos/maintenance-log/default\.nix, via option flake\.nixosModules\.systm--observability-maintenance-log>](https://github.com/NixOS/nixpkgs/blob//modules/nixos/maintenance-log/default.nix, via option flake.nixosModules.systm--observability-maintenance-log)


