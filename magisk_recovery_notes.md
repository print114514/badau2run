# Magisk Recovery Mode Notes

## Steps

1. Dump original `recovery.img` using `payloads/stage1_extract.sh`.
2. Copy `recovery.img` to phone.
3. Magisk App -> Install -> Select and Patch a File.
4. Select `recovery.img`.
5. Ensure **Recovery Mode** is enabled.
6. Transfer patched image back as `/data/local/tmp/patched_recovery2.img`.

## Expected Patch Log

~~~text
RAMDISK_SZ      [10538856]
RAMDISK_FMT     [gzip]
Patch ... [skip_initramfs] -> [want_initramfs]
Repack to boot image: [new-boot.img]
~~~

`Failed to patch` probing lines are normal if final output succeeds.

## Flash and Verify

~~~bash
/data/local/tmp/rt.sh "dd if=/data/local/tmp/patched_recovery2.img of=/dev/block/by-name/recovery bs=4096"
/data/local/tmp/rt.sh "sync"
/data/local/tmp/rt.sh "sha256sum /data/local/tmp/patched_recovery2.img /dev/block/by-name/recovery"
~~~

Hashes must match before rebooting.

## Trigger Recovery

~~~bash
/data/local/tmp/rt.sh "reboot recovery"
~~~

Alternative via `misc` BCB:

~~~bash
/data/local/tmp/rt.sh "dd if=/dev/zero of=/dev/block/by-name/misc bs=2048 count=1"
/data/local/tmp/rt.sh "printf 'boot-recovery' | dd of=/dev/block/by-name/misc bs=1 seek=0 conv=notrunc"
/data/local/tmp/rt.sh "sync"
/data/local/tmp/rt.sh "reboot"
~~~

## First-Time `su` Authorization

If `su` returns `Permission denied`:

1. Open Magisk App.
2. Superuser.
3. Manually add/grant Shell / ADB Shell.
4. Retry `su`.

## Crash Recovery

If SystemUI black-screens due to Xposed/LSPosed:

1. Power off ~10 seconds.
2. Boot and wait 30–60 seconds.
3. Repeat 2–3 times to trigger Magisk boot-failure protection.
4. Boot with modules disabled.
5. Remove offending module.
