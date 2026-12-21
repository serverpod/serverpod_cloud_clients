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

## 0.1.1

- Improves the package metadata, documentation, and usage example.

## 0.1.0

- Initial version.
- Contains the file uploader classes `GoogleCloudStorageUploader`,
  `FileUploaderClient`, and `MockFileUploader`, moved from
  `ground_control_client`.
