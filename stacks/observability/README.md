# observability

Prometheus, Alertmanager, ntfy, Loki, Alloy and Grafana as **composable NixOS services**, plus one stack module that wires them together: provisioned datasources, scrape jobs, alert routing to push notifications, about 60 alerts with a runbook each, a maintenance log, backups, and health scripts.

This is a **stack** in [snowstack](https://github.com/Temhr/snowstack): the services themselves are ordinary [snowbank](https://github.com/Temhr/snowbank) services (`snow.services.prometheus`, `.loki`, …) that are usable on their own; the stack is what you enable if you want the whole thing with one option, and it carries the monitoring *content* — alert rules, dashboards, runbooks, the maintenance checklist. It grew out of [nixlab](https://github.com/Temhr/nixlab), where it still monitors the author's fleet, and it contains nothing specific to it.

## Quick start

```nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    snowbank = {
      url = "github:Temhr/snowbank/<tag>";                # pin release tags, never branches
      inputs.nixpkgs.follows = "nixpkgs";
    };
    snowstack = {
      url = "github:Temhr/snowstack/<tag>";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.snowbank.follows = "snowbank";               # one snowbank revision in the lock
    };
  };

  outputs = {nixpkgs, snowstack, ...}: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        snowstack.nixosModules.default                    # = stack--observability
        {
          services.observability.enable = true;

          # Secrets are file paths; use sops-nix, agenix or anything that puts a file on disk.
          snow.services.alertmanager.environmentFile = "/run/secrets/alertmanager.env";
          snow.services.grafana.credentialsFile = "/run/secrets/grafana-admin-password";
          snow.services.grafana.secretKeyFile = "/run/secrets/grafana-secret-key";
        }
      ];
    };
  };
}
```

That is a complete, working stack. Nothing leaves loopback until you ask (see [Exposure](#exposure)); a complete example is in [`examples/minimal`](examples/minimal/flake.nix). Without the Grafana secret files it still works but warns that Grafana is using its built-in secret key.

## What you get

| | |
|---|---|
| **Metrics** | Prometheus scraping itself, node_exporter, the other stack services and anything you add; optional smartctl, blackbox (HTTP, ICMP, TCP, TLS, DNS) and systemd exporters |
| **Logs** | Alloy ships the journal, `/var/log/*.log` and the maintenance log to Loki |
| **Dashboards** | Grafana with Prometheus, Loki and Alertmanager datasources pre-provisioned, a system overview dashboard and an opt-in ZFS dashboard |
| **Alerting** | Alertmanager routing to ntfy topics (priority, tags, per-category topics), inhibition rules, Prometheus alerts plus four Loki-ruler log alerts |
| **Runbooks** | One page per alert in [`docs/runbooks`](docs/runbooks/), linked from the notification; CI refuses an alert without one |
| **Maintenance log** | A `maintenance-log` command that records manual maintenance as JSON lines, ships it to Loki (kept two years) and exports "last completed" metrics |
| **Backups** | A nightly consistent copy of Grafana's and ntfy's databases, Alertmanager's state and the maintenance log |
| **Self-healing** | Quarantine of a corrupt WAL for Prometheus and Loki, a guard for a Prometheus TSDB whose clock went wrong, services ordered after time sync |

Default ports: Prometheus 9090, Alertmanager 9093, Grafana 3101, Loki 3100 (gRPC 9096, loopback), ntfy 2586, Alloy 12345 (loopback), node 9100, smartctl 9633, blackbox 9115.

## Where the code lives

| What | Where |
|---|---|
| The services (units, users, hardening, options) | **snowbank** `services/<name>/`, modules `servc--<name>`, options `snow.services.<name>` |
| The wiring: datasources, scrape jobs, routing, exposure, the `services.observability.*` option surface | this stack: `stacks/observability/stacks/observability.nix` (module `stack--observability`) |
| Alert rules, the maintenance exporters, the maintenance checklist | this stack: `maintenance/alerts.nix`, `maintenance/exporters.nix`, `maintenance/checklist.nix`; fed to the services through `snow.services.prometheus.ruleGroups`, ordinary NixOS options, and `snow.services.maintenance-log.checklist` |
| Dashboards | the Grafana service ships a base dashboard and opt-in ones by name (`extraDashboards`) |
| Runbooks, architecture, operations docs, the options reference | `docs/` |
| Tests and goldens | `flake/ci/` (`_harness`, `_golden`, `_tests`) |
| Scripts | `bin/` (`mon-check`, `mon-snapshot`, `mon-unitdiff`) exported as flake apps |

A bug in how Prometheus is *run* is fixed in snowbank; a wrong alert, a missing scrape job or a bad dashboard is fixed here.

## Modules

Importing a module starts nothing; each one has an `enable`. The services can be imported alone, together, or through the stack, in any combination.

| Module | From | Purpose | Options under |
|---|---|---|---|
| `snowstack.nixosModules.default` (= `stack--observability`) | snowstack | the whole stack, wired together | `services.observability` |
| `snowbank.nixosModules.servc--prometheus` | snowbank | metrics, rules, exporters | `snow.services.prometheus` |
| `servc--alertmanager` | snowbank | routing, inhibition, receivers | `snow.services.alertmanager` |
| `servc--ntfy` | snowbank | push notification server | `snow.services.ntfy` |
| `servc--loki` | snowbank | log store and LogQL ruler | `snow.services.loki` |
| `servc--alloy` | snowbank | log shipper | `snow.services.alloy` |
| `servc--grafana` | snowbank | dashboards | `snow.services.grafana` |
| `servc--host-exporters` | snowbank | node and smartctl exporters | `snow.services.host-exporters` |
| `servc--maintenance-log` | snowbank | maintenance log and its metrics | `snow.services.maintenance-log` |
| `servc--state-backup` | snowbank | state backups (this stack runs it as the unit `observability-backup`) | `snow.services.state-backup` |

Secrets wiring (sops-nix or otherwise) is the **consumer's** job: the services take file paths. The test harness has stand-in modules for it.

The full option list, with defaults and descriptions, for the stack's own options is generated from the code: [`docs/reference/options.md`](docs/reference/options.md); the services' options are in their snowbank modules.

## Configuring the stack

The stack exposes a small, deliberate surface; each service's own options stay available for anything else.

```nix
services.observability = {
  enable = true;

  # Reachability: see "Exposure" below
  access.interfaces = [ "eno1" ];
  access.expose = [ "grafana" "ntfy" "prometheus" ];     # the default

  # Links in notifications and UIs, and what to probe
  publicHost = "192.0.2.10";
  probes.gateway = "192.0.2.1";
  probes.icmpTargets = [ "192.0.2.20" ];
  probes.tcpTargets = [ "127.0.0.1:8123" ];

  dataDir = "/data";                                      # each service gets a subdirectory

  prometheus = {
    maintenance.enable = true;                            # full alert set, smartctl/blackbox exporters
    scrapeInterval = "60s"; retention = "7d"; retentionSize = "4GB";
  };
  loki = { retention = "168h"; maintenance.enable = true; };

  notifications = {
    ntfyAuth.enable = true;                               # alertmanager (write) and reader (read) users
    topics.storage.matchers = [ ''category=~"storage|backup"'' ];   # also published to <topic>-storage
  };

  integrations.traefik.enable = true;                     # extra scrape job + matching alerts
};

snow.services.prometheus.maintenance.expectedMounts = [ "/data" ];     # alert if a mount is missing
snow.services.grafana.extraDashboards = [ "zfs-monitoring" ];
```

Tunables the stack sets are overridable either through `services.observability.*` or directly on the service (`snow.services.loki.*`). Wiring (datasources, scrape jobs, receivers) is additive: extend it with the services' `extraScrapeConfigs`, `receivers` and friends instead of replacing it.

## Exposure

Everything binds to loopback. A service leaves loopback only if it is listed in `access.expose` **and** an interface is named in `access.interfaces`; the firewall is then opened for those ports on those interfaces only. `openFirewall` (all interfaces) exists for services you want reachable everywhere.

> **Security note.** Prometheus, Loki and Alertmanager have **no authentication** here. Grafana has a login. ntfy is open to anyone who can reach it unless you set `notifications.ntfyAuth.enable = true`. Expose only on interfaces you trust, or put them behind an authenticating reverse proxy.

## Host prerequisites

Documented rather than enforced:

- the state root (`dataDir`, default `/data`) is mounted before the stack starts; the permission fixers wait for the mount
- `time-sync.target` really means the clock is set (Prometheus refuses samples from a clock that jumps); a laptop that may boot offline should not block on it
- journald, for log shipping
- nginx only if a service sets `domain`; a firewall only if you use `access.interfaces` or `openFirewall`
- SMART monitoring needs real disks and the exporter's access to them; ZFS member alerts need the textfile metrics described in [`docs/operations/zfs-metrics.md`](docs/operations/zfs-metrics.md)

## Secrets

No module references a secret manager. They take **file paths**: `snow.services.alertmanager.environmentFile` (KEY=VALUE, referenced as `$KEY` in receivers, so nothing enters the Nix store), `snow.services.grafana.credentialsFile` and `snow.services.grafana.secretKeyFile`, and, when ntfy auth is enabled, the matching password variables in the Alertmanager environment file. How the files get there (sops-nix, agenix, a manual `install`) is the consumer's business; see the example consumer.

## Alerts

About 60 Prometheus alerts, grouped by the sections of a maintenance checklist (hardware, storage, OS, backups, network and security, services, containers, probes, observability self-health, SMART, filesystem, ZFS, battery), each labelled with `severity`, `category` and a runbook link; four more are Loki-ruler log alerts. Alerts that depend on an optional exporter are gated on it, so enabling a feature never creates an alert that cannot fire.

Browse them in [`docs/architecture/`](docs/architecture/) and their runbooks in [`docs/runbooks/`](docs/runbooks/). The rules are in [`maintenance/alerts.nix`](maintenance/alerts.nix).

## Operating it

Helper scripts ship as flake outputs and bring their own tools:

```bash
nix run github:Temhr/snowstack/<tag>#mon-check                    # units, endpoints, scrape targets, rules, Alertmanager link, Loki
nix run github:Temhr/snowstack/<tag>#mon-check -- --fire-test    # end to end: alert → Alertmanager → ntfy
nix run github:Temhr/snowstack/<tag>#mon-snapshot -- /tmp/before  # generated configs and units, for before/after diffs
sudo maintenance-log --section II.4 --task "Applied updates" --status completed
```
`--fire-test` needs `MON_NTFY_AUTH=reader:<password>` when ntfy auth is on. More in [`docs/operations/`](docs/operations/): backup and restore, monitoring the monitor, upgrading.

## Testing

`nix flake check` builds and validates, on three fake machines (stable nixpkgs with sops-style secrets wired, unstable, and a consumer with no secrets manager at all):

- rendered Prometheus, Alertmanager, Loki and Alloy configuration (`promtool`, `amtool`, `loki -verify-config`, `alloy fmt`)
- every alert rule, rule unit tests, and runbook coverage for both Prometheus and Loki alerts
- dashboards (uids, thresholds, units), the helper scripts (shellcheck), pinned port defaults
- contract tests: importing modules twice is harmless, the side effects of setting `domain` are unchanged, the generated options reference and the docs links are current, no consumer names appear

`nix build .#vm-smoke` boots a NixOS VM with the full stack and checks every endpoint and that no scrape target is down (needs KVM). `nix build .#packages.x86_64-linux.fingerprint` renders every config and unit to a normalised dump, so a refactor can be proven not to have changed anything. Details: [`docs/development/testing.md`](docs/development/testing.md).

## Stability and versioning

Pre-1.0: a minor release may break. The public interface is the stack's module name and documented options, persistent state paths, service identities (units, users, uids) and the secret-file interface; see [`docs/architecture/public-api.md`](docs/architecture/public-api.md). The stack is released as part of snowstack (`vX.Y.Z` tags); each release has a `## X.Y.Z` section in [`CHANGELOG.md`](CHANGELOG.md). Tags beginning `observability-v…` are the history of the repository this stack grew from.

Supported: `x86_64-linux`, tested against `nixos-26.05` and `nixos-unstable`.

## Contributing

- Write the test first: a failing check, then the change.
- A new alert needs a runbook (`docs/runbooks/<Alert>.md`, from `_template.md`), a rule test, and the right `requires` gate if it depends on an optional exporter.
- Decide where the change belongs (see [Where the code lives](#where-the-code-lives)): service behaviour goes to snowbank, content and wiring stay here.
- New files must be `git add`ed before `nix` can see them; run `nix fmt` and `nix flake check` before you push.
- Anything specific to one deployment (host names, addresses, hardware you alone have) belongs in the consumer's adapter, not here. A CI check fails if consumer names creep in.
- If you change an option, regenerate [`docs/reference/options.md`](docs/reference/options.md) (a check enforces it) and add a CHANGELOG entry.

Extending the stack (scrape targets, probes, dashboards, receivers, alerts): [`docs/development/extending.md`](docs/development/extending.md).

## Documentation

[`docs/README.md`](docs/README.md) is the index. In short: [architecture and public API](docs/architecture/), [options reference](docs/reference/options.md), [operations](docs/operations/), [runbooks](docs/runbooks/), [development](docs/development/).
