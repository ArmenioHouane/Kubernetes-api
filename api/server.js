const express = require("express")
const mysql = require("mysql2/promise")

const app = express()
const port = process.env.PORT || 3000

// Middleware
app.use(express.json())

// Database configuration
const dbConfig = {
  host: process.env.DB_HOST,
  port: process.env.DB_PORT,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
}

let pool

// Initialize database connection
async function initDatabase() {
  try {
    pool = mysql.createPool(dbConfig)

    // Test connection
    const connection = await pool.getConnection()
    console.log("Conectado ao banco de dados MySQL")

    // Create table if not exists
    await connection.execute(`
      CREATE TABLE IF NOT EXISTS dados (
        id INT AUTO_INCREMENT PRIMARY KEY,
        nome VARCHAR(255) NOT NULL,
        email VARCHAR(255) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `)

    connection.release()
  } catch (error) {
    console.error("Erro ao conectar com o banco de dados:", error)
    process.exit(1)
  }
}

// Health check endpoint
app.get("/status", async (req, res) => {
  try {
    const connection = await pool.getConnection()
    await connection.execute("SELECT 1")
    connection.release()

    res.json({
      status: "OK",
      message: "Conexão com o banco de dados estabelecida",
      timestamp: new Date().toISOString(),
    })
  } catch (error) {
    console.error("Erro no health check:", error)
    res.status(500).json({
      status: "ERROR",
      message: "Falha na conexão com o banco de dados",
      error: error.message,
    })
  }
})

// Insert data endpoint
app.post("/dados", async (req, res) => {
  try {
    const { nome, email } = req.body

    if (!nome || !email) {
      return res.status(400).json({
        error: "Nome e email são obrigatórios",
      })
    }

    const [result] = await pool.execute("INSERT INTO dados (nome, email) VALUES (?, ?)", [nome, email])

    res.status(201).json({
      message: "Dados inseridos com sucesso",
      id: result.insertId,
      nome,
      email,
    })
  } catch (error) {
    console.error("Erro ao inserir dados:", error)
    res.status(500).json({
      error: "Erro interno do servidor",
      message: error.message,
    })
  }
})

// List data endpoint
app.get("/dados", async (req, res) => {
  try {
    const [rows] = await pool.execute("SELECT * FROM dados ORDER BY created_at DESC")

    res.json({
      message: "Dados recuperados com sucesso",
      count: rows.length,
      data: rows,
    })
  } catch (error) {
    console.error("Erro ao buscar dados:", error)
    res.status(500).json({
      error: "Erro interno do servidor",
      message: error.message,
    })
  }
})

// Liveness probe endpoint
app.get("/health/live", (req, res) => {
  res.json({ status: "alive" })
})

// Readiness probe endpoint
app.get("/health/ready", async (req, res) => {
  try {
    if (!pool) {
      throw new Error("Pool de conexões não inicializado")
    }

    const connection = await pool.getConnection()
    await connection.execute("SELECT 1")
    connection.release()

    res.json({ status: "ready" })
  } catch (error) {
    res.status(503).json({
      status: "not ready",
      error: error.message,
    })
  }
})

// Start server
async function startServer() {
  await initDatabase()

  app.listen(port, "0.0.0.0", () => {
    console.log(`API rodando na porta ${port}`)
  })
}

startServer().catch(console.error)
