# ssm-app

A native macOS app for AWS SSM Parameter Store. It lists every parameter in a window, shows each one's type, version, and description, reveals a value on demand, and writes, rotates, and deletes under your own AWS profile.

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
