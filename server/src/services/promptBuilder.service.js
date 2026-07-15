const buildPrompt = (projectContext) => {
    const {
        projectId,
        tree,
        technology,
        importantFiles,
        files
    } = projectContext;

    // Limit project tree size
    const projectStructure = JSON.stringify(tree, null, 2)
        .substring(0, 5000);

    // Show only first 20 important files
    const importantFilesList = importantFiles
        .slice(0, 20)
        .map(file => `- ${file.relativePath}`)
        .join("\n");

    // Show only files that were actually read
    const fileContents = files
        .filter(file => file.content)
        .slice(0, 8)
        .map(file => `
========================================
File: ${file.path}
========================================

${file.content.substring(0, 3000)}
`)
        .join("\n");

    return `
You are a Principal Software Architect and Senior Code Reviewer.

Analyze the following software project.

Analyze the software project carefully.

Return ONLY valid JSON.

Do NOT return Markdown.

Do NOT wrap the JSON inside triple backticks.

The JSON must follow the response schema exactly.

Limit yourself to:

• Maximum 8 issues
• Summary under 150 words
• Review under 300 words

Do not include any extra fields.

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

${importantFilesList}

====================================================

Code

${fileContents}
`;
};

module.exports = {
    buildPrompt
};