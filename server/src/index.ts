import express from 'express'
import { pool } from './db.ts'

const app = express()
const port = Number(process.env.PORT ?? 4000)

app.disable('x-powered-by')
app.use(express.json())

app.get('/api/health', async (_req, res) => {
  try {
    await pool.query('SELECT 1')
    res.json({ status: 'ok' })
  } catch (error) {
    console.error('PostgreSQL health check failed', error)
    res.status(503).json({ status: 'unavailable' })
  }
})

app.listen(port, () => {
  console.log(`Butcher Shop API listening on port ${port}`)
})
