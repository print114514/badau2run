#!/system/bin/sh
# badau2run root command client
if [ "$#" -eq 0 ]; then
    echo "usage: rt <command>"
    exit 1
fi

CMD="$*"
rm -f /data/local/tmp/root_done /data/local/tmp/root_out.txt
printf '%s\n' "$CMD" > /data/local/tmp/root_cmd.sh

i=0
while [ $i -lt 10 ]; do
    if [ -f /data/local/tmp/root_done ]; then
        break
    fi
    sleep 1
    i=$((i+1))
done

if [ -f /data/local/tmp/root_out.txt ]; then
    cat /data/local/tmp/root_out.txt
else
    echo "timeout waiting for root command"
fi

rm -f /data/local/tmp/root_done
