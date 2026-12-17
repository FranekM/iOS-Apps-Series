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

## API Keys and Secrets

> [!WARNING]
> **Never commit, push or publish real API keys, secrets or access tokens**, not even to a private repository, and not "just for development". Anything pushed to GitHub stays in the history and can leak when the repository is made public, forked or cloned. If a key was ever pushed, revoke it in the provider's dashboard immediately: deleting the file or commit is not enough.

The code contains placeholders instead of real keys. To run the apps or the server, put in your own keys **locally only**, and keep them out of commits: check `git diff` before every commit, and keep key files git-ignored.

| Placeholder | Branches | File | Where to get it |
|---|---|---|---|
| `YOUR_STRIPE_SECRET_KEY` | `task_4_network_server` | `rest-payment.js` | Stripe dashboard → Developers → API keys (use a **test-mode** `sk_test_…` key). Replace `publishableKey` in the same file with the matching `pk_test_…` key. |
| `YOUR_NGROK_API_KEY` | `taks_4_network`, `task_5_oauth`, `task_6_stripe` | `ShoppingList/WebRequests.swift` | ngrok dashboard → API keys. The app uses it to look up the server's current ngrok address. |
| `YOUR_GITHUB_CLIENT_SECRET` | `task_5_oauth` | `ShoppingList/Views/Login/SignInView.swift` | Register your own OAuth app in GitHub → Settings → Developer settings → OAuth Apps, with the callback URL `com.shopping-list.apps://oauth-callback/github`. Put its client ID in `consumerKey` and its client secret here. |
| Google client ID (`GIDClientID`) | `task_5_oauth`, `task_6_stripe` | `ShoppingList/Info.plist` | Google Cloud Console → APIs & Services → Credentials → OAuth client ID (iOS). Replace both the `GIDClientID` value and the matching URL scheme. |
| `YOUR_MICROBLINK_LICENSE_KEY` | `task_6_stripe` | `ShoppingList/ShoppingListApp.swift` | Microblink developer dashboard → BlinkCard license key (a free trial works). It must be issued for the app's bundle ID, `uj.ShoppingList`, or for your own if you change it. Used for scanning payment cards. |

Publishable keys and client IDs (Stripe `pk_…`, Google and GitHub client IDs) are not secret. Secret keys, client secrets, API keys and access tokens are.

The server's user data (`json/persons.json`, `json/credentials.json`) and TLS keys (`cert/`) also hold secrets. They are git-ignored: create them from the instructions in [Running the server](#running-the-server).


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

### Running the server

Requires Node.js and npm. On the `task_4_network_server` branch:

1. Install the dependencies:

   ```sh
   npm install
   ```

2. Create the user data files from the examples. The server reads and writes them, and they are git-ignored:

   ```sh
   cp json/persons.json.example json/persons.json
   cp json/credentials.json.example json/credentials.json
   ```

   To start with no users, put `[]` in both files instead.

3. Create a self-signed TLS certificate in `cert/` (also git-ignored). The server only runs over HTTPS:

   ```sh
   mkdir -p cert
   openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
     -keyout cert/key.pem -out cert/cert.pem -subj "/CN=localhost"
   ```

4. For payments (`task_6_stripe`), replace `YOUR_STRIPE_SECRET_KEY` in `rest-payment.js` with your own Stripe test-mode secret key, and `publishableKey` with the matching publishable key. **Never commit or push the real key**; see [API Keys and Secrets](#api-keys-and-secrets).

5. Start the server:

   ```sh
   node server.js
   ```

   It listens on `https://localhost:8080`.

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