# badau2run

**Hisense VIDAA TV Production-Mode Security Bypass & Local Privilege Escalation**

`badau2run` is a proof-of-concept local privilege escalation and persistence chain targeting Hisense VIDAA smart TVs on the MTK9652 / M7642 (MStar) platform.

## Metadata

| Field | Value |
|---|---|
| Exploit Name | `badau2run` |
| Class | Local Privilege Escalation (LPE) + Persistence |
| Platform | Hisense VIDAA TV, MTK9652 / M7642 (MStar) |
| Verified Device | Hisense 75U7G (`VIDAA_TV` / `U7G`) |
| OS | Android 9 / API 28, 32-bit (`armeabi-v7a`) |
| Kernel | `4.9.118+ armv8l` |
| Build Fingerprint | `Hisense/VIDAA_TV/MTK9652:9/PPR2.180905.006.A1/02.02.60.01:user/release-keys` |
| Software Version | `V0003.00.01A` |
| Security Patch | `2019-12-05` |
| CWE | CWE-732, CWE-829, CWE-693 |
| Suggested CVSS 3.1 | `AV:L/AC:L/PR:L/UI:N/S:U/C:H/I:H/A:H` (~7.8) |
| Disclosure | Private / Responsible Disclosure Pending |

## Summary

Switching the TV into production `M` mode through the factory/production menu disables multiple security boundaries after reboot:

- Bootloader unlocked: `ro.boot.verifiedbootstate=orange`
- Secure boot disabled: `SECURITY=OFF` in `/proc/cmdline`
- SELinux permissive: `androidboot.selinux=permissive`, `getenforce=Permissive`
- `vbmeta_a` is all `0x00` with no valid `AVB0` header
- ADB shell available as `uid=2000(shell)`

During boot, `/system/bin/autorun.sh` runs as `root` and executes `/data/local/misc/Arun.zip` (a tar archive) without signature or hash verification. Because `/data/local/misc` is `777 shell:shell` and `/tmp` is a `777` tmpfs without `noexec`, a `shell` user can drop a crafted tar archive, reboot the TV, and obtain `uid=0(root)` command execution.

The chain can be extended by:

1. Dumping original `boot`, `recovery`, and `vbmeta_a` images.
2. Disabling `/system/bin/install-recovery.sh` auto-restoration.
3. Flashing a Magisk Recovery-Mode patched `recovery.img`.
4. Injecting an early check into `autorun.sh` to reboot recovery up to 4 times when Magisk is inactive.
5. Keeping a fallback root command daemon (`rt.sh`).

## Attack Chain

~~~text
Production menu -> M mode -> reboot
        |
        v
SECURITY=OFF + SELinux Permissive + verifiedbootstate=orange + vbmeta all zero
        |
        v
ADB shell (uid=2000)
        |
        v
/data/local/misc (777) + /system/bin/autorun.sh (root)
-> extract Arun.zip -> /tmp/run.sh -> execute as root
        |
        +--> Dump original boot / recovery / vbmeta_a
        +--> Replace install-recovery.sh with exit 0
        +--> Flash Magisk Recovery-Mode patched recovery.img
        +--> Inject early_check.sh into autorun.sh
        |
        v
Persistent Magisk root + fallback rt.sh root command channel
~~~

## Repository Layout

~~~text
badau2run/
├── README.md
├── LICENSE
├── advisory.md
├── docs/
│   ├── technical_analysis.md
│   ├── disclosure_timeline.md
│   └── magisk_recovery_notes.md
└── payloads/
    ├── stage1_extract.sh
    ├── root_daemon.sh
    ├── rt.sh
    ├── bypass_recovery.sh
    ├── early_check.sh
    └── cleanup.sh
~~~

## Payloads

| File | Purpose |
|---|---|
| `payloads/stage1_extract.sh` | Dump original `boot`, `recovery`, `vbmeta_a`, `misc` |
| `payloads/root_daemon.sh` | Persistent root command polling daemon packed as `Arun.zip` |
| `payloads/rt.sh` | Client to send root commands from `adb shell` |
| `payloads/bypass_recovery.sh` | Disable automatic recovery restoration |
| `payloads/early_check.sh` | Detect Magisk at boot; trigger `reboot recovery` up to 4 times |
| `payloads/cleanup.sh` | Remove hooks and restore original scripts |

## Quick Start (Authorized Devices Only)

1. Switch TV to production `M` mode and reboot.
2. Verify SELinux `Permissive`, `verifiedbootstate=orange`, `SECURITY=OFF`.
3. Pack `stage1_extract.sh` as `/data/local/misc/Arun.zip`, reboot, dump partitions.
4. Back up images off-device.
5. Deploy `root_daemon.sh`, verify `rt.sh id`.
6. Run `bypass_recovery.sh` via `rt.sh`.
7. Patch `recovery.img` in Magisk with **Recovery Mode**, flash it, run `reboot recovery`.
8. Inject `early_check.sh` into `autorun.sh`.

## Limitations

- `adbd` uses `no_new_privs`; setuid `su` does not elevate from ADB shell.
- Linux rootfs glibc `su` is incompatible with Android Bionic.
- Toybox `dd` does not support `conv=fsync`; use `bs=4096` + `sync`.
- `Arun.zip` must be a tar archive created with `busybox tar -cvf`.
- Original `boot.img` has `RAMDISK_SZ=0`; Magisk must use Recovery Mode on `recovery.img`.
- 32-bit Android 9 + Recovery Mode Magisk reports `Zygisk: Disabled`.
- LSPosed/Xposed Edge hooking SystemUI can black-screen; power-cycle 2–3 times to trigger Magisk boot-failure protection.
- Normal reboot may lose Recovery-Mode Magisk activation; `early_check.sh` handles automatic recovery reboot with a 4-attempt limit.

## Disclaimer

For authorized security research, vulnerability reproduction, and remediation verification only. Do not use against devices you do not own or have permission to test. Flashing can brick the device. Back up original partitions and scripts first.
