#!/bin/bash

## ----------------
## Install patroni
## ----------------

export DEBIAN_FRONTEND=noninteractive
set -ex

VENV_PATH="/opt/patroni/venv"
BUILD_PACKAGES=(python3-venv python3-dev libpq-dev git gcc)

# 1. Update and upgrade existing OS packages to patch base CVEs
apt-get update && apt-get upgrade -y

# 2. Install only minimal build tools (no frozen python3-* apt libraries)
apt-get install -y --no-install-recommends "${BUILD_PACKAGES[@]}"

# 3. Create the virtual environment and upgrade core packaging tools
python3 -m venv "$VENV_PATH"
"$VENV_PATH/bin/pip" install --no-cache-dir --upgrade pip setuptools wheel

# 4. Install Patroni and optional extras via pip
if [ "$DEMO" != "true" ]; then
    EXTRAS=",etcd,consul,zookeeper,aws"
    "$VENV_PATH/bin/pip" install --no-cache-dir \
        protobuf \
        "git+https://github.com/zalando/pg_view.git@master#egg=pg-view"
else
    EXTRAS=""
fi

"$VENV_PATH/bin/pip" install --no-cache-dir \
    six \
    pystache \
    "patroni[kubernetes$EXTRAS]==$PATRONIVERSION"

# 5. Strip test files from the venv dynamically (no hardcoded Python version)
SITE_PACKAGES=$("$VENV_PATH/bin/python" -c "import site; print(site.getsitepackages()[0])")
find "$SITE_PACKAGES" -type d -name "tests" -print0 | xargs -0 rm -rf
find "$SITE_PACKAGES" -type f \( \
    -name 'test_*.py*' -o \
    -name 'unittest_*.py*' -o \
    -name '*_test.py' -o \
    -name '*_test.cpython*.pyc' \
\) -delete

# 6. Clean up build tools and apt caches
"$VENV_PATH/bin/pip" uninstall -y pip setuptools wheel

apt-get purge -y "${BUILD_PACKAGES[@]}"
apt-get autoremove -y
apt-get clean
rm -rf /var/lib/apt/lists/* \
       /var/cache/debconf/* \
       /root/.cache \
       /usr/share/doc \
       /usr/share/man \
       /usr/share/locale/?? \
       /usr/share/locale/??_?? \
       /usr/share/info
find /var/log -type f -exec truncate --size 0 {} \;
