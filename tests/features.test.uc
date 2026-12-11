'use strict';
import * as hostfs from 'fs';

// Run the production feature detector against controlled platform evidence.
let source = hostfs.readfile(ARGV[0] || 'packages/maofan-data/root/usr/share/maofan/snapshot.uc');
let start = index(source, 'function collect_features() {');
let end = index(source, 'let features = collect_features();');
if (start < 0 || end <= start) die('Feature detector not found');
let detector = substr(source, start, end - start);

function run_case(test) {
	let script = 'let cfg = { foreach: function(file, type, cb) { if (file == "firewall") cb(' + sprintf('%J', test.fw) + '); } };\n' +
		'let fs = { stat: function(path) { let paths = ' + sprintf('%J', test.stat || []) + '; return index(paths, path) >= 0 ? {} : null; }, ' +
		'readfile: function(path) { if (index(path, "hook_toggle") >= 0) return ' + sprintf('%J', test.hook) + '; ' +
		'if (index(path, "hnat_entry") >= 0) return ' + sprintf('%J', test.entries) + '; ' +
		'if (index(path, "nf_conntrack_nat_mode") >= 0) return ' + sprintf('%J', test.nat_mode) + '; return "cubic"; } };\n' +
		detector + '\nreturn collect_features();';
	let result = loadstring(script)();
	if (result.offload.mode !== test.mode || result.offload.enabled !== test.enabled)
		die('offload failed: ' + test.name);
	if (test.fc_configured != null && result.fullcone.configured !== test.fc_configured)
		die('fullcone configured failed: ' + test.name);
	if (test.fc_enabled != null && result.fullcone.enabled !== test.fc_enabled)
		die('fullcone enabled failed: ' + test.name);
}

// Generic firmware states.
run_case({ name: 'generic off', fw: {}, mode: 'off', enabled: false });

// Vendor driver present but the hook state is unreadable.
run_case({ name: 'vendor driver unreadable', fw: {}, stat: ['/sys/module/mtkhnat'], mode: 'unknown', enabled: null });

// Vendor hook enabled => real hardware acceleration.
run_case({ name: 'vendor hook enabled', fw: {}, stat: ['/sys/module/mtkhnat'], hook: 'enabled\n',
	entries: 'PPE_ID = 0\nNAPT(1): a\nNAPT(2): b\n', mode: 'hw', enabled: true });

// Vendor hook explicitly disabled.
run_case({ name: 'vendor hook disabled', fw: {}, stat: ['/sys/module/mtkhnat'], hook: 'disabled\n', mode: 'off', enabled: false });

// FullCone: requested but fw4 has no nft fullcone support.
run_case({ name: 'fullcone unsupported', fw: { fullcone: '1' }, stat: ['/sbin/fw4'],
	mode: 'off', enabled: false, fc_configured: true, fc_enabled: false });

// FullCone: fw4 with the nft module loaded.
run_case({ name: 'fullcone fw4 active', fw: { fullcone: '1' }, stat: ['/sbin/fw4', '/sys/module/nft_fullcone'],
	mode: 'off', enabled: false, fc_configured: true, fc_enabled: true });

// FullCone: legacy iptables build with the module loaded.
run_case({ name: 'fullcone fw3 active', fw: { fullcone: '1' }, stat: ['/sys/module/xt_FULLCONENAT'],
	mode: 'off', enabled: false, fc_configured: true, fc_enabled: true });


// FullCone: vendor kernel nat_mode provides UDP full cone without nft-fullcone.
run_case({ name: 'fullcone via kernel nat_mode', fw: { fullcone: '1' }, stat: ['/sbin/fw4'], nat_mode: '1\n',
	mode: 'off', enabled: false, fc_configured: true, fc_enabled: true });

print('PASS: acceleration and FullCone evidence states\n');
