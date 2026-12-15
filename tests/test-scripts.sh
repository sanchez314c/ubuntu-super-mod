#!/bin/bash
#
# Ubuntu Super Key Mod - Test Suite
# Pure bash tests (no external test framework needed)
# Tests script structure, syntax, and logic without requiring GNOME/gsettings
#

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

PASS=0
FAIL=0
TOTAL=0

pass() {
    PASS=$((PASS + 1))
    TOTAL=$((TOTAL + 1))
    echo "  PASS: $1"
}

fail() {
    FAIL=$((FAIL + 1))
    TOTAL=$((TOTAL + 1))
    echo "  FAIL: $1"
}

section() {
    echo ""
    echo "=== $1 ==="
}

# ─── Syntax Validation ────────────────────────────────────────────

section "Bash Syntax Validation"

for script in \
    "$PROJECT_ROOT/scripts/setup/install.sh" \
    "$PROJECT_ROOT/scripts/setup/uninstall.sh" \
    "$PROJECT_ROOT/scripts/run-install.sh" \
    "$PROJECT_ROOT/scripts/run-uninstall.sh" \
    "$PROJECT_ROOT/run-source-linux.sh"; do

    if bash -n "$script" 2>/dev/null; then
        pass "$(basename "$script") - valid syntax"
    else
        fail "$(basename "$script") - syntax error"
    fi
done

# ─── File Existence ───────────────────────────────────────────────

section "Required Files Exist"

required_files=(
    "scripts/setup/install.sh"
    "scripts/setup/uninstall.sh"
    "scripts/run-install.sh"
    "scripts/run-uninstall.sh"
    "run-source-linux.sh"
    "README.md"
    "CLAUDE.md"
    "LICENSE"
    "CHANGELOG.md"
    "CONTRIBUTING.md"
    "CODE_OF_CONDUCT.md"
    "SECURITY.md"
    ".editorconfig"
    ".gitignore"
    "docs/PRD.md"
    "docs/ARCHITECTURE.md"
)

for file in "${required_files[@]}"; do
    if [ -f "$PROJECT_ROOT/$file" ]; then
        pass "$file exists"
    else
        fail "$file missing"
    fi
done

# ─── Executable Permissions ───────────────────────────────────────

section "Executable Permissions"

exec_scripts=(
    "scripts/setup/install.sh"
    "scripts/setup/uninstall.sh"
    "scripts/run-install.sh"
    "scripts/run-uninstall.sh"
    "run-source-linux.sh"
)

for script in "${exec_scripts[@]}"; do
    if [ -x "$PROJECT_ROOT/$script" ]; then
        pass "$script is executable"
    else
        fail "$script is NOT executable"
    fi
done

# ─── Script Structure Checks ─────────────────────────────────────

section "Script Structure"

# Check shebang lines
for script in "${exec_scripts[@]}"; do
    first_line=$(head -1 "$PROJECT_ROOT/$script")
    if [[ "$first_line" == "#!/bin/bash" ]]; then
        pass "$(basename "$script") has correct shebang"
    else
        fail "$(basename "$script") missing or wrong shebang: $first_line"
    fi
done

# Check set -eo pipefail
for script in "${exec_scripts[@]}"; do
    if grep -q "set -eo pipefail" "$PROJECT_ROOT/$script"; then
        pass "$(basename "$script") has set -eo pipefail"
    else
        fail "$(basename "$script") missing set -eo pipefail"
    fi
done

# ─── Install Script Logic ────────────────────────────────────────

section "Install Script Content"

install="$PROJECT_ROOT/scripts/setup/install.sh"

if grep -q "org.gnome.mutter overlay-key" "$install"; then
    pass "install.sh modifies overlay-key"
else
    fail "install.sh missing overlay-key modification"
fi

if grep -q "org.gnome.shell.keybindings toggle-overview" "$install"; then
    pass "install.sh modifies toggle-overview"
else
    fail "install.sh missing toggle-overview modification"
fi

if grep -q "ubuntu-super-mod-backup.conf" "$install"; then
    pass "install.sh creates backup file"
else
    fail "install.sh missing backup file creation"
fi

if grep -q "Verifying" "$install"; then
    pass "install.sh has verification step"
else
    fail "install.sh missing verification step"
fi

# ─── Uninstall Script Logic ──────────────────────────────────────

section "Uninstall Script Content"

uninstall="$PROJECT_ROOT/scripts/setup/uninstall.sh"

# Defaults fallback path (used only when backup is missing/unusable/partial):
# overlay-key falls back via gsettings reset to the schema default
if grep -q "gsettings reset org.gnome.mutter overlay-key" "$uninstall"; then
    pass "uninstall.sh defaults path resets overlay-key"
else
    fail "uninstall.sh missing overlay-key default reset"
fi

if grep -q "gsettings reset" "$uninstall"; then
    pass "uninstall.sh resets toggle-overview"
else
    fail "uninstall.sh missing toggle-overview reset"
fi

# Verify no source or eval of backup file contents (security: previously sourced backup file)
# Full-line comments are prose, not code, so they are excluded before matching.
if grep -v '^[[:space:]]*#' "$uninstall" | grep -Eq "(^|[;[:space:]])(source|eval)[[:space:]]"; then
    fail "uninstall.sh still sources/evals external file (security risk)"
else
    pass "uninstall.sh does not source or eval external files"
fi

if grep -v '^[[:space:]]*#' "$install" | grep -Eq "(^|[;[:space:]])(source|eval)[[:space:]]"; then
    fail "install.sh sources/evals external file (security risk)"
else
    pass "install.sh does not source or eval external files"
fi

# ─── Entry Point Script Logic ────────────────────────────────────

section "Entry Point Script Logic"

linux_entry="$PROJECT_ROOT/run-source-linux.sh"

if grep -q "gsettings" "$linux_entry"; then
    pass "run-source-linux.sh checks for gsettings"
else
    fail "run-source-linux.sh missing gsettings check"
fi

if grep -qE -- '--help|-h' "$linux_entry"; then
    pass "run-source-linux.sh supports --help flag"
else
    fail "run-source-linux.sh missing --help support"
fi

if grep -qE -- '--uninstall|-u' "$linux_entry"; then
    pass "run-source-linux.sh supports --uninstall flag"
else
    fail "run-source-linux.sh missing --uninstall support"
fi

# ─── Help Flag Output ────────────────────────────────────────────

section "Help Flag Output"

help_output=$("$PROJECT_ROOT/run-source-linux.sh" --help 2>&1) || true
if echo "$help_output" | grep -qi "usage\|options\|help"; then
    pass "run-source-linux.sh --help produces usage text"
else
    fail "run-source-linux.sh --help produces no usage text"
fi

# ─── GSettings Integration (isolated temp schemas + keyfile backend) ─────
#
# Exercises the real install/uninstall scripts against a throwaway GLib
# settings stack: schemas are compiled into a temp GSETTINGS_SCHEMA_DIR,
# GSETTINGS_BACKEND=keyfile persists under an isolated XDG_CONFIG_HOME, and
# HOME points at a temp dir so the backup file is created there too.
# The user's real desktop settings (dconf) are never touched.
# A fault-injection gsettings shim is prepended to PATH for failure tests.

section "GSettings Integration (isolated schemas/backend)"

USM_INT_TOOLS=0
if command -v gsettings >/dev/null 2>&1 && command -v glib-compile-schemas >/dev/null 2>&1; then
    USM_INT_TOOLS=1
else
    echo "  SKIP: gsettings/glib-compile-schemas not available"
fi

if [ "$USM_INT_TOOLS" -eq 1 ]; then
    G_ROOT="$(mktemp -d)"
    trap 'rm -rf "$G_ROOT"' EXIT
    G_HOME="$G_ROOT/home"
    G_XDG="$G_ROOT/xdg-config"
    G_BIN="$G_ROOT/bin"
    G_SCHEMA_DIR="$G_ROOT/schemas"
    mkdir -p "$G_HOME/.config" "$G_XDG" "$G_BIN" "$G_SCHEMA_DIR"

    cat > "$G_SCHEMA_DIR/org.gnome.mutter.gschema.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<schemalist>
  <schema id="org.gnome.mutter" path="/org/gnome/mutter/">
    <key name="overlay-key" type="s">
      <default>'Super_L'</default>
      <summary>Overlay key</summary>
    </key>
  </schema>
</schemalist>
XML
    cat > "$G_SCHEMA_DIR/org.gnome.shell.keybindings.gschema.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<schemalist>
  <schema id="org.gnome.shell.keybindings" path="/org/gnome/shell/keybindings/">
    <key name="toggle-overview" type="as">
      <default><![CDATA[['Super_L']]]></default>
      <summary>Toggle overview</summary>
    </key>
  </schema>
</schemalist>
XML
    glib-compile-schemas "$G_SCHEMA_DIR" >/dev/null 2>&1

    REAL_GSETTINGS="$(command -v gsettings)"
    cat > "$G_BIN/gsettings" <<'SHIM'
#!/bin/bash
# Fault-injection shim; pass-through unless explicitly enabled via env.
if [ "${SHIM_SET_FAIL:-0}" = "1" ] && [ "$1" = "set" ]; then
    echo "gsettings: simulated set failure" >&2
    exit 1
fi
if [ "${SHIM_GET_STALE:-0}" = "1" ] && [ "$1" = "get" ]; then
    echo "${SHIM_STALE_VALUE:-''}"
    exit 0
fi
SHIM
    printf 'exec "%s" "$@"\n' "$REAL_GSETTINGS" >> "$G_BIN/gsettings"
    chmod +x "$G_BIN/gsettings"

    GENV=(HOME="$G_HOME" XDG_CONFIG_HOME="$G_XDG" GSETTINGS_SCHEMA_DIR="$G_SCHEMA_DIR"
          GSETTINGS_BACKEND=keyfile XDG_CURRENT_DESKTOP=GNOME PATH="$G_BIN:$PATH")
    EXTRA_ENV=()

    gs() { env "${GENV[@]}" gsettings "$@"; }

    RUN_RC=0
    RUN_OUT=""
    run_tool() {
        local target="$1"
        shift
        RUN_RC=0
        RUN_OUT="$(env "${EXTRA_ENV[@]}" "${GENV[@]}" bash "$target" "$@" 2>&1)" || RUN_RC=$?
        EXTRA_ENV=()
    }

    backup_path="$G_HOME/.config/ubuntu-super-mod-backup.conf"
    install_sh="$PROJECT_ROOT/scripts/setup/install.sh"
    uninstall_sh="$PROJECT_ROOT/scripts/setup/uninstall.sh"
    run_wrapper="$PROJECT_ROOT/scripts/run-uninstall.sh"
    entry_point="$PROJECT_ROOT/run-source-linux.sh"

    MOD_OVERLAY_GET="''"
    MOD_TOGGLE_GET="['<Ctrl>Super_L']"

    # Fresh install: user's custom values must be captured in the backup
    gs set org.gnome.mutter overlay-key "'F13'"
    gs set org.gnome.shell.keybindings toggle-overview "['<Alt>F9']"
    run_tool "$install_sh"
    if [ "$RUN_RC" -eq 0 ]; then
        pass "install.sh exits 0 on fresh install"
    else
        fail "install.sh exits 0 on fresh install (rc=$RUN_RC): $RUN_OUT"
    fi
    if [ -f "$backup_path" ] \
        && grep -q "overlay-key='F13'" "$backup_path" \
        && grep -q "toggle-overview=\['<Alt>F9'\]" "$backup_path"; then
        pass "install.sh backs up original per-user values"
    else
        fail "install.sh backup does not capture original values"
    fi
    if [ "$(gs get org.gnome.mutter overlay-key)" = "$MOD_OVERLAY_GET" ] \
        && [ "$(gs get org.gnome.shell.keybindings toggle-overview)" = "$MOD_TOGGLE_GET" ]; then
        pass "install.sh applies mod values"
    else
        fail "install.sh did not apply mod values"
    fi

    # The printed undo path must actually point at the uninstall script
    undo_hint="$(sed -n 's/^To undo, run: //p' <<<"$RUN_OUT" | head -1)"
    if [ -n "$undo_hint" ] && [ -x "$undo_hint" ]; then
        pass "install.sh prints an executable uninstall path"
    else
        fail "install.sh undo hint is not an executable path: $undo_hint"
    fi

    # Reinstall: the FIRST backup must never be overwritten
    cp "$backup_path" "$G_ROOT/backup.before-reinstall"
    run_tool "$install_sh"
    if [ "$RUN_RC" -eq 0 ] && cmp -s "$G_ROOT/backup.before-reinstall" "$backup_path"; then
        pass "reinstall keeps the first backup byte-for-byte"
    else
        fail "reinstall overwrote or broke the first backup (rc=$RUN_RC)"
    fi

    # Uninstall: faithful restore of backed-up per-user values, then cleanup
    run_tool "$uninstall_sh"
    if [ "$RUN_RC" -eq 0 ] \
        && [ "$(gs get org.gnome.mutter overlay-key)" = "'F13'" ] \
        && [ "$(gs get org.gnome.shell.keybindings toggle-overview)" = "['<Alt>F9']" ]; then
        pass "uninstall.sh restores original values from backup"
    else
        fail "uninstall.sh did not restore original values (rc=$RUN_RC): $RUN_OUT"
    fi
    if [ ! -f "$backup_path" ]; then
        pass "uninstall.sh removes backup after verified success"
    else
        fail "uninstall.sh left backup file behind after success"
    fi

    # Install must not claim success when setters did not apply
    gs set org.gnome.mutter overlay-key "'Super_L'"
    gs set org.gnome.shell.keybindings toggle-overview "['<Super_L>']"
    EXTRA_ENV=(SHIM_GET_STALE=1 SHIM_STALE_VALUE="'StaleKey'")
    run_tool "$install_sh"
    if [ "$RUN_RC" -ne 0 ] \
        && [ -f "$backup_path" ] \
        && ! grep -q "Installation Complete" <<<"$RUN_OUT"; then
        pass "install.sh reports failure and keeps backup when verification fails"
    else
        fail "install.sh claimed success despite failed verification (rc=$RUN_RC)"
    fi

    # Uninstall must keep the backup recoverable when a restore setter fails
    EXTRA_ENV=(SHIM_SET_FAIL=1)
    run_tool "$uninstall_sh"
    if [ "$RUN_RC" -ne 0 ] \
        && [ -f "$backup_path" ] \
        && ! grep -q "Uninstallation Complete" <<<"$RUN_OUT"; then
        pass "uninstall.sh reports failure and retains backup when restore fails"
    else
        fail "uninstall.sh claimed success despite failed restore (rc=$RUN_RC)"
    fi
    EXTRA_ENV=()

    # Missing backup: must refuse non-interactively, never clobber prefs silently
    rm -f "$backup_path"
    gs set org.gnome.mutter overlay-key "'F13'"
    gs set org.gnome.shell.keybindings toggle-overview "['<Alt>F9']"
    run_tool "$uninstall_sh" </dev/null
    if [ "$RUN_RC" -ne 0 ] \
        && [ "$(gs get org.gnome.mutter overlay-key)" = "'F13'" ] \
        && [ "$(gs get org.gnome.shell.keybindings toggle-overview)" = "['<Alt>F9']" ]; then
        pass "uninstall.sh without backup refuses non-interactively and leaves prefs untouched"
    else
        fail "uninstall.sh without backup clobbered prefs or exited 0 (rc=$RUN_RC)"
    fi

    # Missing backup + explicit --defaults: reset to schema defaults (via wrapper arg forwarding)
    run_tool "$run_wrapper" --defaults </dev/null
    if [ "$RUN_RC" -eq 0 ] \
        && [ "$(gs get org.gnome.mutter overlay-key)" = "'Super_L'" ] \
        && [ "$(gs get org.gnome.shell.keybindings toggle-overview)" = "['Super_L']" ]; then
        pass "run-uninstall.sh --defaults resets to GNOME defaults"
    else
        fail "run-uninstall.sh --defaults failed (rc=$RUN_RC): $RUN_OUT"
    fi

    # Poisoned legacy backup (pre-fix reinstall captured the mod's own values):
    # must refuse non-interactively; --defaults recovers to GNOME defaults.
    cat > "$backup_path" <<'BK'
# Ubuntu Super Key Mod - Backup
# Created: legacy poisoned backup
overlay-key=''
toggle-overview=['<Ctrl>Super_L']
BK
    run_tool "$uninstall_sh" </dev/null
    if [ "$RUN_RC" -ne 0 ] && [ -f "$backup_path" ]; then
        pass "uninstall.sh refuses poisoned legacy backup non-interactively"
    else
        fail "uninstall.sh accepted poisoned legacy backup (rc=$RUN_RC)"
    fi
    run_tool "$uninstall_sh" --defaults </dev/null
    if [ "$RUN_RC" -eq 0 ] \
        && [ "$(gs get org.gnome.mutter overlay-key)" = "'Super_L'" ] \
        && [ ! -f "$backup_path" ]; then
        pass "uninstall.sh --defaults recovers from poisoned backup and cleans up"
    else
        fail "uninstall.sh --defaults failed on poisoned backup (rc=$RUN_RC): $RUN_OUT"
    fi

    # Malformed backup (no parseable pairs): same consent gate as missing backup
    printf 'garbage line\nanother one\noverlay-key-without-value\n' > "$backup_path"
    run_tool "$uninstall_sh" </dev/null
    if [ "$RUN_RC" -ne 0 ]; then
        pass "uninstall.sh refuses malformed backup non-interactively"
    else
        fail "uninstall.sh silently defaulted on malformed backup (rc=$RUN_RC)"
    fi
    run_tool "$uninstall_sh" --defaults </dev/null
    if [ "$RUN_RC" -eq 0 ] \
        && [ "$(gs get org.gnome.shell.keybindings toggle-overview)" = "['Super_L']" ]; then
        pass "uninstall.sh --defaults recovers from malformed backup"
    else
        fail "uninstall.sh --defaults failed on malformed backup (rc=$RUN_RC): $RUN_OUT"
    fi

    # Partial backup (only overlay-key recorded): faithful restore of the known
    # key, explicit default reset for the unknown key, consent gate still applies
    printf 'overlay-key='"'"'F12'"'"'\n' > "$backup_path"
    run_tool "$uninstall_sh" </dev/null
    if [ "$RUN_RC" -ne 0 ]; then
        pass "uninstall.sh refuses partial backup non-interactively"
    else
        fail "uninstall.sh silently defaulted on partial backup (rc=$RUN_RC)"
    fi
    run_tool "$uninstall_sh" --defaults </dev/null
    if [ "$RUN_RC" -eq 0 ] \
        && [ "$(gs get org.gnome.mutter overlay-key)" = "'F12'" ] \
        && [ "$(gs get org.gnome.shell.keybindings toggle-overview)" = "['Super_L']" ]; then
        pass "uninstall.sh restores known key and defaults the unknown one"
    else
        fail "uninstall.sh partial-backup disposition wrong (rc=$RUN_RC): $RUN_OUT"
    fi

    # Typed GVariant round-trip (e.g. empty array with type annotation)
    gs set org.gnome.mutter overlay-key "'F13'"
    gs set org.gnome.shell.keybindings toggle-overview "@as []"
    run_tool "$install_sh"
    run_tool "$uninstall_sh"
    if [ "$RUN_RC" -eq 0 ] \
        && [ "$(gs get org.gnome.shell.keybindings toggle-overview)" = "@as []" ] \
        && [ "$(gs get org.gnome.mutter overlay-key)" = "'F13'" ]; then
        pass "round-trip preserves typed GVariant values exactly"
    else
        fail "typed GVariant round-trip lost fidelity (rc=$RUN_RC)"
    fi

    # CRLF line endings in backup (file edited/created on Windows) must still restore
    printf '# Ubuntu Super Key Mod - Backup\r\noverlay-key='"'"'F12'"'"'\r\ntoggle-overview=['"'"'<Alt>F9'"'"']\r\n' > "$backup_path"
    run_tool "$uninstall_sh"
    if [ "$RUN_RC" -eq 0 ] \
        && [ "$(gs get org.gnome.mutter overlay-key)" = "'F12'" ] \
        && [ "$(gs get org.gnome.shell.keybindings toggle-overview)" = "['<Alt>F9']" ]; then
        pass "uninstall.sh restores values from CRLF-formatted backup"
    else
        fail "uninstall.sh failed on CRLF backup (rc=$RUN_RC): $RUN_OUT"
    fi

    # run-source-linux.sh entry point forwards --defaults to uninstall
    gs set org.gnome.mutter overlay-key "'F13'"
    rm -f "$backup_path"
    run_tool "$entry_point" --uninstall --defaults </dev/null
    if [ "$RUN_RC" -eq 0 ] \
        && [ "$(gs get org.gnome.mutter overlay-key)" = "'Super_L'" ]; then
        pass "run-source-linux.sh forwards --defaults to uninstall"
    else
        fail "run-source-linux.sh did not forward --defaults (rc=$RUN_RC): $RUN_OUT"
    fi

    rm -rf "$G_ROOT"
    trap - EXIT
fi

# ─── ShellCheck (if available) ────────────────────────────────────

section "ShellCheck Validation"

if command -v shellcheck &>/dev/null; then
    for script in "${exec_scripts[@]}"; do
        if shellcheck "$PROJECT_ROOT/$script" 2>/dev/null; then
            pass "$(basename "$script") passes shellcheck"
        else
            fail "$(basename "$script") has shellcheck warnings"
        fi
    done
else
    echo "  SKIP: shellcheck not installed"
fi

# ─── Results ──────────────────────────────────────────────────────

echo ""
echo "=================================="
echo "  Test Results: $PASS passed, $FAIL failed ($TOTAL total)"
echo "=================================="

if [ "$FAIL" -gt 0 ]; then
    exit 1
fi
exit 0
