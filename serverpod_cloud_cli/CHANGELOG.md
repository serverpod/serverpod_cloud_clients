
# Changelog

## 1.8.0 - 2026-12-21

### Changed

- **CLI configuration visibility** - Surfaced the global `--config` option in help outputs to make custom cloud directory paths easier to discover.

### Fixed

- **Project directory detection** - Improved directory resolution for `deploy`, `launch`, and `project link` to prevent accidentally picking up configuration files from neighboring projects.

## [1.7.0] - 2026-12-14

### Added

- **Custom Dart entry point** - Publish and check Flutter apps from a custom entry file with `--target` on `scloud app publish` and `scloud app doctor`, or with `project.app.target` in `scloud.yaml`. Builds use `lib/main.dart` when no target is set.

### Fixed

- **Dart SDK version pinning on launch** - Running `scloud launch --dart-version` now applies the specified version only to the initial deployment instead of permanently pinning it in your `scloud.yaml`.

## [1.6.0] - 2026-12-07

### Added

- **Shell completions** - Easily install autocompletions for Bash, Zsh, Fish, and PowerShell with `scloud completion install`, featuring dynamic suggestions for options like project IDs.
- **Raw build log flag** - View complete, unfiltered build output using the new `--raw` flag on `scloud build log`.

### Changed

- **Streamlined build logs** - Build output now focuses on actionable details like compilation errors and `dart pub get` steps while filtering out container tooling noise.
- **Improved command help** - Command help menus now feature clearer invocation synopses and updated option guidance.

## [1.5.0] - 2026-12-01

### Added

- **Web-based project selection** - Select or create a project directly in the browser during `scloud launch` when signing in.
- **iOS privacy validation** - Catch missing iOS `Info.plist` privacy descriptions with `app doctor` and `app publish` before uploading builds.
- **Uncommitted changes warning** - Receive a warning when running `scloud app publish` if your repository has uncommitted changes.

### Changed

- **Project status overview** - View subscription payment and grace-period details grouped neatly under each project in your project status.

### Fixed

- **Duplicate artifact commands** - Show the manual `app artifacts` download command only once for multi-platform builds that share an upload.

### Removed

- **Legacy launch TUI** - Removed the outdated interactive terminal interface in favor of the standard CLI launch flow.

## [1.4.0] - 2026-11-17

### Added

- **App publishing** - Build Flutter apps in Serverpod Cloud and publish them to TestFlight and Google Play with `scloud app publish`. The `scloud app` commands also set up and check each platform, follow builds and their logs, and download the built files.
- **Build configuration** - Pass values to builds with `--dart-define` and `--dart-define-from-file`, and choose the Flutter version with `--flutter-version` or in `scloud.yaml`.
- **Archive preview and dry runs** - Inspect archive contents and save local build ZIPs without uploading by using `--show-files`, `--dry-run`, and `--output`.
- **Monthly build allowances** - Each plan includes a monthly number of app builds, with clear feedback on usage limits and reset dates.

### Fixed

- **Idle capsule wake status** - Fixed status displays in `scloud top` and `scloud status live` to show "Starting" instead of "Deploying" when waking up an idle capsule.

## 1.3.1 - 2026-11-11

### Fixed

- **Workspace server deployments** - Ensures generated code in workspace server packages is uploaded during deployment, even when excluded by `.gitignore`.

## [1.3.0] - 2026-11-10

### Added

- **Idling capsule state** - Capsules scaled down to zero podlets now show an "Idling" state instead of appearing paused.

## [1.2.0] - 2026-10-19

### Added

- **Interactive top command** - Introduced `scloud top` to monitor live project status, deployment history, resource metrics, and streaming logs in real time.
- **Lifecycle status details** - Project views and tables now display lifecycle information, including suspension dates and reasons where applicable.

## 1.1.0 - 2026-10-16

### Added

- **Resumable deployments** - `scloud deploy` now uploads project archives in chunks with live progress tracking and automatic retries for dropped connections.
- **Suspension status visibility** - Suspended projects now show clear status indicators, reasons, and next steps in both the web console and CLI.
- **Select all passwords** - Added a "Select all" option to the password selection prompt during `scloud launch`.

### Fixed

- **Billing email validation** - Fixed an issue where blank or invalid billing emails in the console could trigger submission errors.

## [1.0.1] - 2026-09-21

### Added

- **Automatic CLI upgrades** - The CLI now automatically updates to newer versions by default, which can be disabled using the `--no-auto-cli-upgrade` flag.
- **CSV output format** - Commands supporting formatted table output can now export data directly as CSV.

### Changed

- **Structured log output** - JSON and YAML outputs for `scloud log` now format log content as nested objects instead of escaped strings, with a `--raw` flag available to keep the original string format.

### Fixed

- **Database snapshot retention** - Scheduled database backups now default to 35 days instead of 24 hours, with schedule times explicitly indicated in UTC.

## 1.0.0 - 2026-09-15

### Fixed

- **Default snapshot retention** - Scheduled snapshots without an explicitly configured retention now default to 35 days instead of silently expiring after 24 hours.

### Changed

- **CLI schedule clarity** - Updated `scloud db schedule set` to explicitly display the 35-day default retention and indicate that hours are set in UTC.

### Removed

- **Indefinite snapshot retention** - Removed the option to keep scheduled snapshots indefinitely in the console to align with platform limits.

## [1.0.0-rc.1] - 2026-09-15

### Added

- **Cloud storage management** - Manage project storage buckets and files directly from the CLI, with support for creating buckets, listing contents, and uploading, downloading, or deleting files and folders.
- **Build command suite** - Added top-level `scloud build` commands to view build logs and manage build secrets.
- **Fast redeploy option** - Added the `--redeploy` flag to `scloud deploy` to restart your services with updated variables and secrets without re-uploading your application.
- **Non-interactive mode** - Added the global `--non-interactive` flag to fail immediately on missing authentication or prompts, making CLI automation easier in CI environments.
- **Live status watch mode** - Added `--watch` and `--interval` options to `scloud status live` for continuous status updates.
- **Database user management** - Added `scloud db user list` and `scloud db user delete` commands to manage database credentials.
- **Project show command** - Added `scloud project show` to display an overview of a project's settings, database, and deployment status.
- **Global format support** - Added a global `--format` flag to output command results as text, JSON, or YAML.
- **Plan upgrade hints** - Helpful upgrade recommendations are now displayed when attempting to use features unavailable on the Starter plan.

### Changed

- **Status command hierarchy** - Reorganized deployment monitoring and inspection commands under `scloud status deployment` and `scloud status live`.
- **Settings command overhaul** - Reworked `scloud settings` to use `list`, `set`, and `unset` subcommands.
- **Storage directory uploads** - Uploading a directory now skips `.DS_Store` files and symbolic links by default unless `--follow-symlinks` is provided.
- **Timezone indicators** - Timestamp column headers in tables now explicitly label the display timezone as `(local)` or `(UTC)`.
- **Storage rate limiting** - Added hourly limits for file operations with estimated retry times when thresholds are exceeded.

### Removed

- **Context command** - Removed `scloud context` subcommands in favor of `scloud settings set projectContext`.

### Fixed

- **Deployment stream reconnection** - The CLI now automatically reconnects to status and log streams if the connection drops while a deployment is running.
- **Archived project listings** - Fixed `scloud project list --all` to properly display deleted projects.
- **Log tail validation** - `scloud log --tail` now reports a usage error when combined with `--since` or `--until` instead of ignoring the time range.
- **Build log layout** - Restored clean terminal formatting for build logs to prevent wide output lines from disrupting the table view.
- **Deployment stage durations** - Deployment status progress now reports actual server-side execution elapsed time rather than client watch duration.
- **Duplicate error output** - Resolved an issue where authentication and client error messages were printed to the terminal twice.
- **CLI session labeling** - Browser-based CLI sign-in sessions are now accurately labeled as `cli` rather than PAT tokens in authentication lists.

## [0.38.0] - 2026-08-31

### Added

- **Structured output** - Added `--format` (`json`, `yaml`, `text`) support across multiple list and management commands to simplify automation and scripting.
- **Account information command** - Added `scloud me` to display current user and account details.
- **Token revocation** - Added `scloud auth revoke-token` to revoke active sessions and personal access tokens by ID.
- **Automatic self-updates** - The CLI now automatically installs required updates and seamlessly reruns the command.

### Changed

- **Unified secret and variable management** - Merged `scloud secret` functionality into `scloud variable` using the `--secret` flag.
- **Interactive confirmation prompts** - Added standardized confirmation prompts for destructive actions, requiring `--yes` when using structured formats like JSON or YAML.
- **Terminology updates** - Replaced occurrences of "instance" with "podlet" across CLI output, scaling guidance, and logs.

### Removed

- **Standalone secret commands** - Removed the dedicated `scloud secret` command suite in favor of `scloud variable --secret`.

### Fixed

- **Early Dart SDK validation** - Deployments now validate Dart SDK version compatibility before running pre-deploy scripts to catch issues sooner.
- **Project launch context isolation** - Fixed an issue where globally active project context interfered with creating new projects via `scloud launch`.
- **Domain verification exit status** - Ensured `scloud domain verify` exits with a non-zero status code when DNS verification fails.
- **Password list categorization** - Fixed platform-managed email authentication keys showing up under Custom instead of Auth in `scloud password list`.
- **Database user reset help text** - Corrected the `--username` option description under `scloud db user reset-password`.

## 0.37.0 - 2026-08-20

### Added

- **Live build log streaming** - Interactive deployments now stream Cloud Build logs directly to your terminal and provide clear troubleshooting guidance on failure.
- **Large build secrets support** - Build secrets now use hybrid encryption, removing the previous size limit to support full SSH keys and larger values.

### Changed

- **Dynamic Dart SDK validation** - The CLI now retrieves supported Dart SDK versions directly from the server rather than relying on hardcoded constraints.

### Fixed

- **Windows archive path formatting** - Normalized zip archive entries to use POSIX separators, resolving deployment packaging issues on Windows.
- **Lockfile SDK checks** - Deploy and launch commands now validate Dart SDK constraints in `pubspec.lock` in addition to `pubspec.yaml`.
- **Workspace deploy cleanup** - Deployment preparation no longer generates obsolete `.scloud/scloud_ws_pubspec.yaml` files.
- **CLI update check logging** - Background version-check timeouts are now treated as debug events and no longer clutter command error output.

## [0.36.0] - 2026-08-06

### Added

- **Live status command** - Run `scloud status` to view real-time runtime status, podlet readiness, deployment details, and service URLs.
- **Interactive password setup** - Select and securely upload custom passwords from `config/passwords.yaml` automatically when launching a project.
- **Dart workspace deployments** - Deploy Dart workspaces seamlessly with automatic dependency filtering and archive optimization.
- **Interruption guidance** - Receive clear instructions on how to check deployment progress when interrupting status monitoring with Ctrl+C.

## [0.35.0] - 2026-07-31

### Added

- **Dart workspace lockfile generation** - Automatically writes a filtered `.scloud/scloud_ws_pubspec.lock` during deployment for Dart workspaces.

### Changed

- **Rename dry-run flag** - Renamed `--dry-run` to `--wet-run` for launch workflows, while maintaining `--dry-run` as an alias.

### Fixed

- **Clean version flag output** - Running `scloud --version` now displays the CLI version and exits immediately without showing usage information or checking for updates.

## [0.34.0] - 2026-07-27

### Added

- **Global project context** - Set and manage a persistent default project using `scloud context` commands, eliminating the need to pass `--project` or run commands inside a project directory.
- **Database backup management** - Manage database snapshot backups and schedule automated recurring backups directly from the CLI using `scloud db backup` and `scloud db schedule`.

## 0.33.1 - 2026-07-10

### Changed

- **Simplified launch command output** - Consolidated the deployment progress display from four stages to three, combining infrastructure and service progress into a single "Rollout" stage.

### Fixed

- **Deployment status polling** - Improved status reporting and polling behavior for active rollouts and redeployments.

---
## 0.33.0 - 2026-06-29

### Added

- **Interactive selection in `scloud` launch** - Added a multi-line interactive project selection menu and a scrollable terminal window for deployment logs.
- **Outdated CLI exit code** - The CLI now exits with a specific code (69) when an update is required, making it easier to script and automate.
- **Log metadata in Ground Control** - Added deployment attempt and server instance identifiers to log records for better debugging context.

### Changed

- **Clearer project creation errors** - Replaced generic error screens in the Console with specific, actionable messages explaining the exact reason for failure (e.g., payment requirements, project limits, or unavailable plans).

---

## [0.32.0] - 2026-06-18

### New

- **Streamlined launch flow** - The `launch` command now auto-detects if your project uses a database and automatically runs deployment without prompting for directories or setup confirmation.
- **Console-based project creation** - Launching a new project now hands off the creation process to the web console, eliminating most command-line prompts.
- **Smart redeploy behavior** - The `launch` command now automatically triggers a redeployment if local configuration is found for an existing project.
- **Non-default TUI mode** - Renamed the launch interactive option to `--tui` and set it to be disabled by default.
- **CLI update command** - Updated the CLI update prompt to suggest running `dart install` instead of `dart pub global activate` for a cleaner setup.

### Removed

- **Unnecessary launch flags** - Removed the obsolete `--plan`, `--enable-db`, and interactive deploy-skipping options to simplify the command interface.

## [0.31.0] - [2026-06-08]

### Added

- **Build secrets management** - Added the `scloud deployment build-secret` command with `list`, `set`, and `unset` subcommands to safely manage build-time environment variables.
- **Automatic www-to-apex redirects** - Attaching a custom apex domain now automatically configures a redirect from the `www` subdomain, with updated DNS instructions shown during `scloud domain attach`.

### Changed

- **Real-time deploy tracking** - Running `scloud deploy` now automatically tails and streams the live deployment status in real-time, matching the output of `scloud deployment show`.
- **Polished progress interface** - Redesigned the CLI deployment output with real-time progress spinners, right-aligned step durations, and cleaner status messages.
- **Awaiting options for deploys** - Introduced `--await` and `--no-await` flags to let you control whether to wait for deployment completion or exit immediately after uploading.

## 0.30.0 - 2026-05-25

### Added

- **Git metadata tracking** - The CLI now automatically collects and records Git metadata (commit hash, message, and branch) during deployments to provide a clearer deployment history.
- **Uncommitted changes warning** - The CLI now warns you if you attempt to deploy with uncommitted local changes to alert you that the deployment will be recorded against the most recent commit.

### Changed

- **Richer deployment metadata** - Deployment tracking now captures additional context, including the deploying user, branch, commit info, and version details.
- **Simplified CLI output** - Streamlined the CLI deployment status lines to be cleaner and less verbose.

### Fixed

- **Deploy ID validation** - Added stronger, earlier validation for malformed deployment and upload IDs to catch errors before processing.

---
## [0.29.0] - 2026-05-15

### Fixed
- **Workspace deployments** - Automatically exclude `pubspec.lock` files when uploading workspace projects to prevent build errors and improve deployment reliability.

---

## [0.28.1] - 2026-05-11

### Changed

- **Domain Migration** - Updated all references and service endpoints from `serverpod.cloud` to `serverpod.dev` across the CLI, console, and scripts.
- **Documentation Links** - Migrated all documentation and help URLs to the new `docs.serverpod.dev` domain for consistent access to guides and references.

### Fixed

- **Broken Links** - Fixed various broken relative links within the documentation and corrected several help URLs in the CLI and console.

## 0.28.0 - 2026-05-06

### Added

- **Live deployment tracking** - Track deployment and build progress in real-time with continuous status updates directly in your terminal.
- **Improved build visibility** - Added a new "build started" stage to provide better granularity before a build completes.

### Changed

- **Default deployment view** - The `scloud deployment show` command now waits for the deployment to finish by default. Use the new `--no-await` flag to revert to the previous non-blocking behavior.

---
## [0.27.0] - 2026-05-05

### Changed

- **Unified CLI commands** - Aligned `scloud variable` and `scloud secret` subcommands to use `set`, `unset`, and `list` for consistency across the toolset.
- **Enhanced CLI help** - Updated command-line documentation, completion scripts, and help footers to reflect the new command structure.

### Removed

- **Legacy CLI subcommands** - Removed the old `create`, `update`, and `delete` subcommands for variables and secrets in favor of the new unified commands.
---

## [0.26.0] - 2026-04-21

### Added

- **Dart SDK customization** - You can now specify a preferred Dart SDK version in `scloud.yaml` or via the `--dart-version` flag during deployment.
- **New deployment warnings** - The CLI now warns you if you are deploying multiple instances while using a Serverpod version older than 3.3.0.
- **Explicit plan selection** - Added a `--plan` option to `project create` and `launch` commands, allowing you to choose between starter and growth profiles.
- **Expanded documentation** - Added several new guides covering installation, logs, database access, Redis, and secret management.
- **Subscription model** - Adding new project plans that allow larger podlets and database sizes.


### Changed

- **SDK auto-detection** - The CLI now automatically detects and saves your Dart version from `pubspec.yaml` or `.tool-versions` when linking or launching a project.


## [0.25.0] - 2026-03-23

### Added

- **Serverpod version check** - The Serverpod version is now automatically captured from your pubspec on deploy.

## [0.24.0] - 2026-03-16

### Added

- **Billing status warnings** - The CLI now automatically checks billing status before executing commands and warns users when their account is overdue, with a direct link to manage billing through the billing portal. Also added a `--no-warn-billing-overdue` flag to suppress billing status warnings during command execution. This flag is enabled by default.

### Fixed

- **Analytics emission failures** - Analytics emission failures are now caught and logged to avoid crashes.

## [0.23.0] - 2026-03-04

### Added

- **Usage analytics to PostHog** - Command usage analytics are now sent to PostHog, in addition to MixPanel.

### Fixed

- **Improved deployment robustness** - Resolved issues related to deployment timeouts and error messages, enhancing the overall deployment experience.

### Changed

- **Configurable upload timeout** - The `scloud --timeout` option now controls the upload timeout, which has been increased from 30 to 60 seconds.

## [0.22.0] - 2026-02-17

### Added

- **New auth subcommands** - You can now manage authentication tokens with `scloud auth create-token` and `scloud auth list`.
- **Logout options** - The `scloud auth logout` command now supports logging out specific sessions using the `--token-id` flag or all sessions with `--all`.

### Changed

- **Launch flow improvements** - The `scloud launch` command now offers pre-deploy code generation as an opt-in hook (default: off). The initial deploy during launch is no longer automatically enabled.

### Fixed

- **Improved script handling** - Deployments now fail if pre/post-deploy scripts exit with non-zero codes, preventing continuation on script failure.

## [0.21.0] - 2026-02-02

### Added

- **Logs command improvements** - The `scloud log` command now fetches the N most recent log records and presents them in ascending order.
- **Subscription status** - The `scloud me` command now shows the current status of the user's subscription, including trial and subscription end dates.

### Changed

- **Build log parameter renamed** - streamId is now attemptId.
- **CLI default log limit changed** - The default log limit has been changed from 100 to 50.

## [0.20.0] - 2025-12-30

### Added

- **Output flag for deploy command** - You can now use the `--output` flag with the `scloud deploy` command to save the deployment zip locally.
- **Password subcommand** - Added a `password` subcommand to the Serverpod Cloud CLI for management of `SERVERPOD_PASSWORD_*` secrets.
- **Pre-deploy code generation prompt** - During `scloud launch`, you'll now be prompted to include `serverpod generate` as a pre-deploy hook to ensure your backend code is up to date.


## [0.19.1] - 2025-12-17

### Fixed

- **Workspace pubspec path** - We've fixed the paths used when uploading workspaces.

## [0.19.0] - 2025-12-17

### Added

- **Pre and post deploy scripts** - You can now define pre and post deploy scripts in your project configuration, enabling custom setup and cleanup tasks during deployment.
- **Flutter build hook prompt** - During project launch, the CLI now prompts to add a pre-deploy hook that builds the Flutter web app, streamlining the deployment process.

### Fixed

- **Deployment confirmation** - Updated deployment confirmation message to explicitly show the project name, reducing the risk of accidental deployments to the wrong project.

## [0.18.0] - 2025-12-15

### Added

- **`scloud me` command** - You can now display your current user's email and plan information with the `scloud me` command.
- **`scloud db wipe` command** - Added a command to the CLI which deletes the database instance.

### Changed

- **Stripped dev_dependencies** - Development dependencies are now automatically removed from pubspec configuration files during cloud deployment packaging.
- **Improved log options** - Conflicting log options now display warnings instead of errors, the default log time window is extended to 30 minutes and the default log limit is increased to 100.
- **Dry-run feedback** - Deploy command now shows a checkmark during dry run.

### Fixed

- **Domain printing** - The launch command now only prints the domains.

## [0.17.0] - 2025-12-08

### Changed

- **Migration to Serverpod 3** - Changing to new Serverpod auth packages

## [0.16.1] - 2025-11-19

### Fixed

- **Dart version validation** - Allow Dart 3.9 and 3.10 to be uploaded.

## [0.16.0] - 2025-11-13

### Added

- **Auth flow trigger** - Automatically trigger the authentication flow when a user tries to use a command that requires authentication but isn't logged in.
- **`--show-files` flag** - Introduce a new `--show-files` flag to the `scloud deploy` command to print the file tree that will be uploaded.

### Changed

- **`--before` and `--after` flags** - Rename the `--before` flag to `--until` and the `--after` flag to `--since` for the `scloud log` command.
- **`--connection-timeout` flag** - Rename the global `--connection-timeout` flag to `--timeout`. The auth flag `--timeout` is renamed to `--time-limit`.
- **`--skip-confirmation` flag** - Rename the global `--skip-confirmation` flag to `--yes`.
- **`deployment` command** - Move the `scloud status deploy` command to a new `scloud deployment show` command.
- **`--scloud-dir` flag** - Rename the global `--scloud-dir` flag to `--config-dir`.
- **`domain` subcommands** - Rename the `add` subcommand to `attach` and the `remove` subcommand to `detach` for the `scloud domain` command.
- **`env` command** - Rename the `scloud env` command to `scloud variable`.
- **`db user` commands** - Move the `create user` and `reset-password` commands under the `user` subcommand of `db`, like `scloud db user create`
- **Project link documentation** - Clarify the purpose of the `link` command in the help text.

### Fixed

- **Global token flag** - Make the `--token` flag visible for end users.

## [0.15.0] - 2025-11-10

### Added

- **Global options reference** - Added a global options reference page under the scloud reference section to document the usage of global options.
- **Project deployment status** - Project listings now include the last deployment timestamp. The `launch` command now only suggests existing projects that have never been deployed.

### Changed

- **Launch command location** - Moved the `launch` command into the "Getting started" command group to improve discoverability for new users.

## [0.14.0] - 2025-10-29

### Added

- **Cost confirmation prompt** - Added a prompt to confirm the cost impact when creating new projects with `scloud project create` and `scloud launch`.
- **Analytics via MixPanel** - Implemented analytics collection using MixPanel, with user consent and opt-out options. Analytics are suppressed for non-production environments or non-pub.dev installations, but can be forced via command line flags or environment variables.

### Changed

- **`launch` command project options** - Renamed the `--project` option to `--new-project` in the `launch` command for clarity, and re-added `--project` to specify an existing project.
- **Skip confirmation option** - Unhidden the `--skip-confirmation` option, allowing users to bypass the cost confirmation prompt in scripts and CI environments.

## 0.13.0 - 2025-10-27

### Added

- **Improved scloud UX** -  Improved error messaging when billing information is missing.

### Fixed

- **Improved plan procurement** - Improved error feedback on failed plan procurement and fixed issues related to active subscriptions.

## [0.12.0] - 2025-10-21

### Added

- **CLI completion** - The CLI now supports command line completion in most shells, making it easier to use `scloud` and `xcloud` commands.
- **Launch command proposes existing projects** - The `scloud launch` command now lists available projects and prompts users to select one for deployment, instead of creating a new one.

## [0.11.1] - 2025-10-03

- **Auto-procure subscriptions** - Automatically register subscriptions on relevant conditions

## [0.11.0] - 2025-10-03

### Added

- **Expanded project list details** - The admin project list in the CLI now includes the project owner and a full list of users with their roles in the project.

### Removed

- **Obsolete max-projects quota handling** - Removed obsolete handling of max-projects quota from `scloud`.

## [0.10.1] - 2025-09-01

### Fixed

- **Rename Owners role to Admin** - To avoid confusion, the "Owners" role has been renamed to "Admin".

## [0.10.0] - 2025-08-13

### Added

- **New auth module** - Migrated Ground Control, the `scloud` command, and the console app to use the new auth module.

## [0.9.0] - 2025-08-08

### Added

- **Billing screen form** - Added a fully functional billing form to the console, allowing users to input billing data and be redirected to the billing dashboard.

### Fixed

- **Scloud verification of tenant SDK version** - Updated version checks to align with Dart 3.8 and refactored tests for robustness.
- **Timeout error handling** - Improved error handling for timeouts by refactoring `gcs_file_uploader` to use `dio`, adding retries, and including test cases.
- **Invalid stages in deployment status** - Removed stages with an unknown status from the deployment status, returning null if the stage list is empty.
- **User onboarding bugs** - Corrected URL encoding in GC emails and fixed the project ID option in the project link command.
- **Project ID option for invite and revoke commands** - Configured the project ID option for invite and revoke subcommands to read values from `scloud.yaml` and updated help text.

### Changed

- **Public scloud README** - Fixed broken links, updated the command reference, and touched up the text.

## [0.8.1] - 2025-06-02

### Fixed

- **`project user list` command** - Fixed data serialization error
- **Always print stacktrace in "yikes" message** - The "yikes" last resort error message will now always print the stack trace, enabling users to create an issue with full error information.

## [0.8.0] - 2025-05-22

### Added

- **User listing** - You can now list users in a Serverpod Cloud project with `scloud user list`.
- **Project invite/revoke subcommands** - Added `scloud project invite` and `scloud project revoke` to manage user access to projects.

## [0.7.0] - 2025-05-19

### Changed

- **Configurable GC API timeout** - The connection timeout for the Ground Control API is now configurable via the `scloud` command and the `SERVERPOD_CLOUD_CONNECTION_TIMEOUT` environment variable, with a default of 60 seconds.
- **Improved exception handling** - Introduced `FailureException` for consistent exception handling across `scloud`, simplifying error message output and exception translations.
- **Updated command output** - The output of `project`, `deploy`, and `launch` commands has been revised to more closely resemble the style of the `serverpod` command.
- **Updated cli_tools dependency** - Updated the `cli_tools` dependency to version 0.5.0, replacing the local config library with the new config library in `cli_tools`.

### Fixed

- **Password string matching in E2E tests** - Fixed an issue where long lines in password creation/change output were not correctly matched in E2E tests due to line wrapping.
- **Global options not applied to logger** - Fixed a bug where global options such as `--skip-confirmation` flag had no effect on the logger.

## [0.6.0] - 2025-05-06

### Added

- **Dart workspace support** - You can now deploy Dart workspace projects to Serverpod Cloud. No new options or configuration is needed.

## [0.5.2] - 2025-04-29

### Fixed

- **Project naming** - The `-server` suffix is now dropped from the suggested project name when creating a new Serverpod project.

## [0.5.1] - 2025-04-14

### Fixed

- **scloud deploy path bug** - Absolute drive paths on Windows no longer cause the zipper to fail.
- **Windows compatibility** - Fixed multiple issues to ensure the scloud CLI and its tests run correctly on Windows.

## 0.5.0 - 2025-04-09

### Added

- **Secrets and environment variables from file** - You can now create secrets and environment variables from a file using the `--from-file` option with the `scloud secret create`, `scloud env create`, and `scloud env update` commands.

### Fixed

- **Updated command docs URL** - Updated the URL to the command reference documentation in the CLI usage footer.

## [0.4.0] - 2025-03-31

### Added

- **Improved status feedback** - The CLI now provides specific guidance when no deployments are found.
- **Project directory validation** - The CLI now validates the server directory at the start of the launch command, providing clearer error messages.
- **Launch command improvements** - The CLI now auto-selects the project directory and ID, simplifying the launch process and displaying default values more clearly.

### Fixed

- **Tenant web server domain** - Fixed an issue where the tenant web server domain erroneously included "web".

## 0.3.1 - 2025-03-20

### Added

 - **New scloud launch command** - CLI wizard to create and deploy a project interactively.
 - **Deployed service URLs**: The deploy command prints the URLs of the deployed services.
 - **Subcommand categories** - `scloud` command usage shows subcommands by category.

### Fixed

 - **Option handling** - `--project-config-file` option correctly handles a project directory that is inaccessible.
 - **scloud help text footer** - Corrected docs URLs in `scloud` command help footer.

## 0.3.0 - 2025-03-11

### Added

- **Run scloud commands outside of server dir** – Will find the scloud.yaml file even when the scloud command is run from outside of the server dir.
- **Deploy command support for dry-run** – Introduced a `--dry-run` flag to the `deploy` command, allowing users to simulate a deployment without actually uploading files. Works well with `--verbose` for detailed logs.  
- **Create `.scloudignore` during link and project create commands** – Automatically generates a `.scloudignore` file with helpful comments and commonly ignored files.  
- **Support for `--version` option** – Added `--version` as an alternative to the `version` subcommand. Also includes CLI doc links in the usage footer.  

### Changed

- **Print file tree for deploy command in verbose mode** – Added a file tree printer that shows the structure of uploaded files when running the deploy command with `--verbose`.  
- **Rename `domain refresh-record` to `domain verify`** – Shortened and clarified the `domain refresh-record` command to `domain verify`. Improved help descriptions and allowed `--target` as a positional argument.  
- **Restructure domain add output with clearer instructions** – Improved the instructions for the `domain add` command to make them clearer and more concise.  
- **Rename `--project-id` to `--project`** – Updated the `--project-id` option to `--project` for consistency and ease of use.  

### Fixed

- **Return friendly error if domain is already used** – Catch unique violation constraints for domain creation and provide a clear client error message instead of a generic 500 error.  
- **Deterministic ordering of domains** – Ensured that domain lists are always presented in a consistent order.  

## 0.2.0 - 2025-02-28

### Fixed

- Moved link command to a subcommand of project.
- Files in hidden folders are recursively ignored during upload.
- Listing secrets when there are none available no longer returns an error.

### Added

- Introduce new command auth.
- Moved login command to a subcommand of auth.
- Moved logout command to a subcommand of auth.
- Modify status command to into a subcommand structure.
- Help instructions included in scloud.yaml.
- Help command renders full list of commands even if only flags are missing.

## 0.1.1 - 2025-02-18

### Fixed

- New registration flow

## 0.1.0 - 2025-02-06

### Added

- Authentication support login/logout of the cli.
- Project management, create, delete and link projects.
  - Database setup, create your project with a pre-configured postgresql instance
- View logs, fetch for a specific time period or tail in realtime.
- Deploy command to deploy your Serverpod server complete with a domain and certificates.
- Configure your own custom domains.
- Configure secrets for your deployments, secrets are stored in an encrypted space.
- Configure environment variables for your deployments.
- Manual connection to database, retrieve connection details to connect your own db viewer.

## 0.0.2 - 2025-02-05

Initial beta version.

## 0.0.1 - 2024-05-09

Initial version.
