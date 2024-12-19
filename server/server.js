const fs = require('fs');
const https = require('https');
const express = require('express');
const app = express();

const port = 3000;

// Read the certificate and key files
const options = {
    key: fs.readFileSync('key.pem'),
    cert: fs.readFileSync('cert.pem')
};

let jsonData;
fs.readFile('data.json', 'utf8', (err, data) => {
    if (err) {
        console.error('Error reading JSON file:', err);
        return;
    }
    
    jsonData = JSON.parse(data);
});

// Define a route that responds to GET requests
app.get('/data', (req, res) => {
    if (jsonData) {
        res.json(jsonData);
    } else {
        res.status(500).send('Data not loaded. Try again later.');
    }
});

// Create and start the HTTPS server
https.createServer(options, app).listen(port, () => {
    console.log(`Secure server is running on https://localhost:${port}`);
});
