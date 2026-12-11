'use strict';
import * as hostfs from 'fs';

// Run the production feature detector against controlled platform evidence.
let source = hostfs.readfile(ARGV[0] || 'packages/maofan-data/root/usr/share/maofan/snapshot.uc');
let start = index(source, 'function collect_features() {');
let end = index(source, 'let features = collect_features();');
if (start < 0 || end <= start) die('Feature detector not found');
let detector = substr(source, start, end - start);
for (let test in [
	{ name: 'generic off', driver: false, fw: {}, mode: 'off', enabled: false },
	{ name: 'generic hardware', driver: false, fw: { flow_offloading_hw: '1' }, mode: 'hw', enabled: true },
	{ name: 'vendor driver with no UCI flag', driver: true, fw: {}, mode: 'unknown', enabled: null },
	{ name: 'vendor driver overrides unrelated software flag', driver: true, fw: { flow_offloading: '1' }, mode: 'unknown', enabled: null }
]) {
	let script = 'let cfg = { foreach: function(file, type, cb) { if (file == "firewall") cb(' + sprintf('%J', test.fw) + '); } };\n' +
		'let fs = { stat: function(path) { return ' + (test.driver ? '{}' : 'null') + '; }, readfile: function(path) { return "cubic"; } };\n' +
		detector + '\nreturn collect_features();';
	let result = loadstring(script)();
	if (result.offload.mode !== test.mode || result.offload.enabled !== test.enabled)
		die('Failed: ' + test.name);
}
print('PASS: generic and vendor HNAT evidence states\n');
