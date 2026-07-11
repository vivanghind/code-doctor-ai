const scannerRoutes = require("./routes/scanner.routes");
const express = require("express");
const cors = require("cors");
const uploadRoutes = require("./routes/upload.routes");
const healthRoutes = require("./routes/health.routes");

const app = express();

// Middlewares
app.use(cors());
app.use(express.json());

// Routes
app.use("/api/health", healthRoutes);
app.use("/api/upload", uploadRoutes);
app.use("/api/scan", scannerRoutes);

module.exports = app;