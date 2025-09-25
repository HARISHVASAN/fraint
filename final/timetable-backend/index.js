const express = require("express");
const cors = require("cors");
const dotenv = require("dotenv");

dotenv.config();

const app = express();
app.use(express.json({ limit: "1mb" }));
app.use(cors({ origin: true, credentials: true }));

const PORT = process.env.PORT || 8000;

app.get("/health", (_, res) => res.json({ ok: true }));

app.use("/api/schedule", require("./routes/schedule"));

app.listen(PORT, () => console.log(`API running on http://localhost:${PORT}`));