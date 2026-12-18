[![Serverpod banner](https://github.com/serverpod/serverpod/raw/main/misc/images/github-header.webp)](https://github.com/serverpod/serverpod)

# Serverpod Cloud CLI - `scloud`

The Serverpod Cloud CLI - the `scloud` command - provides all you need to create, manage, and deploy your Serverpod projects in Serverpod Cloud.

> If you're new to developing with Serverpod, check out the [Serverpod introduction](https://docs.serverpod.dev/framework) in the Serverpod framework docs!


## Getting Started

Run the following to install the CLI:

```sh
dart install serverpod_cloud_cli
```

`dart install` puts the `scloud` command in `$DART_DATA_HOME/install/bin`.
Add that directory to your `PATH`, before the pub cache `bin` directory.
When `DART_DATA_HOME` is not set, use the directory for your system instead.

macOS, in `~/.zshrc`:

```sh
export PATH="$HOME/Library/Application Support/Dart/install/bin:$PATH"
```

Linux, in `~/.bashrc` or `~/.zshrc`:

```sh
export PATH="$HOME/.local/state/Dart/install/bin:$PATH"
```

When `XDG_STATE_HOME` is set, use `$XDG_STATE_HOME/Dart/install/bin`.

On Windows, add `%LOCALAPPDATA%\Dart\install\bin` to your user `Path` variable.

Open a new terminal after you change `PATH`.
The terminal you already have open keeps the old `PATH`.

If you installed the CLI with `dart pub global activate`, remove that copy:

```sh
dart pub global deactivate serverpod_cloud_cli
```

Log in to your Serverpod Cloud account using the CLI:
<br/>(If you don't have a Serverpod Cloud account yet, visit [create an account](https://console.serverpod.dev/auth/signup).)

```sh
scloud auth login
```

Go to your Serverpod server directory (e.g. `./myproject/myproject_server`)
and run the [launch guide](https://docs.serverpod.dev/cloud/getting-started/launch)
to get an interactive, guided setup and deployment of a new Serverpod Cloud project:

```sh
scloud launch
```

To redeploy, run `scloud launch` again.

If the project needs more environment variables or passwords, add them with the [`variable`](https://docs.serverpod.dev/cloud/reference/cli/commands/variable) and [`password`](https://docs.serverpod.dev/cloud/reference/cli/commands/password) commands.
The server reads the new values when it starts. Run [`scloud deploy --restart`](https://docs.serverpod.dev/cloud/reference/cli/commands/deploy) after you set them.

To check the live status of the project, use the [`status live` command](https://docs.serverpod.dev/cloud/reference/cli/commands/status):

```sh
scloud status live
```

That's it, you have now deployed your Serverpod app! 🚀

For more information on the different commands, see the commands section in the side menu. For instance, to view the service's domains or to add your own custom domains, see the [`domain` command](https://docs.serverpod.dev/cloud/reference/cli/commands/domain).


## Online documentation

The Serverpod Cloud CLI documentation:

https://docs.serverpod.dev/cloud/reference/cli/introduction


Guide to getting started with Serverpod Cloud:

https://docs.serverpod.dev/cloud
