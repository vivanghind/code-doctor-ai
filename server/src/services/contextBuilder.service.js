const path = require("path");

const { scanDirectory } = require("./scanner.service");
const { detectTechnology } = require("./detector.service");
const { discoverFiles } = require("./fileDiscovery.service");
const { readFiles } = require("./fileReader.service");
const { prioritize } = require("./priorityEngine.service");

const buildContext = (projectId) => {
    const projectPath = path.join(
        __dirname,
        "..",
        "workspace",
        projectId
    );

    const tree = scanDirectory(projectPath);

    const technology = detectTechnology(projectPath);

    const discoveredFiles = discoverFiles(projectPath);

    const prioritizedFiles = prioritize(discoveredFiles);

    const importantFiles = prioritizedFiles.slice(0, 8);

    const files = readFiles(projectPath, importantFiles);

    return {
        projectId,
        tree,
        technology,
        importantFiles,
        files
    };
};

module.exports = {
    buildContext
};