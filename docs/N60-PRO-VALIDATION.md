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

The vendor `mtkhnat` module ignores the standard firewall flow-offloading
flags, so the dashboard previously reported acceleration as disabled while
`/sys/kernel/debug/hnat/hook_toggle` read `enabled` and the flow table held
accelerated entries. The detector now reads the vendor hook state and counts
`NAPT(` rows in `hnat_entry`, reporting **硬件加速** with the live flow count.
When the hook state cannot be read it falls back to **HNAT 待确认** instead of
guessing. No HNAT settings are modified. Generic firmware keeps its existing
detection.

TCP congestion control reads `tcp_congestion_control` (cubic on this build).
`tcp_available_congestion_control` contains only `reno cubic`, so the tile
says **CUBIC 默认** and the tooltip states that the kernel provides no BBR
module rather than implying BBR is merely switched off.

FullCone NAT previously followed `firewall.@defaults[0].fullcone` alone. On
this build `fw4 print` reports `nft_try_fullcone failed, disable fullcone
globally` because the 6.6 kernel has no nft fullcone expression and the image
only ships `kmod-ipt-fullconenat`. However this vendor tree also carries the
BCM conntrack patch, which exposes
`/proc/sys/net/netfilter/nf_conntrack_nat_mode` (default `1`) and makes UDP
masquerade full cone on its own. The tile therefore reports **已开启** with a
tooltip naming the kernel mechanism, and falls back to **未生效** only when no
mechanism is present. No `kmod-nft-fullcone` package exists in this tree and
none is needed for UDP.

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
