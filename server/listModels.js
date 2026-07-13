require("dotenv").config();

const { GoogleGenAI } = require("@google/genai");

const ai = new GoogleGenAI({
    apiKey: process.env.GEMINI_API_KEY,
});

async function listAvailableModels() {
    try {
        const models = await ai.models.list({
            config: {
                pageSize: 100,
            },
        });

        console.log("\nAvailable generation models:\n");

        for await (const model of models) {
            const actions = model.supportedActions || [];

            if (actions.includes("generateContent")) {
                console.log(model.name);
            }
        }
    } catch (error) {
        console.error("Unable to list models:", error.message);
    }
}

listAvailableModels();