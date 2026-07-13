const fs = require("fs");
const path = require("path");

const MAX_FILE_SIZE = 100 * 1024; // 100 KB
const MAX_CHARACTERS = 5000;

const readFiles = (projectPath, importantFiles) => {
    const results = [];

    for (const file of importantFiles) {
        const absolutePath = path.join(projectPath, file.relativePath);

        try {
            const stats = fs.statSync(absolutePath);

            // Skip very large files
            if (stats.size > MAX_FILE_SIZE) {
                results.push({
                    name: file.name,
                    path: file.relativePath,
                    content: null,
                    skipped: true,
                    reason: "File exceeds 100 KB"
                });

                continue;
            }

            let content = fs.readFileSync(absolutePath, "utf8");

            // Limit characters sent to AI
            if (content.length > MAX_CHARACTERS) {
                content =
                    content.substring(0, MAX_CHARACTERS) +
                    "\n\n... File truncated ...";
            }

            results.push({
                name: file.name,
                path: file.relativePath,
                size: stats.size,
                content
            });

        } catch (error) {

            results.push({
                name: file.name,
                path: file.relativePath,
                content: null,
                error: "Unable to read file."
            });

        }
    }

    return results;
};

module.exports = {
    readFiles
};