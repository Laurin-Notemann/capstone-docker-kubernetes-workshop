import express, { Request, Response } from "express";
import { Pool } from "pg";

const app = express();
const PORT = process.env.PORT || 3000;

// CORS for frontend
app.use((req, res, next) => {
  res.header("Access-Control-Allow-Origin", "*");
  res.header("Access-Control-Allow-Headers", "Content-Type");
  res.header("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  if (req.method === "OPTIONS") {
    return res.sendStatus(200);
  }
  next();
});

app.use(express.json());

// PostgreSQL connection pool
const pool = new Pool({
  connectionString:
    process.env.DATABASE_URL ||
    "postgresql://postgres:postgres@localhost:5432/myapp",
});

// Root endpoint
app.get("/", async (req: Request, res: Response) => {
  res.json({
    message: "The Magic - Express + PostgreSQL",
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || "development",
  });
});

// Database health check
app.get("/health", async (req: Request, res: Response) => {
  try {
    const result = await pool.query(
      "SELECT NOW() as current_time, version() as pg_version"
    );
    res.json({
      status: "healthy",
      database: "connected",
      timestamp: result.rows[0].current_time,
      uptime: process.uptime(),
    });
  } catch (error) {
    res.status(500).json({
      status: "unhealthy",
      database: "disconnected",
      error: error instanceof Error ? error.message : "Unknown error",
    });
  }
});

// Initialize database table
app.post("/init", async (req: Request, res: Response) => {
  try {
    await pool.query(`
      CREATE TABLE IF NOT EXISTS visits (
        id SERIAL PRIMARY KEY,
        visitor_name VARCHAR(255),
        visit_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);
    res.json({ message: "Database initialized successfully" });
  } catch (error) {
    res.status(500).json({
      error: "Failed to initialize database",
      details: error instanceof Error ? error.message : "Unknown error",
    });
  }
});

// Record a visit
app.post("/visits", async (req: Request, res: Response) => {
  const { name } = req.body;
  try {
    const result = await pool.query(
      "INSERT INTO visits (visitor_name) VALUES ($1) RETURNING *",
      [name || "Anonymous"]
    );
    res.json({
      message: "Visit recorded",
      visit: result.rows[0],
    });
  } catch (error) {
    res.status(500).json({
      error: "Failed to record visit",
      details: error instanceof Error ? error.message : "Unknown error",
    });
  }
});

// Get all visits
app.get("/visits", async (req: Request, res: Response) => {
  try {
    const result = await pool.query(
      "SELECT * FROM visits ORDER BY visit_time DESC LIMIT 10"
    );
    res.json({
      visits: result.rows,
      count: result.rowCount,
    });
  } catch (error) {
    res.status(500).json({
      error: "Failed to fetch visits",
      details: error instanceof Error ? error.message : "Unknown error",
    });
  }
});

// Graceful shutdown
process.on("SIGTERM", async () => {
  console.log("SIGTERM signal received: closing HTTP server");
  await pool.end();
  process.exit(0);
});

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
  console.log(`Environment: ${process.env.NODE_ENV || "development"}`);
});
