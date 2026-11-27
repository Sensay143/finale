const express = require('express');
const fs = require('fs');
const path = require('path');
const { exec } = require('child_process');

const app = express();
const PORT = 3000;

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

app.post('/run', (req, res) => {
  const code = req.body.code || '';
  const sourcePath = path.join(__dirname, 'source.txt');

  try {
    fs.writeFileSync(sourcePath, code, 'utf8');
  } catch (writeErr) {
    return res.status(500).json({
      stdout: '',
      stderr: `Failed to write source.txt: ${writeErr.message}`
    });
  }

  // Executes using the exact input redirection command from your slide
  exec('parser.exe < source.txt', { cwd: __dirname, timeout: 3000 }, (err, stdout, stderr) => {
    if (err && !stderr && !stdout) {
      return res.json({ stdout: '', stderr: err.message });
    }
    res.json({ stdout, stderr });
  });
});

app.listen(PORT, () => {
  console.log(`Custom PL IDE running at http://localhost:${PORT}`);
});