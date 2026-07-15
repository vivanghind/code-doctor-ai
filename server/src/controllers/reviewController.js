const path = require("path");
const crypto = require("crypto");

const contextBuilderService = require(
    "../services/contextBuilder.service"
);

const promptBuilderService = require(
    "../services/promptBuilder.service"
);

const aiService = require(
    "../services/aiService"
);

const reviewCache = require(
    "../services/reviewCache.service"
);

const createCacheKey = (projectContext) => {
    const model =
        process.env.AI_MODEL ||
        "gemini-3.1-flash-lite";

    const cacheData = {
        model,
        projectId: projectContext.projectId,
        technology: projectContext.technology,

        files: projectContext.files.map((file) => ({
            path: file.path,
            size: file.size,
            content: file.content,
        })),
    };

    return crypto
        .createHash("sha256")
        .update(JSON.stringify(cacheData))
        .digest("hex");
};

exports.reviewProject = async (req, res) => {
    const totalStartedAt = Date.now();

    try {
        const { workspacePath } = req.body;

        if (!workspacePath) {
            return res.status(400).json({
                success: false,
                message: "workspacePath is required",
            });
        }

        const projectId = path.basename(
            workspacePath.trim()
        );

        const contextStartedAt = Date.now();

        const projectContext =
            contextBuilderService.buildContext(projectId);

        const contextTime =
            Date.now() - contextStartedAt;

        const cacheKey =
            createCacheKey(projectContext);

        const cachedReview =
            reviewCache.get(cacheKey);

        if (cachedReview) {
            const totalTime =
                Date.now() - totalStartedAt;

            console.log(
                `Review returned from cache in ${totalTime}ms`
            );

            return res.json({
                success: true,
                data: cachedReview,
                meta: {
                    cacheHit: true,
                    contextTime,
                    aiTime: 0,
                    totalTime,
                },
            });
        }

        const promptStartedAt = Date.now();

        const prompt =
            promptBuilderService.buildPrompt(
                projectContext
            );

        const promptTime =
            Date.now() - promptStartedAt;

        console.log(
            `Prompt size: ${prompt.length} characters`
        );

        const aiStartedAt = Date.now();

        const aiResponse =
            await aiService.reviewWithAI(prompt);

        const responseData = {
            ...aiResponse,

            technology:
                projectContext.technology,

            totalFiles:
                projectContext.totalFiles,

            totalFolders:
                projectContext.totalFolders,

            ignoredFiles:
                projectContext.ignoredFiles,

            linesOfCode:
                projectContext.linesOfCode,

            totalSize:
                projectContext.totalSize,

            scanTime:
                projectContext.scanTime,
        };

        const aiTime =
            Date.now() - aiStartedAt;

        reviewCache.set(
            cacheKey,
            responseData
        );

        const totalTime =
            Date.now() - totalStartedAt;

        console.log({
            contextTime: `${contextTime}ms`,
            promptTime: `${promptTime}ms`,
            aiTime: `${aiTime}ms`,
            totalTime: `${totalTime}ms`,
        });

        return res.json({
            success: true,
            data: responseData,
            meta: {
                cacheHit: false,
                contextTime,
                promptTime,
                aiTime,
                totalTime,
            },
        });
    } catch (error) {
        console.error(error);

        return res.status(500).json({
            success: false,
            error:
                error.message ||
                "Project review failed.",
        });
    }
};