#!/system/bin/sh
# badau2run: auto recovery activation check
LOG=/data/local/tmp/early_check.log
COUNT_FILE=/data/local/tmp/.rec_reboot_count
MAX_TRIES=4

touch "$LOG" 2>/dev/null
chmod 666 "$LOG" 2>/dev/null
exec > "$LOG" 2>&1

echo "=== $(date 2>/dev/null) badau2run check ==="
id

magisk_ok=0
i=0
while [ $i -lt 3 ]; do
    if mount 2>/dev/null | grep -qi magisk; then magisk_ok=1; break; fi
    if [ -d /sbin/.magisk ] || [ -d /debug_ramdisk/.magisk ] || [ -d /dev/.magisk ]; then magisk_ok=1; break; fi
    if ps -A 2>/dev/null | grep -i "[m]agiskd"; then magisk_ok=1; break; fi
    sleep 1
    i=$((i+1))
done

echo "magisk_ok=$magisk_ok"

if [ "$magisk_ok" = "1" ]; then
    rm -f "$COUNT_FILE"
    chmod 666 "$LOG" 2>/dev/null
    exit 0
fi

cnt=$(cat "$COUNT_FILE" 2>/dev/null)
case "$cnt" in ""|*[!0-9]*) cnt=0 ;; esac

if [ "$cnt" -lt "$MAX_TRIES" ]; then
    cnt=$((cnt+1))
    echo "$cnt" > "$COUNT_FILE"
    sync
    echo "no magisk, reboot recovery ($cnt/$MAX_TRIES)"
    chmod 666 "$LOG" 2>/dev/null
    sync
    /system/bin/reboot recovery
    exit 0
fi

echo "max tries reached, continue normal boot"
chmod 666 "$LOG" 2>/dev/null
exit 0
