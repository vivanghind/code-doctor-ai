const path = require("path");

const PRIORITY_RULES = [
    { pattern: /^package\.json$/i, score: 100 },
    { pattern: /^vite\.config/i, score: 98 },
    { pattern: /^next\.config/i, score: 98 },

    { pattern: /^app\.(js|jsx|ts|tsx)$/i, score: 96 },
    { pattern: /^main\.(js|jsx|ts|tsx)$/i, score: 96 },
    { pattern: /^index\.(js|jsx|ts|tsx|html)$/i, score: 95 },

    { pattern: /auth/i, score: 95 },
    { pattern: /route|router/i, score: 92 },
    { pattern: /controller/i, score: 90 },
    { pattern: /service/i, score: 88 },
    { pattern: /middleware/i, score: 86 },
    { pattern: /config/i, score: 84 },
    { pattern: /model|schema/i, score: 82 },

    { pattern: /\.tsx$/i, score: 80 },
    { pattern: /\.jsx$/i, score: 80 },
    { pattern: /\.ts$/i, score: 76 },
    { pattern: /\.js$/i, score: 74 },
    { pattern: /\.java$/i, score: 74 },
    { pattern: /\.py$/i, score: 74 },
    { pattern: /\.php$/i, score: 74 },

    { pattern: /\.html$/i, score: 60 },
    { pattern: /\.json$/i, score: 55 },
    { pattern: /README\.md$/i, score: 25 },

    { pattern: /\.css$/i, score: 15 },
    { pattern: /LICENSE/i, score: 0 },
    { pattern: /package-lock\.json$/i, score: 0 }
];

function scoreFile(file) {
    const name = path.basename(file.relativePath);
    let score = 10;

    for (const rule of PRIORITY_RULES) {
        if (rule.pattern.test(name)) {
            score = Math.max(score, rule.score);
        }
    }

    return {
        ...file,
        score
    };
}

function prioritize(files) {
    return files
        .map(scoreFile)
        .filter((file) => file.score > 0)
        .sort((a, b) => b.score - a.score);
}

module.exports = {
    prioritize
};