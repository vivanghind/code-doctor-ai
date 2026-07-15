const path = require("path");

const { scanDirectory } = require("./scanner.service");
const { detectTechnology } = require("./detector.service");
const { discoverFiles } = require("./fileDiscovery.service");
const { readFiles } = require("./fileReader.service");
const { prioritize } = require("./priorityEngine.service");
const {
    calculateProjectMetrics,
} = require("./projectMetrics.service");

const buildContext = (projectId) => {
    const projectPath = path.join(
        __dirname,
        "../../storage/workspace",
        projectId
    );

    // Calculate project metrics
    const metrics =
        calculateProjectMetrics(projectPath);

    // Build project tree
    const tree = scanDirectory(projectPath);

    // Detect technologies
    const technology =
        detectTechnology(projectPath);

    // Discover important files
    const discovery =
        discoverFiles(projectPath);

    // Prioritize files for AI review
    const prioritizedFiles =
        prioritize(discovery.files);

    // Limit the number of files sent to AI
    const importantFiles =
        prioritizedFiles.slice(0, 8);

    // Read file contents
    const files = readFiles(
        projectPath,
        importantFiles
    );

    return {
        projectId,

        tree,

        technology,

        importantFiles,

        files,

        totalFiles: metrics.totalFiles,

        totalFolders: metrics.totalFolders,

        ignoredFiles: metrics.ignoredFiles,

        linesOfCode: metrics.linesOfCode,

        totalSize: metrics.totalSize,

        scanTime: metrics.scanTime,
    };
};

module.exports = {
    buildContext,
};