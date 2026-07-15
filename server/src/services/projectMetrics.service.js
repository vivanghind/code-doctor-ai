const fs = require("fs");
const path = require("path");

const IGNORE = [
    "node_modules",
    ".git",
    "dist",
    "build",
    "coverage",
];

function calculateProjectMetrics(projectPath) {
    const startedAt = Date.now();

    let totalFiles = 0;
    let totalFolders = 0;
    let ignoredFiles = 0;
    let linesOfCode = 0;
    let totalSize = 0;

    function walk(directory) {
        const items = fs.readdirSync(directory);

        for (const item of items) {
            const fullPath = path.join(directory, item);

            if (IGNORE.includes(item)) {
                ignoredFiles++;
                continue;
            }

            const stats = fs.statSync(fullPath);

            if (stats.isDirectory()) {
                totalFolders++;
                walk(fullPath);
                continue;
            }

            totalFiles++;
            totalSize += stats.size;

            try {
                const content = fs.readFileSync(
                    fullPath,
                    "utf8"
                );

                if (content) {
                    linesOfCode +=
                        content.split(/\r?\n/).length;
                }
            } catch {
                // Ignore binary/unreadable files
            }
        }
    }

    walk(projectPath);

    return {
        totalFiles,
        totalFolders,
        ignoredFiles,
        linesOfCode,
        totalSize,
        scanTime:
            (Date.now() - startedAt) / 1000,
    };
}

module.exports = {
    calculateProjectMetrics,
};