const path = require("path");
const fs = require("fs");

const { scanDirectory } = require("../services/scanner.service");

const scanProject = (req, res) => {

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

    const tree = scanDirectory(projectPath);

    return res.json({
        success: true,
        projectId,
        tree
    });

};

module.exports = {
    scanProject
};