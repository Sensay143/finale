const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');

module.exports = (req, res) => {
  if (req.method !== 'POST') {
    return res.status(405).json({ stdout: '', stderr: 'Method not allowed' });
  }

  const code = (req.body && req.body.code) || '';
  const sourcePath = '/tmp/source.txt';
  const parserPath = path.join(process.cwd(), 'api', 'parser');

  try {
    fs.writeFileSync(sourcePath, code, 'utf8');
  } catch (err) {
    return res.status(500).json({ stdout: '', stderr: err.message });
  }

  exec(`"${parserPath}" < "${sourcePath}"`, { timeout: 3000 }, (err, stdout, stderr) => {
    if (err && !stderr && !stdout) {
      return res.status(200).json({ stdout: '', stderr: err.message });
    }
    res.status(200).json({ stdout, stderr });
  });
};