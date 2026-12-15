#!/usr/bin/bash -x

source "$(dirname ${BASH_SOURCE[0]})"/../../scripts/test-lib.sh

TAR_FILE="out.tar"

# Define expected config path and values
RESOURCE_CONF_PATH_QM="usr/lib/systemd/system/qm.service.d/10-automotive.conf"
RESOURCE_CONF_PATH_QMC="usr/lib/systemd/system/qmc.service.d/10-automotive.conf"
EXPECTED_MEMORY_MAX="MemoryMax=100M"
EXPECTED_MEMORY_HIGH="MemoryHigh=80M"
EXPECTED_CPU_WEIGHT="CPUWeight=50"

# Update cleanup function parameters on each test artifact change
trap 'cleanup_path "$TAR_FILE" "$RESOURCE_CONF_PATH_QMC" "$RESOURCE_CONF_PATH_QM"' 'EXIT'

echo_log "Starting build..."
build --tar \
    --extend-define "tar_paths=['usr/lib/systemd/system']" \
    memory-limit-cpu-weight.aib.yml \
    "$TAR_FILE"
echo_log "Build completed, output: $TAR_FILE"

echo_log "Extracting $TAR_FILE..."
if tar tf "$TAR_FILE" "$RESOURCE_CONF_PATH_QMC" > /dev/null 2>&1; then
    RESOURCE_CONF_PATH="$RESOURCE_CONF_PATH_QMC"
else
    RESOURCE_CONF_PATH="$RESOURCE_CONF_PATH_QM"
fi
tar xvf "$TAR_FILE" "$RESOURCE_CONF_PATH" > /dev/null

assert_has_file "$RESOURCE_CONF_PATH"
assert_file_has_content "$RESOURCE_CONF_PATH" \
  "^$EXPECTED_MEMORY_MAX" \
  "^$EXPECTED_MEMORY_HIGH" \
  "^$EXPECTED_CPU_WEIGHT"

echo_pass "memory_limit and cpu_weight successfully verified in the QM image."
