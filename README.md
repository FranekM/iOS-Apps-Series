# iOS Apps Series

This repository contains a series of iOS applications written in Swift (UIKit). Each task lives in its own branch. Some of the branches build on one another and together form an online store project with an admin panel (an iOS app plus a Node.js server).

This is a university project.

## Branch Overview

| Branch | Scope | Relationship |
|---|---|---|
| `task_1_calc` | Calculator | Standalone |
| `task_2_todolist` | To-do list | Standalone |
| `task_3_shoppinglist` | Shopping list and cart (Core Data) | Standalone |
| `task_4_network_server` | Node.js server (REST API) | Standalone (backend) |
| `taks_4_network` | Shopping app connected to the server | Extends `task_3_shoppinglist`, uses the server from `task_4_network_server` |
| `task_5_oauth` | Account registration and OAuth login (Google, GitHub) | Extends the app and the server |
| `task_6_stripe` | Stripe payments (mock) | Extends the previous branches |
| `task_7_tests_calc` | Calculator unit tests | Extends `task_1_calc` |


---

## task_1_calc: Calculator

A basic calculator.

- The interface scales to different screen sizes (iPhone and iPad).
- Supported orientations: all on iPad; portrait and both landscape orientations on iPhone.

## task_2_todolist: To-Do List

A task list application.

- Add tasks
- Delete tasks
- Rename tasks
- Change task status

## task_3_shoppinglist: Shopping List

A local shopping application backed by Core Data.

- Browse products stored in Core Data
- Add products to the cart
- Cart management:
  - Clear the cart
  - Change product quantities
  - Place an order with a confirmation popup

## task_4_network_server: Node.js Server

A server with a limited REST API and no database. All data is stored in JSON files.

API features:

- Place orders
- View orders
- Fetch the offer (product list)
- Add new products

## taks_4_network: App Connected to the Server

An extension of `task_3_shoppinglist` that communicates with the server from `task_4_network_server`.

- The app fetches data from the server and stores it in Core Data
- Adding a new product, including:
  - Name
  - Description
  - Number of units in stock
  - Specification: any number of key-value pairs
- Order history view

## task_5_oauth: Registration and Login

Adds user accounts based on OAuth.

- Account registration
- Login with a Google account
- Login with a GitHub account
- Login data and access tokens are stored on the server

## task_6_stripe: Stripe Payments

Integration with the Stripe payment system.

- Mock payments for testing purposes (no real transactions)
- Payment as part of the order placement flow

## task_7_tests_calc: Calculator Tests

Unit tests for the calculator from `task_1_calc`.

- Dedicated XCTest target covering the calculator logic

## License

This project is licensed under the [MIT License](LICENSE).