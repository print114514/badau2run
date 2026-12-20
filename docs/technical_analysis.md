# Technical Analysis: badau2run

## 1. Production Mode (`M` Mode)

Entering the factory/production menu and switching to `M` mode changes the boot security state after reboot.

Observed:

~~~text
ro.boot.verifiedbootstate = orange
ro.boot.selinux = permissive
ro.boot.veritymode = (empty)
getenforce = Permissive
~~~

Relevant `/proc/cmdline`:

~~~text
SECURITY=OFF
androidboot.selinux=permissive
androidboot.verifiedbootstate=orange
buildvariant=user
~~~

`vbmeta_a` starts with all `0x00` and has no `AVB0` header:

~~~bash
dd if=/dev/block/by-name/vbmeta_a bs=4096 count=1 2>/dev/null | hexdump -C -n 64
~~~

AVB is not effectively enforcing boot integrity in this state.

## 2. `autorun.sh` Root Execution Bug

Excerpt from `/system/bin/autorun.sh`:

~~~sh
file_directory=/data/local/misc
file_location=/tmp

sleep 5

busybox rm -rf $file_location/run.sh
if [ ! -f $file_directory/Arun.zip ]
then
    echo "warning $file_directory/Arun.zip not exist"
else
    echo "$file_directory/Arun.zip exist"
    busybox tar xvf $file_directory/Arun.zip -C $file_location
    if [ ! -f $file_location/run.sh ]
    then
        echo "error: $file_location/run.sh not exist"
        exit 1
    else
        chmod 777 $file_location/run.sh
        $file_location/run.sh
    fi
fi
busybox rm -rf $file_location/run.sh
exit
~~~

Root cause:

1. `autorun.sh` is launched by `init` as `root`.
2. `/data/local/misc` is `drwxrwxrwx shell shell`.
3. `Arun.zip` is extracted with `busybox tar xvf`, no signature/hash check.
4. `/tmp` is `tmpfs mode=777` without `noexec`.
5. `/tmp/run.sh` is executed directly as `root`.

## 3. Recovery Auto-Restoration

Original `/system/bin/install-recovery.sh` uses `applypatch` to verify recovery SHA1 and reconstruct it from `boot` + `/system/recovery-from-boot.p`.

Bypass by replacing `install-recovery.sh` with:

~~~sh
#!/system/bin/sh
exit 0
~~~

## 4. Boot Image Has No Ramdisk

Original `boot.img`:

~~~text
HEADER_VER      [1]
KERNEL_SZ       [17973760]
RAMDISK_SZ      [0]
SECOND_SZ       [0]
OS_VERSION      [9.0.0]
OS_PATCH_LEVEL  [2019-12]
PAGESIZE        [2048]
CMDLINE         [buildvariant=user]
KERNEL_FMT      [raw]
~~~

MStar/MBOOT does not load the external ramdisk added by Magisk boot patching. Patching `boot.img` does not activate Magisk. Patch `recovery.img` with **Recovery Mode** enabled.

## 5. Why Setuid `su` Fails

A setuid-root ARMv7 `su` at `/bootad/local/su` (`4755`) fails from `adb shell`:

~~~text
setgid: Operation not permitted
uid=2000(shell) gid=2000(shell)
~~~

Reason: `adbd` sets `PR_SET_NO_NEW_PRIVS`. Check:

~~~bash
grep -E "NoNewPrivs|CapBnd" /proc/self/status
~~~

## 6. Linux Rootfs glibc `su` Is Not Usable

`/mnt/vendor/linux_rootfs/openbox/bin/su` has setuid root, but:

- depends on `libcrypt.so.1`
- setting global `LD_LIBRARY_PATH` breaks Android Bionic commands
- `ld-linux.so.3 --library-path ...` drops setuid and reports `user root does not exist`

It is for the Linux rootfs environment, not Android shell escalation.

## 7. Toybox `dd` Limitation

~~~text
dd: conv option disabled
~~~

Use `dd ... bs=4096` followed by `sync`.

## 8. `Arun.zip` Packaging

`autorun.sh` uses `busybox tar xvf`. Create it with:

~~~bash
busybox tar -cvf /data/local/misc/Arun.zip run.sh
~~~

Archive root must contain `run.sh`, starting with `#!/system/bin/sh`.

## 9. Recovery Mode Magisk Limitations

After patching `recovery.img`:

- Magisk shows `Ramdisk: No`
- `Zygisk: Disabled`
- 32-bit Android 9

LSPosed/Xposed Edge hooking SystemUI can black-screen. Power-cycle 2–3 times to trigger Magisk boot-failure protection and disable modules.

## 10. Automatic Recovery Activation

`early_check.sh` is injected at the top of `autorun.sh`:

- If Magisk active: reset counter and continue boot.
- If inactive: increment counter and run `/system/bin/reboot recovery`.
- Stop after 4 consecutive failures to avoid bootloop.
