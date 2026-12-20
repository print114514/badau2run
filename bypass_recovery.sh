#!/system/bin/sh
# badau2run: disable automatic recovery restoration
mount -o rw,remount /
[ -f /data/local/tmp/install-recovery.sh.bak ] || cp /system/bin/install-recovery.sh /data/local/tmp/install-recovery.sh.bak
printf '#!/system/bin/sh\nexit 0\n' > /system/bin/install-recovery.sh
chmod 755 /system/bin/install-recovery.sh
sync
