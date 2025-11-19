const express = require('express');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 8080;

// Serve runtime configuration
app.get('/config.js', (req, res) => {
  res.setHeader('Content-Type', 'application/javascript');
  const apiUrl = process.env.REACT_APP_API_URL || 'http://localhost:5000';
  console.log(`Config: API URL = ${apiUrl}`);
  res.send(`
    window.ENV_CONFIG = {
      REACT_APP_API_URL: '${apiUrl}'
    };
  `);
});

// Serve static files from the React build directory
app.use(express.static(path.join(__dirname, 'build')));

// Handle all routes by serving index.html (for React Router)
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'build', 'index.html'));
});

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
  console.log(`API URL configured: ${process.env.REACT_APP_API_URL || 'http://localhost:5000'}`);
});
