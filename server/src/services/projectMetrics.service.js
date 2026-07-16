const fs = require("fs");
const path = require("path");

const IGNORE = new Set([
    "node_modules",
    ".git",
    "dist",
    "build",
    "coverage",
    ".idea",
    ".vscode",
    ".next",
    ".cache",
]);

const CODE_EXTENSIONS = new Set([
    ".js",
    ".jsx",
    ".mjs",
    ".cjs",
    ".ts",
    ".tsx",

    ".html",
    ".htm",
    ".css",
    ".scss",
    ".sass",
    ".less",

    ".json",
    ".md",
    ".xml",
    ".yml",
    ".yaml",

    ".java",
    ".kt",
    ".kts",

    ".py",
    ".php",
    ".rb",

    ".c",
    ".h",
    ".cpp",
    ".hpp",
    ".cs",

    ".go",
    ".rs",
    ".swift",
    ".dart",

    ".vue",
    ".svelte",

    ".sql",
    ".sh",
    ".bat",
    ".ps1",
]);

const TEXT_FILENAMES = new Set([
    "Dockerfile",
    "Makefile",
    "LICENSE",
    ".gitignore",
    ".env.example",
]);

const shouldCountLines = (filePath) => {
    const extension = path
        .extname(filePath)
        .toLowerCase();

    const fileName = path.basename(filePath);

    return (
        CODE_EXTENSIONS.has(extension) ||
        TEXT_FILENAMES.has(fileName)
    );
};

const countLines = (content) => {
    if (!content) {
        return 0;
    }

    return content.split(/\r\n|\r|\n/).length;
};

function calculateProjectMetrics(projectPath) {
    const startedAt =
        process.hrtime.bigint();

    let totalFiles = 0;
    let totalFolders = 0;
    let ignoredFiles = 0;
    let linesOfCode = 0;
    let totalSize = 0;

    const walk = (directory) => {
        let items;

        try {
            items = fs.readdirSync(directory, {
                withFileTypes: true,
            });
        } catch (error) {
            console.warn(
                `Unable to scan directory: ${directory}`,
                error.message
            );

            return;
        }

        for (const item of items) {
            const fullPath = path.join(
                directory,
                item.name
            );

            if (IGNORE.has(item.name)) {
                ignoredFiles += 1;
                continue;
            }

            try {
                if (item.isDirectory()) {
                    totalFolders += 1;
                    walk(fullPath);
                    continue;
                }

                if (!item.isFile()) {
                    continue;
                }

                const stats =
                    fs.statSync(fullPath);

                totalFiles += 1;
                totalSize += stats.size;

                // Images, audio, videos, databases and other
                // binary files are excluded from LOC.
                if (!shouldCountLines(fullPath)) {
                    continue;
                }

                const content = fs.readFileSync(
                    fullPath,
                    "utf8"
                );

                linesOfCode +=
                    countLines(content);
            } catch (error) {
                console.warn(
                    `Unable to inspect file: ${fullPath}`,
                    error.message
                );
            }
        }
    };

    walk(projectPath);

    const finishedAt =
        process.hrtime.bigint();

    const scanTime =
        Number(finishedAt - startedAt) /
        1_000_000_000;

    return {
        totalFiles,
        totalFolders,
        ignoredFiles,
        linesOfCode,
        totalSize,
        scanTime:
            Math.round(scanTime * 1000) /
            1000,
    };
}

module.exports = {
    calculateProjectMetrics,
};