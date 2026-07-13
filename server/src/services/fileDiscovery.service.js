const fs = require("fs");
const path = require("path");

const IMPORTANT_FILES = [

    // Node / React
    "package.json",
    "package-lock.json",
    "vite.config.js",
    "next.config.js",
    "tsconfig.json",

    // HTML Projects
    "index.html",
    "index.htm",

    // React
    "App.jsx",
    "App.js",
    "App.tsx",
    "main.jsx",
    "main.js",
    "main.tsx",

    // CSS
    "style.css",
    "index.css",
    "App.css",

    // JavaScript
    "script.js",
    "index.js",
    "server.js",
    "app.js",

    // Documentation
    "README.md",
    "LICENSE",
    ".env.example",

    // Python
    "requirements.txt",

    // Java
    "pom.xml"
];

const IGNORE = [
    "node_modules",
    ".git",
    "dist",
    "build",
    "coverage"
];

function discoverFiles(directory, base = directory, files = []) {

    const items = fs.readdirSync(directory);

    for (const item of items) {

        if (IGNORE.includes(item))
            continue;

        const fullPath = path.join(directory, item);

        const stats = fs.statSync(fullPath);

        if (stats.isDirectory()) {

            discoverFiles(fullPath, base, files);

        } else {

            if (IMPORTANT_FILES.includes(item)) {
                console.log("FOUND:", item);

                files.push({
                    name: item,
                    relativePath: path.relative(base, fullPath)
                });

            }

        }

    }

    return files;

}

module.exports = {
    discoverFiles
};