const path = require("path");

const contextBuilderService = require("../services/contextBuilder.service");
const promptBuilderService = require("../services/promptBuilder.service");
const aiService = require("../services/aiService");

exports.reviewProject = async (req, res) => {
    try {
        const { workspacePath } = req.body;

        if (!workspacePath) {
            return res.status(400).json({
                success: false,
                message: "workspacePath is required",
            });
        }

        // Extract project ID from workspace path
        const projectId = path.basename(workspacePath);

        // Build project context
        const projectContext = contextBuilderService.buildContext(projectId);

        // Build AI prompt
        const prompt = promptBuilderService.buildPrompt(projectContext);

        // Get AI review (placeholder for now)
        const aiResponse = await aiService.reviewWithAI(prompt);

        return res.json({
            success: true,
            data: aiResponse,
        });

    } catch (error) {
        console.error(error);

        return res.status(500).json({
            success: false,
            error: error.message,
        });
    }
};