# snowstack

**Stacks**: compositions of [snowbank](https://github.com/Temhr/snowbank) services that are wired together behind one option surface and one switch. A service answers *"how do I run Prometheus?"*; a stack answers *"how do I run **monitoring**?"* — which services, how they connect, which alerts, dashboards and runbooks ship with them. Built with **flake-parts**; every file registers its own output.

```
   nixlab  ───pins───►  snowstack  ───pins───►  snowbank  ───pins───►  nixpkgs
  (a fleet)              (stacks)            (services + helpers)
```

[snowbank](https://github.com/Temhr/snowbank) holds the services; [nixlab](https://github.com/Temhr/nixlab) is the fleet that consumes both. snowstack depends on snowbank and nixpkgs, never on a fleet.

| Stack | Folder | What it composes |
|---|---|---|
| **observability** | [`stacks/observability/`](stacks/observability/) | Prometheus, Alertmanager, ntfy, Loki, Alloy, Grafana, host exporters, a maintenance log and state backups; ~60 alerts with runbooks, dashboards, health scripts |

---

**Table of Contents**
- [What Makes Something a Stack](#what-makes-something-a-stack)
- [Repository Layout](#repository-layout)
- [Outputs](#outputs)
- [Using a Stack](#using-a-stack)
- [Adding a Stack](#adding-a-stack)
- [Testing & CI](#testing--ci)
- [Releasing & Versioning](#releasing--versioning)
- [Known Exceptions & Roadmap](#known-exceptions--roadmap)

---

## What Makes Something a Stack

A directory belongs in `stacks/` only if **all** of these hold:

1. **It composes services.** It imports two or more snowbank services (`inputs.snowbank.nixosModules.servc--<name>`) and sets *their* options so they work together. A single service with options belongs in snowbank.
2. **One public surface.** It registers `nixosModules.stack--<id>` and exposes its settings under one aggregator option, `services.<id>.*`, with one `enable`. Importing the module starts nothing.
3. **Tunables are defaults, wiring is plain.** Values a consumer may change are set with `lib.mkDefault`; the connections (datasources, scrape jobs, receivers) are plain, additive assignments. A stack never uses `mkForce` and never writes port numbers: it reads the services' resolved values.
4. **No service logic.** Units, users and hardening belong to the services. A stack may carry **domain content** that makes the stack meaningful — alert rules, dashboards, runbooks, a maintenance checklist — and feeds it to services through their options (`ruleGroups`, `checklist`, …).
5. **No consumer, no secrets manager.** The word `nixlab` (or any fleet name) never appears. Secrets are file paths in the services' options; no module references sops-nix or agenix. (The test harness has stand-ins.)
6. **Stacks do not import each other.** Cross-stack needs go through a service's public options.
7. **Fleet facts arrive through an adapter** written by the consumer (host addresses, which services exist, encrypted files) — never read from here.

A CI-style check: `grep -rniE 'nixlab' stacks/` must print nothing outside this README's explanatory text (comments included).

---

## Repository Layout

```
snowstack/
├── flake.nix                   # inputs: nixpkgs, nixpkgs-unstable, flake-parts, import-tree, pre-commit-hooks,
│                               #         sops-nix (test harness only), snowbank (pinned by tag)
├── flake.lock
├── .github/workflows/          # ci, release, update-flake-lock
└── stacks/
    └── observability/          # one folder per stack
        ├── README.md           # what it is, how to use it
        ├── CHANGELOG.md        # one `## X.Y.Z` section per release (no leading v)
        ├── flake/              # flake-parts modules: schema, lib, CI wiring (checks, apps, packages)
        │   └── ci/             # checks, helper scripts as apps, the fingerprint package; _harness, _golden, _tests
        ├── stacks/             # the stack module(s): stack--observability + `default`
        ├── maintenance/        # domain content: alert rules, exporters, the checklist (plain files, not flake modules)
        ├── bin/                # helper scripts (mon-check, mon-snapshot, mon-unitdiff)
        ├── docs/               # architecture, public API, runbooks, operations, development, reference
        └── examples/minimal/   # a complete consumer flake
```

`flake.nix` lists each stack's flake-parts folders explicitly (`import-tree ./stacks/<id>/flake`, `…/stacks`); folders with an `_`-prefixed segment are skipped, which is how tests and private helpers stay out of the outputs. Flakes see only **git-tracked** files.

---

## Outputs

| Output | Meaning |
|---|---|
| `nixosModules.stack--<id>` | the stack (observability: `stack--observability`); `nixosModules.default` is the observability stack for single-stack consumers |
| `lib.observabilityHostChecks` | a CI hook: run the stack's rendered-config checks (`promtool`, `amtool`, rule tests, runbook coverage) against a **consumer's real hosts** |
| `lib.prometheusRendered`, `lokiRendered`, `alloyRendered`, `grafanaDashboards`, `prometheusMaintenanceAlerts`, `maintenanceLoggerScript` | pure values used by the checks; re-exported from snowbank or defined by the stack |
| `packages.fingerprint` | a normalised dump of every rendered config and unit, used to prove a refactor changed nothing |
| `apps.mon-check`, `mon-snapshot`, `mon-unitdiff` | operations scripts that bring their own tools |
| `checks.*` | the stack's tests (see below) |

---

## Using a Stack

```nix
inputs = {
  nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
  snowbank = { url = "github:Temhr/snowbank/<tag>"; inputs.nixpkgs.follows = "nixpkgs"; };
  snowstack = {
    url = "github:Temhr/snowstack/<tag>";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.snowbank.follows = "snowbank";        # one snowbank revision in the lock
  };
};
# a host
modules = [ inputs.snowstack.nixosModules.stack--observability { services.observability.enable = true; } ];
```
Pin **tags**, never branches. See each stack's README for its options and a complete example.

---

## Adding a Stack

1. **Check it is a stack** (the seven rules above). If it is one service, add it to snowbank instead.
2. **Create `stacks/<id>/`** with a `README.md`, a `CHANGELOG.md`, the module under `stacks/<id>/stacks/<id>.nix`, and any domain content in plain files.
3. **Register the module** as `flake.nixosModules.stack--<id>`; import the services it needs from `inputs.snowbank.nixosModules.servc--<name>` (the flake-parts file needs `inputs` in its arguments); expose `options.services.<id>` with `enable` and the few settings a consumer needs.
4. **Wire the services**: tunables `lib.mkDefault`, connections plain. Do not set ports.
5. **Tell the flake**: add `(inputs.import-tree ./stacks/<id>/flake)` and `…/stacks` to `flake.nix`.
6. **Test**: a harness host that enables the stack, a toplevel build, a double-import check, and — for every alert — a runbook.
7. **Prefix its outputs** with the stack id once a second stack exists (`<id>-…` checks and packages) so they never collide.
8. **Changelog, tag, release** as below.

When a second stack appears, add the cross-stack guard rails listed under [Known Exceptions & Roadmap](#known-exceptions--roadmap).

---

## Testing & CI

`nix flake check` runs the checks of every stack. For observability that is: rendered configs validated with the real tools, every alert rule and its unit test, runbook coverage, dashboard lint, shellcheck on the scripts, pinned port defaults, contract tests (double import, option reference and docs links current, `domain` side effects, a no-consumer-names scan), and a golden "domain effects" test. `nix build .#vm-smoke` boots a VM with the full stack (needs KVM; CI runs it). GitHub Actions run `nix flake check`, the example consumer, and a weekly lock-update PR.

```bash
nix flake check                                          # everything
nix build .#packages.x86_64-linux.fingerprint -o /tmp/fp # normalised dump of rendered output; compare before/after a refactor
nix flake check --override-input snowbank path:../snowbank   # against a local, uncommitted snowbank
```

The generated options reference (`stacks/<id>/docs/reference/options.md`) is a check: when an option changes, regenerate it (`nix build .#options-doc --no-link --print-out-paths`, then copy the file's contents over the document).

---

## Releasing & Versioning

- Semantic version tags on `main`: `vMAJOR.MINOR.PATCH`, one number for the whole repository. Add a `## MAJOR.MINOR.PATCH` section (no leading `v`) to the changed stack's `CHANGELOG.md` before tagging: the release workflow reads it.
- Pre-1.0: a minor release may break. The public interface of a stack is its module names, the documented `services.<id>` options, persistent state paths and service identities.
- Order across the repositories: **snowbank first** (tag it), then snowstack (bump its snowbank pin, `nix flake lock` *without* `--override-input`, check, tag), then the fleet.
- Never move or reuse a tag. Tags beginning `observability-v…` are the imported history of the repository this one grew from; they are not releases of snowstack.

---

## Known Exceptions & Roadmap

- **Domain content in the stack.** The observability stack carries the maintenance alert rules and exporters (`maintenance/`) and wires them into Prometheus through `snow.services.prometheus.ruleGroups` and ordinary NixOS options. That is deliberate (it is what makes the stack a *monitoring* stack) and the reason rule 4 allows domain content.
- **Test stand-ins for secrets.** The harness contains minimal sops-style modules so the stack can be tested with secrets wired; consumers provide their own.
- **Not yet built (add when a second stack or consumer needs it):** claims across stacks (unique ports/paths/topic names with errors naming both owners), a coexistence matrix (every pair of stacks built in both import orders), shared dev-tooling imported from snowbank, a multi-tenant ntfy so several stacks can share one server, and a stack constructor (`mkStack`) that generates the enable option, the aggregator namespace and the claims.
