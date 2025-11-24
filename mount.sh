#!/bin/bash
# filepath: /tmp/list_container_mounts.sh

set -e

echo "Listing mounts from all container namespaces..."

# Find all running container PIDs (docker, containerd, crio)
for pid in $(ps -eo pid,comm | grep -E 'containerd-shim|runc|dockerd|crio' | awk '{print $1}'); do
    # Find child processes (actual containers)
    children=$(pgrep -P $pid)
    for cpid in $children; do
        echo "==== Mounts for container PID: $cpid ===="
        # Use nsenter to enter the mount namespace and show mounts
        if [ -x /usr/bin/nsenter ]; then
            sudo nsenter -t $cpid -m cat /proc/mounts | grep pvc 
        else
            # Fallback: show from host (may not be accurate for containers)
            cat /proc/$cpid/mounts | grep pvc 
        fi  
        echo ""
    done
done

# If using containerd, you can also:
for pid in $(ls /proc/*/comm 2>/dev/null | xargs grep -l 'containerd-shim' | awk -F'/' '{print $3}'); do
    echo "==== Mounts for containerd-shim PID: $pid ===="
    sudo nsenter -t $pid -m cat /proc/mounts | grep pvc 
    echo ""
done

echo "Done."
