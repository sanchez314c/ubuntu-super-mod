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
    "$PROJECT_ROOT/run-source-linux.sh" \
    "$PROJECT_ROOT/run-source-mac.sh"; do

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
    "run-source-mac.sh"
    "run-source-windows.bat"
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
    "run-source-mac.sh"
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

if grep -q "overlay-key 'Super_L'" "$uninstall"; then
    pass "uninstall.sh restores overlay-key to Super_L"
else
    fail "uninstall.sh missing overlay-key restoration"
fi

if grep -q "gsettings reset" "$uninstall"; then
    pass "uninstall.sh resets toggle-overview"
else
    fail "uninstall.sh missing toggle-overview reset"
fi

# Verify no source command (security: previously sourced backup file)
if grep -q "^[[:space:]]*source " "$uninstall"; then
    fail "uninstall.sh still sources external file (security risk)"
else
    pass "uninstall.sh does not source external files"
fi

# ─── Entry Point Script Logic ────────────────────────────────────

section "Entry Point Script Logic"

linux_entry="$PROJECT_ROOT/run-source-linux.sh"

if grep -q "gsettings" "$linux_entry"; then
    pass "run-source-linux.sh checks for gsettings"
else
    fail "run-source-linux.sh missing gsettings check"
fi

if grep -q "\-\-help\|\-h" "$linux_entry"; then
    pass "run-source-linux.sh supports --help flag"
else
    fail "run-source-linux.sh missing --help support"
fi

if grep -q "\-\-uninstall\|\-u" "$linux_entry"; then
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

help_output=$("$PROJECT_ROOT/run-source-mac.sh" --help 2>&1) || true
if echo "$help_output" | grep -qi "usage\|options\|help"; then
    pass "run-source-mac.sh --help produces usage text"
else
    fail "run-source-mac.sh --help produces no usage text"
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
