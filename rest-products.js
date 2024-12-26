const fs = require('fs');

const jsonFile = './json/data2.json';

function getAllProducts(req, res) {
    console.log(`${new Date().toLocaleString()}: /products GET request from ${req.ip}`);
    fs.readFile(jsonFile, 'utf8', (err, data) => {
        if (err) {
            res.status(500).send('GET failed. Try again later.');
            console.error('Error reading JSON file:', err);
            return;
        }
        let productDatabase = JSON.parse(data);
        if (productDatabase) {
            res.json(productDatabase);
        } else {
            res.status(500).send('GET failed. Try again later.');
            console.error('Error parsing JSON file:', err);
        }
    });
}

function postProduct(req, res) {
    console.log(`${new Date().toLocaleString()}: /product POST request from ${req.ip}`);

    const categoryId = req.query.categoryId;
    if (!categoryId) {
        console.error('Invalid category ID:', categoryId);
        res.status(400).send('Invalid category ID.');
        return;
    }

    const newProduct = req.body;
    if (!newProduct) {
        console.error('Invalid product:', newProduct);
        res.status(400).send('Invalid product.');
        return;
    }

    fs.readFile(jsonFile, 'utf8', (err, data) => {
        if (err) {
            console.error('Error reading JSON file:', err);
            res.status(500).send('POST failed. Try again later.');
            return;
        }

        let productDatabase = JSON.parse(data);
        if (productDatabase) {
            productDatabase.forEach((category) => {
                if (category.id.toLowerCase() === categoryId.toLowerCase()) {
                    category.products.push(newProduct);
                }
            });
            fs.writeFile(jsonFile, JSON.stringify(productDatabase, null, 4), (err) => {
                if (err) {
                    console.error('Error writing JSON file:', err);
                    res.status(500).send('POST failed. Try again later.');
                    return;
                } 
                res.send('OK');
            });
        } else {
            console.error('Error parsing JSON file:', err);
            res.status(500).send('POST failed. Try again later.');
        }
    });
}

module.exports = {
    getAllProducts,
    postProduct
};