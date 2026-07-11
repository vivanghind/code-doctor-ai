const path = require("path");
const fs = require("fs");

const { detectTechnology } = require("../services/detector.service");

const detectProjectTechnology = (req, res) => {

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

    const technology = detectTechnology(projectPath);

    return res.status(200).json({
        success: true,
        projectId,
        technology
    });

};

module.exports = {
    detectProjectTechnology
};