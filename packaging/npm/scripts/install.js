const fs = require('fs');
const path = require('path');
const https = require('https');
const http = require('http');
const crypto = require('crypto');
const { execFileSync } = require('child_process');

const pkg = require('../package.json');
const VERSION = process.env.GO_ANYTHING_VERSION || pkg.version;
const REPO = 'mohammedrefaat/go-anything';
const BIN_DIR = path.join(__dirname, '..', 'bin');

const TARGET_MAP = {
  'darwin:x64': { os: 'macOS', arch: 'x86_64', ext: 'tar.gz' },
  'darwin:arm64': { os: 'macOS', arch: 'arm64', ext: 'tar.gz' },
  'linux:x64': { os: 'Linux', arch: 'x86_64', ext: 'tar.gz' },
  'linux:arm64': { os: 'Linux', arch: 'arm64', ext: 'tar.gz' },
  'win32:x64': { os: 'Windows', arch: 'x86_64', ext: 'zip' }
};

function resolveTarget(platform, arch) {
  return TARGET_MAP[`${platform}:${arch}`] || null;
}

function buildArchiveName(version, target) {
  const cleanVersion = String(version).replace(/^v/, '');
  return `go-anything_${cleanVersion}_${target.os}_${target.arch}.${target.ext}`;
}

function escapePowerShellSingleQuoted(value) {
  // PowerShell's tokenizer treats ASCII apostrophes and the typographic
  // single quotes U+2018-U+201B as quote delimiters. Inside a single-quoted
  // string, each is escaped by doubling it.
  return String(value).replace(/['\u2018-\u201b]/g, (quote) => quote + quote);
}

function parseChecksum(checksumContent, archiveName) {
  for (const line of String(checksumContent).split(/\r?\n/)) {
    const match = line.trim().match(/^([a-fA-F0-9]{64})\s+(.+)$/);
    if (match && match[2] === archiveName) {
      return match[1].toLowerCase();
    }
  }
  return null;
}

function downloadFile(url, dest) {
  const client = url.startsWith('http://') ? http : https;
  return new Promise((resolve, reject) => {
    const file = fs.createWriteStream(dest);
    client.get(url, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        file.close();
        return downloadFile(res.headers.location, dest).then(resolve).catch(reject);
      }
      if (res.statusCode !== 200) {
        file.close();
        fs.unlink(dest, () => reject(new Error(`Failed to download ${url}: HTTP status ${res.statusCode}`)));
        return;
      }
      res.pipe(file);
      file.on('finish', () => file.close(resolve));
    }).on('error', (err) => {
      fs.unlink(dest, () => reject(err));
    });
  });
}

function computeSHA256(filePath) {
  const hash = crypto.createHash('sha256');
  hash.update(fs.readFileSync(filePath));
  return hash.digest('hex').toLowerCase();
}

async function install(options = {}) {
  const platform = options.platform || process.platform;
  const arch = options.arch || process.arch;
  const version = String(options.version || VERSION).replace(/^v/, '');
  const binDir = options.binDir || BIN_DIR;
  const baseUrl = options.baseUrl || `https://github.com/${REPO}/releases/download`;

  const target = resolveTarget(platform, arch);
  if (!target) {
    const msg = `[go-anything npm] Unsupported platform/architecture: ${platform}/${arch}. Compile from source: go install github.com/${REPO}/cmd/go-anything@v${version}`;
    console.warn(msg);
    return { installed: false, reason: 'unsupported_platform' };
  }

  const isWindows = platform === 'win32';
  const archiveName = buildArchiveName(version, target);
  const releaseURL = `${baseUrl}/v${version}/${archiveName}`;
  const checksumURL = `${baseUrl}/v${version}/checksums.txt`;

  if (!fs.existsSync(binDir)) {
    fs.mkdirSync(binDir, { recursive: true });
  }

  const tmpArchive = path.join(binDir, archiveName);
  const tmpChecksums = path.join(binDir, 'checksums.txt');

  console.log(`[go-anything npm] Installing go-anything v${version} for ${target.os}/${target.arch}...`);

  try {
    await downloadFile(releaseURL, tmpArchive);
    await downloadFile(checksumURL, tmpChecksums);

    const checksumContent = fs.readFileSync(tmpChecksums, 'utf-8');
    const localHash = computeSHA256(tmpArchive);
    const expectedHash = parseChecksum(checksumContent, archiveName);

    if (!expectedHash) {
      throw new Error(`SHA256 checksum for ${archiveName} not found in checksums.txt. Installation aborted.`);
    }
    if (localHash !== expectedHash) {
      throw new Error(`SHA256 checksum mismatch for ${archiveName}! Expected: ${expectedHash}, Actual: ${localHash}`);
    }
    console.log(`[go-anything npm] SHA-256 checksum verified: ${localHash}`);

    if (isWindows) {
      execFileSync('powershell', [
        '-NoProfile',
        '-Command',
        `Expand-Archive -LiteralPath '${escapePowerShellSingleQuoted(tmpArchive)}' -DestinationPath '${escapePowerShellSingleQuoted(binDir)}' -Force`
      ]);
    } else {
      execFileSync('tar', ['-xzf', tmpArchive, '-C', binDir]);
      const extractedBin = path.join(binDir, 'go-anything');
      if (fs.existsSync(extractedBin)) {
        fs.chmodSync(extractedBin, 0o755);
      }
      const cliShim = path.join(binDir, 'cli.js');
      if (fs.existsSync(cliShim)) {
        fs.chmodSync(cliShim, 0o755);
      }
    }

    if (fs.existsSync(tmpArchive)) fs.unlinkSync(tmpArchive);
    if (fs.existsSync(tmpChecksums)) fs.unlinkSync(tmpChecksums);

    console.log(`[go-anything npm] go-anything binary installed successfully to ${binDir}`);
    return { installed: true, archiveName, binDir };
  } catch (err) {
    if (fs.existsSync(tmpArchive)) fs.unlinkSync(tmpArchive);
    if (fs.existsSync(tmpChecksums)) fs.unlinkSync(tmpChecksums);
    console.error(`[go-anything npm] Automatic binary installation failed: ${err.message}`);
    console.error(`[go-anything npm] Fallback: go install github.com/${REPO}/cmd/go-anything@v${version}`);
    process.exitCode = 1;
    throw err;
  }
}

if (require.main === module) {
  install().catch(() => {
    process.exitCode = 1;
  });
}

module.exports = {
  TARGET_MAP,
  resolveTarget,
  buildArchiveName,
  parseChecksum,
  escapePowerShellSingleQuoted,
  computeSHA256,
  install
};
