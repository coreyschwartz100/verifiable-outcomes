// Compiles both contracts with the deployed settings (solc 0.8.26, optimizer off, EVM cancun)
// and writes test/build.json for the Python scenario tests.
const solc = require('solc'); const fs = require('fs'); const path = require('path');
const root = path.join(__dirname, '..');
const files = ['MockUSDC.sol', 'VerifiableOutcomes.sol'];
const input = { language: 'Solidity',
  sources: Object.fromEntries(files.map(f => [f, { content: fs.readFileSync(path.join(root, 'contracts', f), 'utf8') }])),
  settings: { optimizer: { enabled: false }, evmVersion: 'cancun', outputSelection: { '*': { '*': ['abi', 'evm.bytecode.object'] } } } };
const findImports = p => { try { return { contents: fs.readFileSync(path.join(root, 'node_modules', p.replace('@openzeppelin/contracts@5.6.1/', '@openzeppelin/contracts/')), 'utf8') }; } catch (e) { return { error: 'not found ' + p }; } };
const out = JSON.parse(solc.compile(JSON.stringify(input), { import: findImports }));
(out.errors || []).forEach(e => console.log(e.severity, e.formattedMessage));
const r = {}; for (const f of files) for (const [n, c] of Object.entries(out.contracts[f] || {})) r[n] = { abi: c.abi, bin: c.evm.bytecode.object };
fs.writeFileSync(path.join(__dirname, 'build.json'), JSON.stringify(r)); console.log('built', Object.keys(r), solc.version());
