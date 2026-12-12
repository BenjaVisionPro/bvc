# BVC — BenjaVision Catalyst

BVC is the command line installation and project tool for developers building
Catalyst applications. It takes you from a project directory to a running local
GT/Pharo DevKit, and provides separate commands for configured GemStone
deployments. Use it when you want a repeatable entry point for setting up,
building, and running Catalyst while keeping your project's configuration in
your own repository.

## Features

- Bootstrap Catalyst tooling with a configurable installation prefix.
- Initialise projects from templates without replacing existing project files.
- Build and run a local DevKit; reuse an application that is already running.
- Install, start, list, stop, and deliberately delete GemStone deployments.
- Configure project sets, startup scripts, and environment defaults per project.
- Detect concurrent operations and retain interrupted setup for a retry.

BVC assembles the components selected by your configuration. It does not make
an unfinished component production-ready or automatically build every C++,
Unreal, or Swift integration. Some bundled loader paths still need
machine-specific configuration, as described below.

## Install

Install in the default location (`/opt`):

```sh
curl -fsSL https://raw.githubusercontent.com/BenjaVisionPro/bvc/refs/heads/main/bin/install.sh | bash -s
```

Or choose an installation prefix:

```sh
curl -fsSL https://raw.githubusercontent.com/BenjaVisionPro/bvc/refs/heads/main/bin/install.sh | bash -s -- --prefix "$HOME/catalyst"
```

The supported hosts are macOS and Linux, including WSL. Initial setup needs Git,
curl, unzip, and GitHub SSH access for the bundled project repositories. GsDevKit
is installed under `${STONES_HOME:-/opt/GsDevKit}` when needed; its host setup may
require sudo. BVC establishes the tooling environment for its child commands,
so a successful bootstrap continues without opening another shell.

## Quick start

```sh
bvc init MyGame
cd MyGame
bvc run
```

This initializes the project and builds and launches the GT/Pharo DevKit/app
without installing or starting a GemStone deployment. Existing installations
are reused. Run commands from the project directory. Use `bvc build` when you
also want to install/start the configured GemStone deployment; individual
components still need their own GemStone qualification.

## Commands

| Command | Behavior |
| --- | --- |
| `bvc init [directory]` | Initialize the current directory, or create and initialize the supplied directory. |
| `bvc build [--with-seaside]` | Build the DevKit/app and install the configured GemStone deployment if needed, then run both. |
| `bvc run` | Build the DevKit/app if missing, then launch it. Does not install or start a GemStone deployment. |
| `bvc start <deployment> [--with-seaside]` | Install a GemStone deployment if missing, then start it. |
| `bvc stop <deployment>` | Stop the GemStone deployment and its netldi. Does not stop the DevKit/app. |
| `bvc list` | List registered GemStone deployments and process state. |
| `bvc delete <deployment>` | Delete a GemStone deployment and its data, with confirmation. |

Use `bvc <command> --help` for options.

### Initialize a project

```sh
bvc init                        # Current directory
bvc init MyGame                 # New or existing directory
bvc init MyGame --template=default
```

Initialization copies the template configuration and root files, including
`.gitignore`, without replacing existing project files. Running it again on an
initialized directory succeeds without changing the configuration. The directory
name supplies the initial application name.

### Build and run

```sh
bvc build                       # GemStone plus DevKit/app
bvc run                         # DevKit/app only
```

`build` uses `GEMSTONE_STONE_NAME` from configuration (default: `bvc_dev`). Give
each project its own deployment name when working on multiple projects. It uses
the same installation and startup routines as `start` and `run`.

`run` may install GsDevKit tooling to fetch project dependencies during the first
build, but it never creates or starts a GemStone deployment. Once the app is
built, running it does not require a GemStone installation.

An app already launched by BVC is reused. Launch output is retained in
`${GT_INSTALL_DIR}/bvc.log`. Quit the app through its own UI; source management
also belongs inside the DevKit.

### GemStone deployments

```sh
bvc start mygame-production
bvc list
bvc stop mygame-production
bvc delete mygame-production
```

These commands operate on the current machine, including when invoked on a
production machine. Starting an existing deployment preserves its data. Repeated
start/stop commands reuse completed installation steps.

New GemStone deployments use the `default_rowan3` template. The Rowan installer
loads the developer tools, then Catalyst Foundation, Simulator Core, Runtime,
Users and Process through
their Rowan specifications. Project-specific hooks in
`config/gemstone/installers/dev_tools.install` and `projects.install` can override
the bundled recipes. The Runtime recipe expects its prerequisites to be
provisioned separately.

For the temporary Seaside/GT GemStone DevKit path:

```sh
bvc start foundation-dev --with-seaside
# Or build and run the Pharo/GT app as well:
bvc build --with-seaside
```

This creates a `default_seaside` stone, installs Seaside and GT GemStone support,
then uses Metacello to load Magritte and Foundation's `foundation-portable` group.
The group contains the shared model and configuration packages, excluding GT UI
and the mixed UI examples package. The temporary recipe then loads Runtime,
Simulator, Inventory Core and the `Core` Metacello group of
`BaselineOfCatalystArchitect`. Architect uses the installed Tonel reader and
the local `catalyst-architect/src` project checkout. The default deployment
path continues to use Rowan.

The portable recipe bootstraps a pinned GemStone Tonel reader and declares a
pinned GemStone Magritte dependency in Foundation's baseline. It checks identity,
description discovery, invalid-value rejection, configuration serialization and
persistence after reconnecting. A successful load writes
`stones/<deployment>/portable-foundation-validation.ston`.
Simulator's source-definition comparison, graph movement and checkpoint
continuation checks write `stones/<deployment>/portable-simulator-validation.ston`.
Set `BVC_SIMULATOR_SOURCE` or `BVC_SIMULATOR_REPORT` to override those defaults.
Set `BVC_ARCHITECT_REPOSITORY` to override the local Architect Tonel repository.
Simulator tests are optional and are not loaded by either GemStone installer.
The recorded [GemStone 3.7.5 validation](docs/validation/seaside-foundation-2026-10-27.json)
also includes the CLI and GT regression results. It qualifies portable loading;
the upstream Tonel port's optional Cypress writer and GemStone source export
remain outside this qualification.

This is a temporary compatibility path. The recipe bridges the pinned Tonel
port's repository naming and Gofer directory-reader conventions. Foundation
selects Magritte's model packages directly to avoid the historical Magritte3
baseline's Seaside31 dependency. Retries reload the local Foundation source
instead of trusting Tonel's fabricated package version names.

Project hooks at `config/gemstone/installers/seaside_dev_tools.install` and
`seaside_projects.install` can override the bundled recipes. The project loader
uses `config/gemstone/load-portable-foundation.topaz`; set
`BVC_FOUNDATION_REPOSITORY` to select a different local Metacello repository.
The default is the cloned `git_root/projects/CatalystFoundation/src` repository.

The option selects installation only. Starting an already completed stone
preserves its type and data. Resume an incomplete Seaside installation with
`--with-seaside`; bvc refuses to resume it through the Rowan installer, or vice
versa. Existing stones are never converted automatically.

To add portable Runtime to an existing Seaside DevKit stone, use the incremental
helper from the same project directory:

```sh
bvcLoadRuntime.sh foundation-dev
```

It loads the production manifest corresponding to the `runtime` group from the
local CatalystRuntime checkout: five common packages and the two GemStone backend
packages. One atomic common-code batch is followed by the native adapters so
extension overrides remain installed. Both phases reuse provisioned dependencies,
avoiding an upstream GLASS/Announcements reload. Runtime tests, examples, UI and
Pharo implementations are excluded. `BVC_RUNTIME_REPOSITORY` can select another
verified local `tonel://` checkout. The helper preserves the stone and checks
that the Foundation probe survives, the GemStone platform is selected, native
queue delivery and configuration snapshots survive reconnecting, and only the
seven production packages are loaded. Its result is written to
`stones/<deployment>/portable-runtime-validation.ston`. These checks qualify
loading, queue persistence and configuration behavior. Native lifecycle checks
are recorded separately below. Existing explicitly loaded native test packages
are preserved and excluded from the production package count.

The [GemStone 3.7.5 validation](docs/validation/portable-runtime-2026-10-27.json)
records successful loading and repeat loading in the existing Foundation stone.
Runtime argument names and configuration snapshot copying were corrected through
the live GT image. The helper requests each package's exact source fingerprint
so Gofer cannot choose an older cached checksum version. The record also retains
the initial failure and recovery details.

Registered native Runtime hosts can be operated through the internal launcher:

```sh
bvcWorkerGem.sh start runtime-dev my-worker
bvcWorkerGem.sh status runtime-dev my-worker
bvcWorkerGem.sh restart runtime-dev my-worker
bvcWorkerGem.sh stop runtime-dev my-worker
```

Register and commit the host configuration in GemStone first. The launcher
supports `CRGemStoneWorkerHost` (persistent RcQueue) and
`CRGemStoneLocalWorkerHost` (Gem-local execution). It waits for service readiness,
reuses a live worker, and confirms Runtime cleanup plus process exit on stop.
Launch tokens and process command identity prevent stale PID/readiness files from
identifying a different process. Unexpected exit, unknown state or pending cleanup requires
inspection; the script does not force-kill the Gem.

The public interface now manages the whole named Runtime:

```sh
bvc runtime configure development ./runtime.ston
bvc runtime start development
bvc runtime status development
bvc runtime restart development
bvc runtime stop development
bvc runtime remove development
```

Start also accepts a configuration file. Configure leaves a stopped Runtime
stopped; start/restart use its accepted configuration without incrementing the
version. Runtime creates native hosts through the common planner and observes
service publication across Gems. Commands return JSON. See
[Runtime management](docs/runtime.md) for command semantics, native control
delivery, failure handling and integration qualification.

To load portable Connect into the same stone after Runtime:

```sh
bvcLoadConnect.sh runtime-dev
```

`BVC_CONNECT_REPOSITORY` selects a verified local `tonel://` checkout. The helper
loads Core and the Gem-local defaults, then checks service installation, startup
and cleanup through Runtime. It opens no sockets and excludes GT/UI packages.
The [native lifecycle record](docs/validation/runtime-lifecycle-2026-10-27.json)
contains the native SUnit/examples, source verification and load results.

For native inspection and development, attach linked Topaz to an existing stone:

```sh
bvc topaz foundation-dev
bvc topaz foundation-dev --script /absolute/path/check.topaz
```

Run from the deployment's project directory. `BVC_TOPAZ_LOGIN` selects an
alternative login file; the default is the DevKit DataCurator login script.
Interactive mode retains debugger stacks. Batch mode prints failures and exits
nonzero, and neither mode commits automatically or changes stone lifecycle.
The [gemstone-topaz agent skill](skills/gemstone-topaz/SKILL.md) documents native
development, debugging and source-authority boundaries. Install it into the
agent's skills directory to make it discoverable across chats.

Deletion requires typing the deployment name. For an intentional unattended
deletion, use `bvc delete <deployment> --force`.

### Interrupted operations

New DevKit builds are assembled in a temporary directory and published only after
all startup scripts succeed. Failed builds can be retried. An existing incomplete
DevKit directory is preserved: move it aside before retrying so any live work is
not overwritten.

A failed GemStone installation is marked incomplete. Rerunning
`bvc start <deployment>` or `bvc build` resumes configuration and package loading from the last completed step, preserving the stone and its data. The
failed step is retried, so custom installer hooks must support being rerun.
For Seaside installations, repeat `--with-seaside`. Completed Seaside and GT
bootstrap steps are recorded separately so a failed Foundation load does not
repeat them. The GT release package is staged privately before being published.
Older empty markers on existing Rowan stones resume configuration and loading.
Incomplete stone creation and unsupported installation markers require
inspection before resuming; they are never silently recreated or treated as ready.

Concurrent operations on the same installation are rejected with a lock path.
Normal exits release the lock. After a hard kill, inspect its `pid` file and
remove the lock directory only after confirming the owning process has exited.

## Configuration

Configuration precedence, highest first:

1. Environment variables.
2. Project configuration: `${BVC_CONF_DIR:-config}/bvc/bvc_defaults`.
3. Bundled toolkit defaults: `<toolkit>/config/bvc/bvc_defaults`.
4. Safety defaults in `bin/private/shFunctions`.

For example, in a project's `bvc_defaults`:

```sh
: "${BVC_PROJECT_NAME:=MyGame}"
: "${GEMSTONE_STONE_NAME:=mygame-production}"
```

Set `BVC_CONF_DIR` before invoking BVC to use another project configuration
directory. Relative paths resolve from the project directory; the bundled
configuration always stays relative to the installed toolkit.

Project-specific project sets, GemStone installers, and GT startup scripts can
replace their bundled equivalents. The bundled GT loader currently includes
local SpartaSkia/Bloc checkout paths and a local Font Awesome metadata path;
provide a project loader at `config/gt/startup_scripts/loadProjects.st` or adjust
those dependencies for the build machine. Runtime downloads and repository
branches are not yet locked to reproducible revisions.

The bundled project set checks out `BenjaVision-Catalyst/catalyst-users` under
`catalyst-users`. After Runtime and the project-local Connect, GT loads the
`CatalystUsers` baseline's `tests` and `tests-connect` groups, including the Users
service, portable examples and Connect integration. Connect must be registered
first so Users reuses that checkout instead of downloading a second GitHub copy.
The GemStone Rowan
installer loads the production `CatalystUsers.ston` specification from that same
checkout. Project-specific project sets or loader overrides must include Users
explicitly if they replace these bundled files.

The project set also checks out `BenjaVision-Catalyst/catalyst-simulator` under
`catalyst-simulator`. GT loads baseline `CatalystSimulator`, group `Tests`, before
Runtime; this includes Core and both portable conformance suites. The Rowan
installer loads `rowan/specs/CatalystSimulatorCore.ston` with alias
`catalyst-simulator` after Foundation. The temporary Seaside installer likewise
loads Core after Foundation, with a local graph/checkpoint smoke check. Full
GT/GemStone conformance and fresh-build qualification remain separate steps.
Existing project-specific project sets and startup/installer overrides must be
updated explicitly; bundled changes do not replace them or reload completed
deployments. Use the updated toolkit checkout when rebuilding.

The bundled project set uses `catalyst-groups` as the checkout directory for
`BenjaVision-Catalyst/catalyst-groups`. The GT loader loads the `CatalystGroups`
baseline's `Development` group after Runtime and Process, including the Groups
core, local Runtime integration, inspector views, tests and examples. Groups is not added to the
GemStone installer. Existing project-specific project sets or startup scripts
must include the equivalent entries if they replace the bundled configuration.

Before replacing a development image, recover its pending source edits through
GT into an independent clean checkout, verify the export against the live image,
then test, commit and push. Keep the current image open until recovery is verified;
updating a project set does not preserve unsaved image source by itself.

## Previous command names

`bvc init <directory>` replaces `bvc create <directory>`. `bvc run` replaces
`bvc devkit`. Dependency fetching remains automatic; the existing
`bin/bvcPullProjects.sh` and `bin/bvcLaunchJadeiteForPharo.sh` helpers remain
available for direct use, outside the small public command set.

## Development checks

```sh
python3 -m unittest discover -s tests -v
```

These tests use temporary directories and stub external downloads, GT, and
GemStone commands. They exercise command boundaries, reruns, configuration,
launch detection, and failure propagation without changing real deployments.
They do not replace a build with real runtimes and project packages.

## License

This repository is licensed under the [Catalyst Developer License](LICENSE).

Each developer using Catalyst for development needs an active
BenjaVision-Catalyst subscription: **$5 per month, billed annually at $60 per
developer**, including access to the BenjaVision-Catalyst repository. New products,
updates, bug fixes, and recompilation require active developer subscriptions.
Automated build machines do not need separate subscriptions.

Products lawfully built during active subscriptions may continue to be used,
hosted, sold, and distributed indefinitely without runtime royalties. Customers
and operators do not need subscriptions solely to use or distribute those builds.
Commercial and proprietary products are permitted; this license does not require
you to publish your own source code.

Existing license grants and separately licensed third-party material remain
unaffected. See [LICENSE](LICENSE) for the complete terms.
