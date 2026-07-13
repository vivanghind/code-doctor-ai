const reviewRoutes = require("./routes/review.routes");
const promptBuilderRoutes = require("./routes/promptBuilder.routes");
const contextBuilderRoutes = require("./routes/contextBuilder.routes");
const fileReaderRoutes = require("./routes/fileReader.routes");
const fileDiscoveryRoutes = require("./routes/fileDiscovery.routes");
const detectorRoutes = require("./routes/detector.routes");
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
app.use("/api/detect", detectorRoutes);
app.use("/api/discover", fileDiscoveryRoutes);
app.use("/api/read", fileReaderRoutes);
app.use("/api/context", contextBuilderRoutes);
app.use("/api/prompt", promptBuilderRoutes);
app.use("/api/review", reviewRoutes);

module.exports = app;