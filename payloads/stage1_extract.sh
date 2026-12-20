#!/system/bin/sh
# badau2run stage1: dump original partitions
mkdir -p /data/local/tmp/rootdump
for p in boot recovery vbmeta_a misc; do
    dd if=/dev/block/by-name/$p of=/data/local/tmp/rootdump/$p.img bs=4096
done
chmod -R 777 /data/local/tmp/rootdump
sync
rm -f /data/local/misc/Arun.zip
