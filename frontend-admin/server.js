const express = require('express');
const path = require('path');
const rateLimit = require('express-rate-limit');

const app = express();
const PORT = process.env.PORT || 8080;

// Rate limiter to prevent abuse
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Limit each IP to 100 requests per windowMs
  standardHeaders: true, // Return rate limit info in the `RateLimit-*` headers
  legacyHeaders: false, // Disable the `X-RateLimit-*` headers
  message: 'Too many requests from this IP, please try again later.'
});

// Apply rate limiter to all requests
app.use(limiter);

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
