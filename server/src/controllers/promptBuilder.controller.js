const fs = require("fs");
const path = require("path");

const { buildContext } = require("../services/contextBuilder.service");
const { buildPrompt } = require("../services/promptBuilder.service");

const getPrompt = (req, res) => {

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

    // ===== DEBUG LOGS =====
    console.log("========== CONTEXT ==========");
    console.dir(context, { depth: null });
    console.log("=============================");
    // =======================

    const prompt = buildPrompt(context);

    res.setHeader("Content-Type", "text/plain");

    return res.status(200).send(prompt);
};

module.exports = {
    getPrompt
};