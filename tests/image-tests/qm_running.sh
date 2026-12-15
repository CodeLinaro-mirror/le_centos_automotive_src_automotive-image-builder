#!/bin/bash

echo "[qm] Checking QM service and command execution..."

if rpm -q qmc >/dev/null 2>&1; then
    qm_service=qmc.service
else
    qm_service=qm.service
fi

for ((attempt = 0; attempt < 30; attempt++)); do
    if systemctl is-enabled --quiet "$qm_service" &&
        systemctl is-active --quiet "$qm_service" &&
        qmc exec systemctl is-active --quiet basic.target; then
        echo "[qm] PASS: QM is active and accepting commands."
        exit 0
    fi
    sleep 1
done

echo "[qm] FAIL: QM was not enabled, active, and accepting commands within 30 seconds."
systemctl status "$qm_service" --no-pager || true
journalctl --boot --unit="$qm_service" --no-pager || true
exit 1
