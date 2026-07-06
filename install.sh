#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="$PROJECT_DIR/.venv"

find_python() {
  for candidate in python3.12 python3.11 python3.10 python3; do
    if command -v "$candidate" >/dev/null 2>&1; then
      "$candidate" - <<'PY' >/dev/null 2>&1 && {
import sys
raise SystemExit(0 if sys.version_info >= (3, 10) else 1)
PY
        command -v "$candidate"
        return 0
      }
    fi
  done
  return 1
}

PYTHON_BIN="$(find_python || true)"
if [[ -z "$PYTHON_BIN" ]]; then
  cat >&2 <<'EOF'
Error: Python 3.10 or newer is required.

On macOS with Homebrew:
  brew install python@3.12

Then rerun:
  ./install.sh
EOF
  exit 1
fi

echo "Using Python: $PYTHON_BIN"
"$PYTHON_BIN" -m venv "$VENV_DIR"
"$VENV_DIR/bin/python" -m pip install --upgrade pip
"$VENV_DIR/bin/python" -m pip install xnat pydicom

chmod +x "$PROJECT_DIR/bin/xnat-dicom-download" "$PROJECT_DIR/bin/xnat-dicom-batch"

cat > "$PROJECT_DIR/env.sh" <<EOF
#!/usr/bin/env bash
export PATH="$PROJECT_DIR/bin:$VENV_DIR/bin:\$PATH"
export XNAT_DICOM_DOWNLOADER_HOME="$PROJECT_DIR"
EOF
chmod +x "$PROJECT_DIR/env.sh"

cat <<EOF

Install complete.

To use this tool in your current terminal:
  source "$PROJECT_DIR/env.sh"

Check:
  xnat-dicom-download --help

The bundled XNAT CLI is:
  "$VENV_DIR/bin/xnat"
EOF
