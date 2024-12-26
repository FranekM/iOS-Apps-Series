const fs = require('fs');
const https = require('https');
const express = require('express');
const cron = require('node-cron');
const bodyParser = require('body-parser');

const restProducts = require('./rest-products');
const restOrders = require('./rest-orders');

const app = express();
const port = 8080;


// Read the certificate and key files
const options = {
    key: fs.readFileSync('./cert/key.pem'),
    cert: fs.readFileSync('./cert/cert.pem')
};

app.use(bodyParser.json());

// HTTP GET
app.get('/products', restProducts.getAllProducts);
app.get('/orders', restOrders.getAllOrders);


// HTTP POST
app.post('/products', restProducts.postProduct);
app.post('/orders', restOrders.postOrder);


// cron job running every 5 minutes
cron.schedule('*/1 * * * *', restOrders.updateOrdersStatuses);


// Create and start the HTTPS server
https.createServer(options, app).listen(port, () => {
    console.log(`Secure server is running on https://localhost:${port}`);
});