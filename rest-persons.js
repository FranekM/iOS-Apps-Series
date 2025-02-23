const { v4: uuidv4 } = require('uuid');
const fs = require('fs');
const utils = require('./utils');

const jsonFile = './json/persons.json';
const jsonFileCrednetials = './json/credentials.json';

function postCredentials(req, res) {
    console.log(`${new Date().toLocaleString()}: /credentials POST request from ${req.ip}`);

    const newCred = req.body;
    if (!newCred) {
        console.error('Invalid credentials');
        res.status(400).send('Invalid credentials.');
        return;
    }
    
    fs.readFile(jsonFileCrednetials, 'utf8', (err, data) => {
        if (err) {
            console.error('Error reading JSON file:', err);
            res.status(500).send('POST failed. Try again later.');
            return;
        }
        let credentialsDatabase = JSON.parse(data);
        if (credentialsDatabase) {
            credentialsDatabase.push(newCred);
            fs.writeFile(jsonFileCrednetials, JSON.stringify(credentialsDatabase, null, 4), (err) => {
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

function postLogin(req, res) {
    console.log(`${new Date().toLocaleString()}: /login POST request from ${req.ip}`);

    const newLogin = req.body;
    if (!newLogin) {
        console.error('Invalid login:');
        res.status(400).send('Invalid person.');
        return;
    }
    
    fs.readFile(jsonFile, 'utf8', (err, data) => {
        if (err) {
            console.error('Error reading JSON file:', err);
            res.status(500).send('POST failed. Try again later.');
            return;
        }
        let personDatabase = JSON.parse(data);
        if (personDatabase) {
            let person = personDatabase.find(p => p.email === newLogin.username && p.password === newLogin.password);
            if (person) {
                res.status(200).send('OK');
                console.log(`${new Date().toLocaleString()} Login successful`);
            } else {
                console.error('Invalid username or password')
                res.status(401).send('Invalid username or password.');
            }
        } else {
            console.error('Error parsing JSON file:', err);
            res.status(500).send('POST failed. Try again later.');
        }
    });
}

function postPerson(req, res) {
    console.log(`${new Date().toLocaleString()}: /persons POST request from ${req.ip}`);

    const newPerson = req.body;
    if (!newPerson) {
        console.error('Invalid person:', newPerson);
        res.status(400).send('Invalid person.');
        return;
    }
    
    fs.readFile(jsonFile, 'utf8', (err, data) => {
        if (err) {
            console.error('Error reading JSON file:', err);
            res.status(500).send('POST failed. Try again later.');
            return;
        }
        let personDatabase = JSON.parse(data);
        if (personDatabase) {
            personDatabase.push(newPerson);
            fs.writeFile(jsonFile, JSON.stringify(personDatabase, null, 4), (err) => {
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
    postCredentials,
    postPerson,
    postLogin
};