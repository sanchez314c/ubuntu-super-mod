# Build & Compile

## No Build Required

Ubuntu Super Key Mod is a pure bash project. There is no compilation, transpilation, or build step. The scripts run directly.

## Running

```bash
# Install (apply the mod)
./scripts/setup/install.sh

# Uninstall (restores your original settings)
./scripts/setup/uninstall.sh
```

## Making Scripts Executable

If scripts lose their executable bit:

```bash
chmod +x scripts/setup/install.sh
chmod +x scripts/setup/uninstall.sh
chmod +x scripts/run-install.sh
chmod +x scripts/run-uninstall.sh
chmod +x run-source-linux.sh
```

## Packaging

No packaging system is set up. To distribute:

1. Clone or download the repository
2. Run the install script

For future packaging, a `.deb` package could be created that installs the scripts to `/usr/local/bin/`.
