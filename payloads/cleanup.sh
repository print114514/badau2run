#!/system/bin/sh
# badau2run: remove hooks and restore original scripts
rm -f /data/local/misc/Arun.zip
rm -f /data/local/tmp/root_cmd.sh
rm -f /data/local/tmp/root_out.txt
rm -f /data/local/tmp/root_done
rm -f /data/local/tmp/early_check.log
rm -f /data/local/tmp/.rec_reboot_count

mount -o rw,remount /

if [ -f /data/local/tmp/install-recovery.sh.bak ]; then
    cp /data/local/tmp/install-recovery.sh.bak /system/bin/install-recovery.sh
fi

if [ -f /data/local/tmp/autorun.sh.bak ]; then
    cp /data/local/tmp/autorun.sh.bak /system/bin/autorun.sh
fi

chmod 755 /system/bin/install-recovery.sh /system/bin/autorun.sh
sync
