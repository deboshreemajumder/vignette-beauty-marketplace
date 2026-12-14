const express = require('express');
const path = require('node:path');
const { getPool } = require('./db');

const app = express();
const port = 3000;

app.get('/api/health', async (req, res) => {
  res.set('Cache-Control', 'no-store');
  try {
    const [rows] = await getPool().query({
      sql: 'SELECT COUNT(*) AS productCount FROM products',
      timeout: 5000
    });
    res.json({ status: 'ok', database: 'connected', productCount: rows[0].productCount });
  } catch (error) {
  console.error('Database error:', error.code || error.message);
  res.status(503).json({ status: 'unavailable', database: 'unavailable' });
}
});

app.use('/api/orders', require('./orders'));
app.use('/api', require('./catalogue'));

// Vercel serves the built storefront directly. Only local development needs static routes.
if (require.main === module) {
  if (process.env.VIGNETTE_LOCAL_GALLERY === '1') {
    app.use('/assets/images/phase8', (req, res, next) => {
      if (req.socket.remoteAddress !== '127.0.0.1' ||
          !['127.0.0.1', 'localhost'].includes(req.hostname)) return res.sendStatus(404);
      res.set('Cache-Control', 'private, no-store');
      next();
    }, express.static(path.join(__dirname, '..', 'private', 'phase8'), { cacheControl: false }));
  }
  app.use(express.static(path.join(__dirname, '..', 'frontend')));
  app.listen(port, '127.0.0.1', () => {
    console.log(`Vignette is running at http://localhost:${port}/`);
  });
}

module.exports = app;
