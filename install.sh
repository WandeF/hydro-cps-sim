#!/usr/bin/env bash
# Ubuntu 22.04/24.04 x86_64. Install only the Hydro-CPS command-line runtime.
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PARENT_DIR="$(dirname "$PROJECT_ROOT")"
VENV_DIR="$PROJECT_ROOT/.venv"
JOBS=2
DRY_RUN=0
UV_BIN="${UV_BIN:-uv}"
usage() {
  cat <<'EOF'
Usage: bash install.sh [options]
  --parent DIR    Clone dependencies here (default: project parent directory)
  --venv DIR      Python 3.10 virtual environment (default: project .venv)
  --jobs N        Parallel compiler jobs (default: 2)
  --dry-run       Show the installation plan without changing files
  -h, --help      Show help

Requires Ubuntu 22.04/24.04 x86_64, uv, network access and sudo.
Installs system build dependencies, builds the OpenPLC command-line runtime
and ns-3, and installs DHALSIM-epynet and Python dependencies with uv.
Existing repositories must use a pinned or supported historical revision.
Source edits are kept; generated OpenPLC build/driver files are refreshed.
Existing Python 3.10 virtual environments can be reused.
Set UV_BIN to the uv executable if it is outside PATH.
EOF
}
fail() { echo "[ERROR] $*" >&2; exit 1; }
value() { [[ $# -ge 2 && -n "$2" && "$2" != --* ]] || fail "Missing value for $1"; }
while (($#)); do
  case "$1" in
    --parent) value "$@"; PARENT_DIR="$2"; shift 2 ;;
    --venv) value "$@"; VENV_DIR="$2"; shift 2 ;;
    --jobs) value "$@"; JOBS="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) fail "Unknown option: $1" ;;
  esac
done
[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || fail '--jobs must be a positive integer'
PARENT_DIR="$(realpath -m "$PARENT_DIR")"
VENV_DIR="$(realpath -m "$VENV_DIR")"
EPYNET_URL=https://github.com/afmurillo/DHALSIM-epynet.git
EPYNET_REV=4cb24f3735f6f79d95b52a7cf71a8fcaaa5ed172
OPENPLC_URL=https://github.com/WandeF/OpenPLC_v3.git
OPENPLC_REV=64aa73e79692ec4a7ffd929e392b65e47eff6df8
NS3_URL=https://github.com/WandeF/ns-3-dev-git.git
NS3_REV=76771a9b5a04d02be0612ff7aac0a212ee20aae9
EPYNET="$PARENT_DIR/DHALSIM-epynet"
OPENPLC="$PARENT_DIR/OpenPLC_v3"
NS3="$PARENT_DIR/ns-3-dev-git"
printf 'Python 3.10 environment: %s\nDependency directory: %s\n' "$VENV_DIR" "$PARENT_DIR"
printf '%s @ %s\n' "$EPYNET_URL" "$EPYNET_REV" "$OPENPLC_URL" "$OPENPLC_REV" "$NS3_URL" "$NS3_REV"
if ((DRY_RUN)); then
  echo 'Plan: apt dependencies -> clone/reuse pinned repos -> uv/Python -> OpenPLC native libraries -> ns-3 -> installation checks'
  exit 0
fi
[[ $EUID -ne 0 ]] || fail 'Run as a normal user; privileged steps use sudo'
[[ $(uname -s) == Linux && $(uname -m) == x86_64 ]] || fail 'The bundled EPANET library requires Linux x86_64'
source /etc/os-release
[[ "$ID" == ubuntu && ( "$VERSION_ID" == 22.04 || "$VERSION_ID" == 24.04 ) ]] || fail 'Supported systems: Ubuntu 22.04 and 24.04'
# Fail before changing the system if an existing repository is incompatible.
check_repo() {
  local dir="$1" url="$2" rev="$3" legacy="${4:-$3}" origin actual
  if [[ -e "$dir" ]]; then
    [[ -d "$dir/.git" ]] || fail "$dir already exists and is not a Git checkout"
    origin="$(git -C "$dir" remote get-url origin)"
    [[ "${origin%.git}" == "${url%.git}" ]] || fail "Unexpected repository origin: $dir ($origin)"
    actual="$(git -C "$dir" rev-parse HEAD)"
    [[ "$actual" == "$rev" || "$actual" == "$legacy" ]] || fail "$dir is at a different revision; use a separate --parent directory"
  fi
}
check_repo "$EPYNET" "$EPYNET_URL" "$EPYNET_REV"
# These historical local revisions have identical runtime/build sources.
check_repo "$OPENPLC" "$OPENPLC_URL" "$OPENPLC_REV" 65901c1a89d4dbd767780d97805eef911f6ca7f5
check_repo "$NS3" "$NS3_URL" "$NS3_REV" 39a4dcf21f840614db193e3ae916c69885cb6a29
UV_BIN="$(command -v "$UV_BIN")" || fail 'Install uv first or set UV_BIN to its executable'
PYTHON_BIN="$VENV_DIR/bin/python"
if [[ -e "$VENV_DIR" ]]; then
  [[ -f "$VENV_DIR/pyvenv.cfg" && -x "$PYTHON_BIN" ]] || fail "Expected a virtual environment at $VENV_DIR"
  "$PYTHON_BIN" -c 'import sys; sys.exit(sys.prefix == sys.base_prefix or sys.version_info[:2] != (3, 10))' \
    || fail "Use a Python 3.10 virtual environment or select a new directory with --venv"
fi
sudo -v
sudo apt-get update
sudo apt-get install -y --no-install-recommends git ca-certificates build-essential \
  autoconf automake libtool pkg-config bison flex cmake ninja-build \
  python3 libasio-dev iproute2 iptables procps util-linux
mkdir -p "$PARENT_DIR"
clone_repo() {
  local dir="$1" url="$2" rev="$3"
  if [[ ! -d "$dir/.git" ]]; then
    # Publish the checkout only after a successful fetch, so retrying a failed
    # download never leaves an unusable dependency directory behind.
    (
      staging="$(mktemp -d "$PARENT_DIR/.hydro-clone.XXXXXX")"
      trap 'rm -rf -- "$staging"' EXIT
      git init -q "$staging"
      git -C "$staging" remote add origin "$url"
      git -C "$staging" fetch --depth 1 origin "$rev"
      git -C "$staging" checkout --detach FETCH_HEAD
      mv -T "$staging" "$dir"
    )
  fi
  # EtherCAT is the only OpenPLC submodule; it is not used by this runtime.
}
clone_repo "$EPYNET" "$EPYNET_URL" "$EPYNET_REV"
clone_repo "$OPENPLC" "$OPENPLC_URL" "$OPENPLC_REV"
clone_repo "$NS3" "$NS3_URL" "$NS3_REV"
# Protect shared compilation products against a concurrent run_all.
exec 8>"$NS3/.hydro-cps-run.lock"; flock -n 8 || fail 'ns-3 is in use'
exec 9>"$OPENPLC/.hydro-cps-run.lock"; flock -n 9 || fail 'OpenPLC is in use'
if [[ ! -e "$VENV_DIR" ]]; then
  "$UV_BIN" venv --python 3.10 "$VENV_DIR"
fi
"$UV_BIN" pip install --python "$PYTHON_BIN" -r "$PROJECT_ROOT/requirements.txt"
"$UV_BIN" pip install --python "$PYTHON_BIN" --no-deps -e "$EPYNET"
"$UV_BIN" pip check --python "$PYTHON_BIN"
# Build native components with the system toolchain.
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
unset PYTHONHOME PYTHONPATH CMAKE_PREFIX_PATH
(
  cd "$OPENPLC/utils/matiec_src"
  autoreconf -i
  ./configure
  make -j "$JOBS"
  cp iec2c "$OPENPLC/webserver/iec2c"
)
g++ "$OPENPLC/utils/st_optimizer_src/st_optimizer.cpp" -o "$OPENPLC/webserver/st_optimizer"
g++ -std=c++11 "$OPENPLC/utils/glue_generator_src/glue_generator.cpp" -o "$OPENPLC/webserver/core/glue_generator"
(
  cd "$OPENPLC/utils/libmodbus_src"
  ./autogen.sh
  ./configure
  make -j "$JOBS"
  sudo make install
)
cmake -S "$OPENPLC/utils/dnp3_src" -B "$OPENPLC/utils/dnp3_src/build-hydro" \
  -DCMAKE_BUILD_TYPE=Release -DDNP3_ALL=OFF -DWERROR=OFF
cmake --build "$OPENPLC/utils/dnp3_src/build-hydro" -j "$JOBS"
sudo cmake --install "$OPENPLC/utils/dnp3_src/build-hydro"
make -C "$OPENPLC/utils/snap7_src/build/linux" -j "$JOBS"
sudo make -C "$OPENPLC/utils/snap7_src/build/linux" install
sudo ldconfig
(
  cd "$OPENPLC/webserver/scripts"
  printf '\n' > ethercat
  bash change_hardware_layer.sh blank_linux
  bash compile_program.sh blank_program.st
)
(
  cd "$NS3"
  ./ns3 configure --build-profile=default --disable-examples --disable-tests \
    --disable-python-bindings --disable-sudo \
    '--enable-modules=core;network;internet;csma;bridge;tap-bridge;point-to-point'
  ./ns3 build -j "$JOBS"
)
"$PYTHON_BIN" - <<'PY'
from epynet.epanet2 import EPANET2
model = EPANET2()
# Upstream ENdeleteproject passes a pointer-to-pointer to a handle API.
# Use the C API directly for this short library-load smoke test.
import ctypes
model._lib.EN_deleteproject.argtypes = [ctypes.c_void_p]
if model._lib.EN_deleteproject(model.ph):
    raise SystemExit('EPANET project cleanup failed')
print('EPANET shared library loaded successfully.')
PY
(cd "$PROJECT_ROOT" && "$PYTHON_BIN" -m unittest discover -s tests)
printf '\nInstallation complete. From the project directory:\nsource %q\n' "$VENV_DIR/bin/activate"
if [[ "$PARENT_DIR" == "$(dirname "$PROJECT_ROOT")" ]]; then
  echo 'bash scripts/run_all.sh examples/c_town/baseline/config.yaml'
else
  printf 'Create a local baseline config with src.run.prepare_config and --dependency-parent %q (see README.md).\n' "$PARENT_DIR"
fi
