#!/usr/bin/bash -x

source "$(dirname "${BASH_SOURCE[0]}")"/../../scripts/test-lib.sh

IMG_NAME="out.img"
LOGIN_TIMEOUT=120

# Update cleanup function parameters on each test artifact change
trap 'cleanup_path "$IMG_NAME" ;
      stop_vm "$VM_PID"' \
    EXIT

echo_log "Starting build..."
build partition-absolute-size.aib.yml "$NO_CTR_NAME" "$IMG_NAME"
echo_log "Build completed, output: $IMG_NAME"

# Start the VM using the built AIB image
VM_PID=$(run_vm "$IMG_NAME")

# Wait until VM becomes available or fail fast
if ! wait_for_vm_up "$LOGIN_TIMEOUT"; then
    stop_vm "$VM_PID"
    exit 1
fi

QM_VAR_PATH="$(run_vm_command 'if test -d /var/qmc; then echo /var/qmc; else echo /var/qm; fi')"

# The difference between requested size and real size can be 1%
assert_block_partition_size /var 524288000 1
assert_block_partition_size "$QM_VAR_PATH" 314572800 1

assert_memory_partition_size /tmp 209715200 1
assert_memory_partition_size /dev/shm 104857600 1
