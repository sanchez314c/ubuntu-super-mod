# Quick Start

## Install in 30 Seconds

```bash
git clone https://github.com/sanchez314c/ubuntu-super-mod.git
cd ubuntu-super-mod
./scripts/setup/install.sh
```

Done. Super key alone no longer opens Activities. Use `Ctrl+Super` instead.

## Undo

```bash
./scripts/setup/uninstall.sh
```

Your original settings (recorded by the first install) are restored and verified. GNOME defaults are applied only for values the backup cannot confirm, and only after consent: a `y/N` prompt in a terminal, or pass `--defaults`.
