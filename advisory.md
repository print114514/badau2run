# Security Advisory: badau2run

## Title

Hisense VIDAA TV Production-Mode Security Bypass and `autorun.sh` Local Privilege Escalation

## Identifier

- Advisory ID: `badau2run-advisory-01`
- Vendor: Hisense
- Product: VIDAA Smart TV (MTK9652 / M7642 / MStar)
- Verified Model: 75U7G (`VIDAA_TV` / `U7G`)
- CWE: CWE-732, CWE-829, CWE-693
- CVSS 3.1: `AV:L/AC:L/PR:L/UI:N/S:U/C:H/I:H/A:H` (~7.8)

## Affected Versions

- Firmware: `V0003.00.01A`
- Build: `Hisense/VIDAA_TV/MTK9652:9/PPR2.180905.006.A1/02.02.60.01:user/release-keys`
- Android: 9 / API 28
- Kernel: `4.9.118+ armv8l`
- Security Patch: `2019-12-05`

Other VIDAA / MStar MT9652 firmware with similar production-mode behavior and `autorun.sh` logic may also be affected.

## Description

Switching the TV into production `M` mode disables or neutralizes multiple security boundaries:

- Bootloader reported unlocked (`verifiedbootstate=orange`)
- Secure boot disabled (`SECURITY=OFF`)
- SELinux permissive
- `vbmeta_a` cleared to all zero bytes
- ADB shell enabled

In this state, `/system/bin/autorun.sh` extracts `/data/local/misc/Arun.zip` (tar archive) to `/tmp/run.sh` and executes it as `root` during boot. Because `/data/local/misc` is world-writable and no signature check is performed, any `shell` user can gain root code execution after reboot.

## Impact

- Local `shell` to `uid=0(root)` code execution after reboot.
- Read/write access to `boot`, `recovery`, `system`, and other block devices.
- Disable automatic recovery restoration.
- Persistent Magisk Recovery-Mode installation and fallback root command channel.

## Attack Prerequisites

- Physical/local access and/or ADB debugging enabled.
- Ability to switch TV to production `M` mode through the factory/production menu.

## Mitigation

- Restore AVB / `vbmeta`, `SECURITY=ON`, and SELinux `Enforcing` when leaving production mode.
- Restrict `/data/local/misc` to `root:root 0700`.
- Remove or signature-verify `autorun.sh` + `Arun.zip` in retail firmware.
- Mount `/tmp` with `noexec`.
- Protect `install-recovery.sh` and `recovery-from-boot.p` from tampering.
- Require authenticated/signed service tooling for production mode.

## Disclosure

- Status: Private / Responsible Disclosure Pending
- Public release: After vendor response or disclosure deadline
