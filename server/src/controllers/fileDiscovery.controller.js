const path = require("path");
const fs = require("fs");

const { discoverFiles } = require("../services/fileDiscovery.service");

const discoverProjectFiles = (req, res) => {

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

    const files = discoverFiles(projectPath);

    return res.status(200).json({
        success: true,
        projectId,
        importantFiles: files
    });

};

module.exports = {
    discoverProjectFiles
};