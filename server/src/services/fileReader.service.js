const fs = require("fs");
const path = require("path");

const readFiles = (projectPath, importantFiles) => {

    const results = [];

    for (const file of importantFiles) {

        const absolutePath = path.join(projectPath, file.relativePath);

        try {

            const content = fs.readFileSync(absolutePath, "utf8");

            results.push({
                name: file.name,
                path: file.relativePath,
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