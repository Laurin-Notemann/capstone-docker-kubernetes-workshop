import express from "express";

const app = express();
const PORT = 3000;

app.use(express.json());

app.get("/", (req, res) => {
  res.json({ status: "Server is running" });
});

// TODO: Add GET /hello endpoint that returns { "message": "Hello World" }

// TODO: Add POST /echo endpoint that returns the request body

app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});
