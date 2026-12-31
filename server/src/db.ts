import { Pool } from 'pg'

export const pool = new Pool({
  host: process.env.PGHOST || '127.0.0.1',
  database: process.env.PGDATABASE || 'butcher_shop',
  user: process.env.PGUSER || 'butcher_app',
  password: process.env.APP_DB_PASSWORD,
  connectionTimeoutMillis: 3000,
})

pool.on('error', (error) => {
  console.error('PostgreSQL connection error', error.message)
})
