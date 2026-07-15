const {
    GoogleGenAI,
    ThinkingLevel,
} = require("@google/genai");

const ai = new GoogleGenAI({
    apiKey: process.env.GEMINI_API_KEY,
});

const PRIMARY_MODEL =
    process.env.AI_MODEL || "gemini-3.1-flash-lite";

const FALLBACK_MODEL =
    process.env.AI_FALLBACK_MODEL || "gemini-3.5-flash";

const normalizeScore = (value) => {
    let score = Number(value);

    if (!Number.isFinite(score)) {
        return 0;
    }

    // Convert values such as 75 into 7.5.
    if (score > 10 && score <= 100) {
        score /= 10;
    }

    score = Math.max(0, Math.min(10, score));

    return Math.round(score * 10) / 10;
};

const normalizeCategoryScores = (scores) => {
    const safeScores =
        scores && typeof scores === "object"
            ? scores
            : {};

    return {
        security: normalizeScore(
            safeScores.security
        ),

        performance: normalizeScore(
            safeScores.performance
        ),

        codeQuality: normalizeScore(
            safeScores.codeQuality
        ),

        architecture: normalizeScore(
            safeScores.architecture
        ),

        maintainability: normalizeScore(
            safeScores.maintainability
        ),
    };
};

const normalizeIssues = (issues) => {
    if (!Array.isArray(issues)) {
        return [];
    }

    return issues.map((issue) => ({
        severity:
            typeof issue?.severity === "string"
                ? issue.severity
                : "Low",

        title:
            typeof issue?.title === "string"
                ? issue.title
                : "Untitled issue",

        file:
            typeof issue?.file === "string"
                ? issue.file
                : "Unknown file",

        line:
            Number.isFinite(Number(issue?.line))
                ? Number(issue.line)
                : 0,

        description:
            typeof issue?.description === "string"
                ? issue.description
                : "No description provided.",

        fix:
            typeof issue?.fix === "string"
                ? issue.fix
                : "No suggested fix provided.",
    }));
};

const reviewWithAI = async (prompt) => {
    if (!process.env.GEMINI_API_KEY) {
        throw new Error(
            "GEMINI_API_KEY is missing."
        );
    }

    if (!prompt || typeof prompt !== "string") {
        throw new Error(
            "A valid prompt is required."
        );
    }

    const models = [
        PRIMARY_MODEL,
        FALLBACK_MODEL,
    ];

    let lastError;

    for (const model of models) {
        try {
            console.log(
                `Requesting AI review using: ${model}`
            );

            const response =
                await ai.models.generateContent({
                    model,
                    contents: prompt,

                    config: {
                        thinkingConfig: {
                            thinkingLevel:
                                ThinkingLevel.MINIMAL,
                        },

                        responseMimeType:
                            "application/json",

                        responseSchema: {
                            type: "OBJECT",

                            required: [
                                "score",
                                "categoryScores",
                                "summary",
                                "issues",
                                "review",
                            ],

                            properties: {
                                score: {
                                    type: "NUMBER",
                                },

                                categoryScores: {
                                    type: "OBJECT",

                                    required: [
                                        "security",
                                        "performance",
                                        "codeQuality",
                                        "architecture",
                                        "maintainability",
                                    ],

                                    properties: {
                                        security: {
                                            type: "NUMBER",
                                        },

                                        performance: {
                                            type: "NUMBER",
                                        },

                                        codeQuality: {
                                            type: "NUMBER",
                                        },

                                        architecture: {
                                            type: "NUMBER",
                                        },

                                        maintainability: {
                                            type: "NUMBER",
                                        },
                                    },
                                },

                                summary: {
                                    type: "STRING",
                                },

                                issues: {
                                    type: "ARRAY",

                                    items: {
                                        type: "OBJECT",

                                        required: [
                                            "severity",
                                            "title",
                                            "file",
                                            "line",
                                            "description",
                                            "fix",
                                        ],

                                        properties: {
                                            severity: {
                                                type: "STRING",
                                            },

                                            title: {
                                                type: "STRING",
                                            },

                                            file: {
                                                type: "STRING",
                                            },

                                            line: {
                                                type: "NUMBER",
                                            },

                                            description: {
                                                type: "STRING",
                                            },

                                            fix: {
                                                type: "STRING",
                                            },
                                        },
                                    },
                                },

                                review: {
                                    type: "STRING",
                                },
                            },
                        },

                        maxOutputTokens: 3000,
                    },
                });

            if (
                !response.text ||
                typeof response.text !== "string"
            ) {
                throw new Error(
                    "Gemini returned an empty response."
                );
            }

            let parsed;

            try {
                parsed = JSON.parse(response.text);
            } catch (parseError) {
                parseError.code =
                    "INVALID_AI_JSON";

                throw parseError;
            }

            return {
                success: true,
                model,

                score: normalizeScore(
                    parsed.score
                ),

                categoryScores:
                    normalizeCategoryScores(
                        parsed.categoryScores
                    ),

                summary:
                    typeof parsed.summary ===
                        "string"
                        ? parsed.summary
                        : "No summary provided.",

                issues: normalizeIssues(
                    parsed.issues
                ),

                review:
                    typeof parsed.review ===
                        "string"
                        ? parsed.review
                        : "",
            };
        } catch (error) {
            lastError = error;

            const canUseFallback =
                error.status === 429 ||
                error.status === 503 ||
                error.code === "INVALID_AI_JSON";

            if (!canUseFallback) {
                throw error;
            }

            console.warn(
                `${model} failed. Trying fallback model...`
            );
        }
    }

    if (lastError?.status === 429) {
        throw new Error(
            "Gemini free-tier quota is currently exhausted. Please try again after the quota resets."
        );
    }

    if (lastError?.status === 503) {
        throw new Error(
            "Gemini models are currently overloaded. Please try again shortly."
        );
    }

    if (
        lastError?.code === "INVALID_AI_JSON"
    ) {
        throw new Error(
            "Gemini returned an incomplete JSON response. Please try reviewing the project again."
        );
    }

    throw new Error(
        lastError?.message ||
        "AI review failed."
    );
};

module.exports = {
    reviewWithAI,
};