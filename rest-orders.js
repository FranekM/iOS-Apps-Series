const { v4: uuidv4 } = require('uuid');
const fs = require('fs');
const utils = require('./utils');

const jsonFile = './json/orders.json';

function getAllOrders(req, res) {
    console.log(`${new Date().toLocaleString()}: /orders GET request from ${req.ip}`);
    fs.readFile(jsonFile, 'utf8', (err, data) => {
        if (err) {
            res.status(500).send('GET failed. Try again later.');
            console.error('Error reading JSON file:', err);
            return;
        }
        let orderDatabase = JSON.parse(data);
        if (orderDatabase) {
            res.json(orderDatabase);
        } else {
            res.status(500).send('GET failed. Try again later.');
            console.error('Error parsing JSON file:', err);
        }
    });
}

function postOrder(req, res) {
    console.log(`${new Date().toLocaleString()}: /order POST request from ${req.ip}`);

    const newOrder = req.body;
    if (!newOrder) {
        console.error('Invalid order:', newOrder);
        res.status(400).send('Invalid order.');
        return;
    }
    
    fs.readFile(jsonFile, 'utf8', (err, data) => {
        if (err) {
            console.error('Error reading JSON file:', err);
            res.status(500).send('POST failed. Try again later.');
            return;
        }
        let orderDatabase = JSON.parse(data);
        if (orderDatabase) {
            orderDatabase.push(newOrder);
            fs.writeFile(jsonFile, JSON.stringify(orderDatabase, null, 4), (err) => {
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


const OrderStatus = Object.freeze({
    PENDING:          { value: 'Pending',          nextStatus: 'Processing',       order: 1 },
    PROCESSING:       { value: 'Processing',       nextStatus: 'Shipped',          order: 2 },
    SHIPPED:          { value: 'Shipped',          nextStatus: 'In Transit',       order: 3 },
    IN_TRANSIT:       { value: 'In Transit',       nextStatus: 'Out for Delivery', order: 4 },
    OUT_FOR_DELIVERY: { value: 'Out for Delivery', nextStatus: 'Delivered',        order: 5 },
    DELIVERED:        { value: 'Delivered',        nextStatus: 'Completed',        order: 6 },
    RETURNED:         { value: 'Returned',         nextStatus: 'Completed',        order: 7 },
    CANCELLED:        { value: 'Cancelled',        nextStatus: 'Cancelled',        order: 10 },
    COMPLETED:        { value: 'Completed',        nextStatus: 'Completed',        order: 20 },
    FAILED:           { value: 'Failed',           nextStatus: 'Failed',           order: 40 }
});

function currentStatus(order) {
    var statString = order.statusHistory.reduce((a, b) => a.order > b.order ? a : b).status;
    return Object.values(OrderStatus).find((stat) => stat.value === statString);
}

function updateOrdersStatuses() {

    fs.readFile(jsonFile, 'utf8', (err, data) => {
        if (err) {
            console.error('Error reading JSON file:', err);
            return;
        }
        let orderDatabase = JSON.parse(data);
        if (orderDatabase) {
            orderDatabase.forEach((order) => {
                const immutableStatuses = [
                    OrderStatus.CANCELLED, 
                    OrderStatus.COMPLETED, 
                    OrderStatus.FAILED
                ];
                const currStat = currentStatus(order);
                if (!immutableStatuses.includes(currStat)) {
                    var nextStat = currStat.nextStatus;
                    var rand = Math.random();
                    if (rand <= 0.02) {
                        // 2% chance to set status to FAILED
                        nextStat = OrderStatus.FAILED.value;
                    } else if (rand <= 0.1) {
                        // 10% chance to set status to CANCELLED
                        nextStat = OrderStatus.CANCELLED.value;
                    }
                    // Update order status
                    order.statusHistory.push({ 
                        id: uuidv4(),
                        status: nextStat, 
                        date: utils.unixToswiftTimestamp(Date.now())
                    });
                    console.log(`Order ${order.id} status updated to ${nextStat}`);
                }
            });
            fs.writeFile(jsonFile, JSON.stringify(orderDatabase, null, 4), (err) => {
                if (err) {
                    console.error('Error writing JSON file:', err);
                }
            });
        } else {
            console.error('Error parsing JSON file:', err);
        }
    });
}

module.exports = {
    getAllOrders,
    postOrder,
    updateOrdersStatuses
};