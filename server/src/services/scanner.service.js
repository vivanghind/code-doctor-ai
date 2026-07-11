const fs = require("fs");
const path = require("path");

const IGNORE = [
    "node_modules",
    ".git",
    "dist",
    "build",
    "coverage"
];

const scanDirectory = (dirPath) => {
    const items = fs.readdirSync(dirPath);

    return items
        .filter(item => !IGNORE.includes(item))
        .map(item => {
            const fullPath = path.join(dirPath, item);
            const stats = fs.statSync(fullPath);

            if (stats.isDirectory()) {
                return {
                    name: item,
                    type: "folder",
                    children: scanDirectory(fullPath)
                };
            }

            return {
                name: item,
                type: "file"
            };
        });
};

module.exports = {
    scanDirectory
};