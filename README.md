# ssm-app

A native macOS app for AWS SSM Parameter Store. It lists every parameter in a window, shows each one's type, version, and description, reveals a value on demand, copies one without showing it, and writes, rotates, and deletes under your own AWS profile.

## Copying

Every SecureString row has a Copy button, and the detail pane has one beside Reveal, enabled whether or not the value is shown. It decrypts on demand and copies, and the value never reaches the screen. The item is marked concealed and transient (the nspasteboard.org markers that clipboard managers honour), and the clipboard is cleared after 60 seconds unless something else was copied since.

## Descriptions

A parameter's description is SSM's own Description field, so it follows the parameter. Leaving the field empty on a replace keeps the one already there.

## Build and check

```sh
just build     # build SSM.app and open it
just check     # core checks plus the model driver, against a fake aws
just package   # VERSION=x.y.z, writes dist/SSM-<version>-<arch>.zip
```

Needs a Mac with Swift (Command Line Tools are enough) and macOS 14 or later. Nothing here reaches AWS.

## Licence

MIT, see [LICENSE](LICENSE).

## See also

- [AGENTS.md](AGENTS.md) - repo-local operating rules.
- [docs/FEATURES.md](docs/FEATURES.md) - inventory of what ships today.
- [docs/release.md](docs/release.md) - how the app reaches a Mac.
