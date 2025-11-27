import express, { Request, Response } from "express";

const app = express();
const PORT = process.env.PORT || 3000;
const VERSION = process.env.VERSION || "1.0.0";

app.get("/", (req: Request, res: Response) => {
  res.json({
    message: "CI/CD Pipeline Demo",
    version: VERSION,
    deployedAt: new Date().toISOString(),
    hostname: process.env.HOSTNAME || "unknown",
  });
});

app.get("/health", (req: Request, res: Response) => {
  res.json({ status: "healthy", version: VERSION });
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
