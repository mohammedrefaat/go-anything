const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const http = require('node:http');
const os = require('node:os');

const {
  resolveTarget,
  buildArchiveName,
  parseChecksum,
  escapePowerShellSingleQuoted,
  install
} = require('../scripts/install');

test('resolveTarget maps supported platforms to GoReleaser asset names', () => {
  assert.deepEqual(resolveTarget('linux', 'x64'), { os: 'Linux', arch: 'x86_64', ext: 'tar.gz' });
  assert.deepEqual(resolveTarget('linux', 'arm64'), { os: 'Linux', arch: 'arm64', ext: 'tar.gz' });
  assert.deepEqual(resolveTarget('darwin', 'x64'), { os: 'macOS', arch: 'x86_64', ext: 'tar.gz' });
  assert.deepEqual(resolveTarget('darwin', 'arm64'), { os: 'macOS', arch: 'arm64', ext: 'tar.gz' });
  assert.deepEqual(resolveTarget('win32', 'x64'), { os: 'Windows', arch: 'x86_64', ext: 'zip' });
});

test('resolveTarget rejects unsupported architectures including win32/arm64', () => {
  assert.equal(resolveTarget('win32', 'arm64'), null);
  assert.equal(resolveTarget('linux', 'ia32'), null);
  assert.equal(resolveTarget('freebsd', 'x64'), null);
});

test('buildArchiveName matches GoReleaser template', () => {
  const target = resolveTarget('linux', 'x64');
  assert.equal(buildArchiveName('v1.1.6', target), 'go-anything_1.1.6_Linux_x86_64.tar.gz');
  assert.equal(buildArchiveName('1.1.6', target), 'go-anything_1.1.6_Linux_x86_64.tar.gz');
});

test('parseChecksum matches exact archive filename', () => {
  const content = [
    'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa  go-anything_1.1.6_Linux_arm64.tar.gz',
    'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB  go-anything_1.1.6_Linux_x86_64.tar.gz'
  ].join('\n');
  assert.equal(
    parseChecksum(content, 'go-anything_1.1.6_Linux_x86_64.tar.gz'),
    'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb'
  );
  assert.equal(parseChecksum(content, 'missing.tar.gz'), null);
});

test('escapePowerShellSingleQuoted doubles apostrophes in Windows paths', () => {
  assert.equal(
    escapePowerShellSingleQuoted("C:\\Users\\O'Brien\\bin"),
    "C:\\Users\\O''Brien\\bin"
  );
  assert.equal(
    escapePowerShellSingleQuoted("C:\\Users\\O\u2019Connor\\bin"),
    "C:\\Users\\O\u2019\u2019Connor\\bin"
  );
  assert.equal(
    escapePowerShellSingleQuoted("C:\\Users\\O\u2018Connor\\bin"),
    "C:\\Users\\O\u2018\u2018Connor\\bin"
  );
  assert.equal(
    escapePowerShellSingleQuoted("C:\\Users\\O\u201aConnor\\bin"),
    "C:\\Users\\O\u201a\u201aConnor\\bin"
  );
  assert.equal(
    escapePowerShellSingleQuoted("C:\\Users\\O\u201bConnor\\bin"),
    "C:\\Users\\O\u201b\u201bConnor\\bin"
  );
  assert.equal(escapePowerShellSingleQuoted("C:\\Users\\plain\\bin"), "C:\\Users\\plain\\bin");
});

test('install aborts fail-closed on checksum mismatch', async () => {
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'ga-npm-test-'));
  const server = http.createServer((req, res) => {
    if (req.url.endsWith('checksums.txt')) {
      res.writeHead(200);
      res.end('0000000000000000000000000000000000000000000000000000000000000000  go-anything_1.1.6_Linux_x86_64.tar.gz\n');
      return;
    }
    res.writeHead(200);
    res.end('not-a-real-tarball');
  });

  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();

  try {
    await assert.rejects(
      () => install({
        platform: 'linux',
        arch: 'x64',
        version: '1.1.6',
        binDir: tmpDir,
        baseUrl: `http://127.0.0.1:${port}`
      }),
      /checksum mismatch/i
    );
  } finally {
    process.exitCode = 0;
    server.close();
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }
});

test('package.json bin shim exists and version matches 1.1.6', () => {
  const pkg = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'package.json'), 'utf8'));
  assert.equal(pkg.version, '1.1.6');
  const binRel = pkg.bin['go-anything'];
  assert.ok(binRel, 'package.json must define bin.go-anything');
  assert.ok(fs.existsSync(path.join(__dirname, '..', binRel)), `bin shim ${binRel} must exist`);
  assert.ok(fs.existsSync(path.join(__dirname, '..', 'LICENSE')), 'LICENSE must exist in packaging/npm');
});
