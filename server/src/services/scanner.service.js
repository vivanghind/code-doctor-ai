const fs = require("fs");
const path = require("path");
const IGNORED_DIRECTORIES = new Set([
    "node_modules",
    ".git",
    ".github",
    ".next",
    "dist",
    "build",
    "coverage",
    ".vscode",
    ".idea",
    "vendor",
    "bin",
    "obj",
    "__pycache__",
    "target",
    ".cache"
]);

const IGNORED_EXTENSIONS = new Set([
    ".png",
    ".jpg",
    ".jpeg",
    ".gif",
    ".svg",
    ".ico",
    ".mp3",
    ".mp4",
    ".mov",
    ".avi",
    ".pdf",
    ".zip",
    ".rar",
    ".7z",
    ".exe",
    ".dll",
    ".woff",
    ".woff2",
    ".ttf",
    ".eot",
    ".lock",
    ".log"
]);


const scanDirectory = (dirPath) => {
    const items = fs.readdirSync(dirPath);

    return items
        .filter((item) => {
            if (IGNORED_DIRECTORIES.has(item)) {
                return false;
            }

            const extension = path.extname(item).toLowerCase();

            if (IGNORED_EXTENSIONS.has(extension)) {
                return false;
            }

            return true;
        })
        .map((item) => {
            const fullPath = path.join(dirPath, item);
            const stats = fs.statSync(fullPath);

            if (stats.isDirectory()) {
                return {
                    name: item,
                    type: "folder",
                    children: scanDirectory(fullPath),
                };
            }

            const extension = path.extname(item).toLowerCase();

            const HIGH_PRIORITY = [
                ".js",
                ".jsx",
                ".ts",
                ".tsx",
                ".java",
                ".py",
                ".cs",
                ".go",
                ".php",
                ".cpp",
                ".c",
                ".html",
                ".css",
                ".json",
                ".md"
            ];

            return {
                name: item,
                type: "file",
                extension,
                size: stats.size,
                priority: HIGH_PRIORITY.includes(extension) ? 10 : 1,
            };
        });
};

module.exports = {
    scanDirectory
};