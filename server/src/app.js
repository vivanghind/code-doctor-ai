const express = require("express");
const cors = require("cors");

const healthRoutes = require(
    "./routes/health.routes"
);

const uploadRoutes = require(
    "./routes/upload.routes"
);

const scannerRoutes = require(
    "./routes/scanner.routes"
);

const detectorRoutes = require(
    "./routes/detector.routes"
);

const fileDiscoveryRoutes = require(
    "./routes/fileDiscovery.routes"
);

const fileReaderRoutes = require(
    "./routes/fileReader.routes"
);

const contextBuilderRoutes = require(
    "./routes/contextBuilder.routes"
);

const promptBuilderRoutes = require(
    "./routes/promptBuilder.routes"
);

const reviewRoutes = require(
    "./routes/review.routes"
);

const app = express();

app.use(cors());

app.use(
    express.json({
        limit: "2mb",
    })
);

app.use("/api/health", healthRoutes);
app.use("/api/upload", uploadRoutes);
app.use("/api/scan", scannerRoutes);
app.use("/api/detect", detectorRoutes);
app.use("/api/discover", fileDiscoveryRoutes);
app.use("/api/read", fileReaderRoutes);
app.use("/api/context", contextBuilderRoutes);
app.use("/api/prompt", promptBuilderRoutes);
app.use("/api/review", reviewRoutes);

app.use((error, req, res, next) => {
    console.error(
        "Request error:",
        error
    );

    if (error.code === "LIMIT_FILE_SIZE") {
        return res.status(413).json({
            success: false,
            message:
                "ZIP file must be smaller than 1000 MB.",
        });
    }

    if (error.code === "LIMIT_FILE_COUNT") {
        return res.status(400).json({
            success: false,
            message:
                "Only one ZIP file can be uploaded.",
        });
    }

    return res.status(500).json({
        success: false,
        message:
            error.message ||
            "An unexpected server error occurred.",
    });
});

module.exports = app;