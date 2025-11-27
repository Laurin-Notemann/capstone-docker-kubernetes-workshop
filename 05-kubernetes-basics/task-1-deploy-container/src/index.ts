import express, { Request, Response } from "express";

const app = express();
const PORT = process.env.PORT || 3000;
const STUDENT = process.env.STUDENT || "unknown";

app.get("/", (req: Request, res: Response) => {
  res.json({
    message: "Hello from Kubernetes Basics!",
    student: STUDENT,
    pod: process.env.HOSTNAME || "unknown",
    timestamp: new Date().toISOString(),
  });
});

app.get("/health", (req: Request, res: Response) => {
  res.json({ status: "healthy" });
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
