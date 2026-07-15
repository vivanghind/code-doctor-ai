const fs = require("fs");
const path = require("path");

const IMPORTANT_FILES = [
    "package.json",
    "package-lock.json",
    "vite.config.js",
    "next.config.js",
    "tsconfig.json",

    "index.html",
    "index.htm",

    "App.jsx",
    "App.js",
    "App.tsx",
    "main.jsx",
    "main.js",
    "main.tsx",

    "style.css",
    "index.css",
    "App.css",

    "script.js",
    "index.js",
    "server.js",
    "app.js",

    "README.md",
    "LICENSE",
    ".env.example",

    "requirements.txt",

    "pom.xml"
];

const IGNORE = [
    "node_modules",
    ".git",
    "dist",
    "build",
    "coverage"
];

function discoverFiles(projectPath) {

    const files = [];

    let totalFiles = 0;

    let totalFolders = 0;

    let ignoredFiles = 0;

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

            } else {

                totalFiles++;

                if (IMPORTANT_FILES.includes(item)) {

                    console.log("FOUND:", item);

                    files.push({

                        name: item,

                        relativePath: path.relative(
                            projectPath,
                            fullPath
                        )

                    });

                }

            }

        }

    }

    walk(projectPath);

    return {

        files,

        totalFiles,

        totalFolders,

        ignoredFiles

    };

}

module.exports = {

    discoverFiles

};