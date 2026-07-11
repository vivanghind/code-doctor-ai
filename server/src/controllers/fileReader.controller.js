const path = require("path");
const fs = require("fs");

const { discoverFiles } = require("../services/fileDiscovery.service");
const { readFiles } = require("../services/fileReader.service");

const readProjectFiles = (req, res) => {

    const { projectId } = req.params;

    const projectPath = path.join(
        __dirname,
        "..",
        "workspace",
        projectId
    );

    if (!fs.existsSync(projectPath)) {
        return res.status(404).json({
            success: false,
            message: "Project not found."
        });
    }

    const importantFiles = discoverFiles(projectPath);

    const files = readFiles(projectPath, importantFiles);

    return res.status(200).json({
        success: true,
        projectId,
        files
    });

};

module.exports = {
    readProjectFiles
};