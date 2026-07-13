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

const reviewWithAI = async (prompt) => {
    if (!process.env.GEMINI_API_KEY) {
        throw new Error("GEMINI_API_KEY is missing.");
    }

    if (!prompt || typeof prompt !== "string") {
        throw new Error("A valid prompt is required.");
    }

    // One primary request and one fallback only.
    // No repeated retry loop that consumes quota.
    const models = [PRIMARY_MODEL, FALLBACK_MODEL];

    let lastError;

    for (const model of models) {
        try {
            console.log(`Requesting AI review using: ${model}`);

            const response = await ai.models.generateContent({
                model,
                contents: prompt,
                config: {
                    thinkingConfig: {
                        thinkingLevel: ThinkingLevel.MINIMAL,
                    },
                    maxOutputTokens: 1200,
                },
            });

            if (!response.text) {
                throw new Error("Gemini returned an empty response.");
            }

            return {
                success: true,
                model,
                review: response.text,
            };
        } catch (error) {
            lastError = error;

            const canUseFallback =
                error.status === 429 ||
                error.status === 503;

            if (!canUseFallback) {
                throw error;
            }

            console.warn(
                `${model} unavailable (${error.status}). Trying fallback model...`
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

    throw new Error(
        lastError?.message || "AI review failed."
    );
};

module.exports = {
    reviewWithAI,
};