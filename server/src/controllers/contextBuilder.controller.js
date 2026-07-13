const fs = require("fs");
const path = require("path");

const { buildContext } = require("../services/contextBuilder.service");

const getProjectContext = (req, res) => {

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

    const context = buildContext(projectId);

    return res.status(200).json({
        success: true,
        ...context
    });

};

module.exports = {
    getProjectContext
};