const buildPrompt = (projectContext) => {
    const {
        projectId,
        tree,
        technology = {},
        importantFiles = [],
        files = [],
    } = projectContext;

    const projectStructure = JSON.stringify(
        tree,
        null,
        2
    ).substring(0, 4000);

    const importantFilesList = importantFiles
        .slice(0, 20)
        .map((file) => `- ${file.relativePath}`)
        .join("\n");

    const fileContents = files
        .filter(
            (file) =>
                typeof file.content === "string" &&
                file.content.trim()
        )
        .slice(0, 8)
        .map(
            (file) => `
========================================
File: ${file.path}
========================================

${file.content.substring(0, 3000)}
`
        )
        .join("\n");

    return `
You are a Principal Software Architect, Security Engineer, and Senior Code Reviewer.

Analyze only the project information and source code provided below.

The API already enforces a JSON response schema. Follow that schema exactly.

SCORING RULES

The overall score and every category score must be a number between 0.0 and 10.0.

Correct examples:

7.5
8.2
9.0

Never return percentages such as 75 or 82.

CATEGORY SCORES

Return categoryScores containing:

security
Evaluate vulnerabilities, unsafe input handling, exposed secrets, insecure DOM usage, authentication risks, and dependency risks.

performance
Evaluate inefficient loops, unnecessary DOM operations, memory usage, repeated work, large resources, and loading performance.

codeQuality
Evaluate readability, naming, duplication, error handling, consistency, and coding practices.

architecture
Evaluate project organization, separation of concerns, modularity, scalability, and component responsibilities.

maintainability
Evaluate how easily the project can be understood, tested, extended, debugged, and maintained.

ISSUE RULES

Return a maximum of 8 meaningful issues.

Severity must be exactly one of:

Critical
High
Medium
Low

For every issue return:

severity
title
file
line
description
fix

Use line 0 only when the exact line cannot be determined.

CONTENT LIMITS

Keep the summary under 150 words.

The review field may contain Markdown, but keep it under 300 words.

Do not invent files or functionality that are not present in the provided project.

====================================================

Project ID

${projectId}

====================================================

Technology

Frontend: ${technology.frontend || "Unknown"}

Backend: ${technology.backend || "Unknown"}

Language: ${technology.language || "Unknown"}

Build Tool: ${technology.buildTool || "Unknown"}

Package Manager: ${technology.packageManager || "Unknown"}

====================================================

Project Structure

${projectStructure}

====================================================

Important Files

${importantFilesList || "No important files detected."}

====================================================

Source Code

${fileContents || "No readable source files were provided."}
`;
};

module.exports = {
    buildPrompt,
};