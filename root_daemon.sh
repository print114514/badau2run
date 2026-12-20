#!/system/bin/sh
# badau2run fallback root command polling daemon
(
while true; do
    if [ -f /data/local/tmp/root_cmd.sh ]; then
        cp /data/local/tmp/root_cmd.sh /data/local/tmp/.root_cmd_run.sh 2>/dev/null
        rm -f /data/local/tmp/root_cmd.sh
        {
            echo "=== root $(date 2>/dev/null) ==="
            /system/bin/sh /data/local/tmp/.root_cmd_run.sh 2>&1
            echo "[exit:$?]"
        } > /data/local/tmp/root_out.txt 2>&1
        chmod 666 /data/local/tmp/root_out.txt 2>/dev/null
        touch /data/local/tmp/root_done
        chmod 666 /data/local/tmp/root_done 2>/dev/null
        rm -f /data/local/tmp/.root_cmd_run.sh
    fi
    sleep 1
done
) </dev/null >/dev/null 2>&1 &
sync
