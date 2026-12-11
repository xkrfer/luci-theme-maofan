# N60 Pro / 237 validation

Validated on Netcore N60 Pro (512 MB RAM / 128 MB NAND), ImmortalWrt
24.10-SNAPSHOT r0-c7b9308, Linux 6.6.133, vendor MTK wireless driver.

## Confirmed

- Built the three architecture-independent IPKs from this fork and installed
  them on the device. Bootstrap remains installed as a fallback.
- `python3 scripts/check-js.py`, `node --test tests/core.test.mjs`,
  `python3 scripts/build-ipk.py`, and `python3 tests/check_packages.py` passed.
- All `tests/*.test.uc` passed with the device's ucode interpreter, including
  vendor-HNAT regression cases in `features.test.uc`.
- Ego Lite exercised login, the dashboard, light/dark mode, the connection
  dialog and protocol filter, and native LuCI interface/wireless pages.
- Captured desktop and 390px mobile views. Dashboard and native interface
  page had a 390px document width at the 390px viewport after layout settled.
- CPU/memory/storage, CPU and radio temperatures, vendor wireless overview,
  LAN link state and connection data were returned by the real device.
- Network, wireless, firewall and dae configuration checksums stayed unchanged.

## Compatibility correction

The vendor `mtkhnat` module was present, but neither standard firewall
flow-offloading flags nor TurboACC settings described its runtime state.
Previously the dashboard incorrectly reported acceleration as disabled.
It now reports **HNAT 待确认**, with a tooltip explaining that driver presence
does not establish whether hooks or individual flows are active. No HNAT
settings are modified. Generic firmware retains its existing detection.

## Limits and review

WAN was disconnected. External NAT probing, Bing wallpaper retrieval and
WAN traffic accuracy were not verified. The source-built three-package set
does not include the separately compiled optional maofan-stun binary; do not
claim STUN functionality from these checks. Empty data is not fabricated.
The collector is the installed dashboard service, not a temporary test server.

Screenshots are retained locally for user review, not committed (they contain
device/network details). User visual approval remains pending.

## Rollback

The device's previous LuCI config and config archive are in
`/root/maofan-before/`. To revert only theme selection, choose Bootstrap in
LuCI or restore that saved LuCI config. Do not restore the entire network
configuration merely to switch themes. The original theme stays installed.
