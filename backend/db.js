const path = require('node:path');
const { readFileSync } = require('node:fs');
const { createPublicKey } = require('node:crypto');
const mysql = require('mysql2/promise');

require('dotenv').config({
  path: path.join(__dirname, '..', '.env'),
  quiet: true
});

let pool;

// Delay configuration until the first query so static pages stay available.
function getPool() {
  if (pool) return pool;

  const { DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD } = process.env;
  const port = Number(DB_PORT);
  if (!DB_HOST || !DB_NAME || !DB_USER || DB_USER.toLowerCase() === 'root' ||
      !DB_PASSWORD || !Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('Invalid database configuration');
  }

  pool = mysql.createPool({
    host: DB_HOST,
    port,
    database: DB_NAME,
    user: DB_USER,
    password: DB_PASSWORD,
    connectionLimit: 5,
    waitForConnections: false,
    connectTimeout: 5000,
    allowPublicKeyRetrieval: DB_HOST === '127.0.0.1'
  });
  return pool;
}

let checkoutPool;

function getCheckoutPool() {
  if (checkoutPool) return checkoutPool;
  const { DB_HOST, DB_PORT, DB_NAME, CHECKOUT_DB_USER, CHECKOUT_DB_PASSWORD } = process.env;
  const port = Number(DB_PORT);
  const keyPath = process.env.CHECKOUT_DB_PUBLIC_KEY_PATH;
  if (CHECKOUT_DB_USER !== 'vignette_checkout' || !CHECKOUT_DB_PASSWORD ||
      DB_HOST !== '127.0.0.1' || !keyPath || !DB_NAME ||
      !Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('Checkout configuration unavailable');
  }

  // Full authentication after a restart needs the trusted local MySQL RSA key.
  let serverPublicKey;
  try {
    serverPublicKey = readFileSync(path.resolve(__dirname, '..', keyPath), 'utf8').trim();
    if (!serverPublicKey.startsWith('-----BEGIN PUBLIC KEY-----') ||
        createPublicKey(serverPublicKey).asymmetricKeyType !== 'rsa') {
      throw new Error();
    }
  } catch {
    throw new Error('Checkout configuration unavailable');
  }
  checkoutPool = mysql.createPool({
    host: DB_HOST, port, database: DB_NAME,
    user: CHECKOUT_DB_USER, password: CHECKOUT_DB_PASSWORD,
    serverPublicKey, allowPublicKeyRetrieval: false,
    connectionLimit: 4, waitForConnections: false, connectTimeout: 5000,
    supportBigNumbers: true, bigNumberStrings: true
  });
  return checkoutPool;
}

module.exports = { getPool, getCheckoutPool };
