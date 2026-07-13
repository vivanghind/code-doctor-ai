const buildPrompt = (projectContext) => {

    const {
        projectId,
        tree,
        technology,
        importantFiles,
        files
    } = projectContext;

    const projectStructure = JSON.stringify(tree, null, 2);

    const importantFilesList = importantFiles
        .map(file => `- ${file.relativePath}`)
        .join("\n");

    const fileContents = files
        .map(file => `
==============================
File: ${file.path}
==============================

${file.content}
`)
        .join("\n");

    return `
You are an expert software architect and senior software engineer.

Analyze the following software project.

========================================
Project ID
========================================

${projectId}

========================================
Technology
========================================

Frontend: ${technology.frontend || "Unknown"}
Backend: ${technology.backend || "Unknown"}
Language: ${technology.language || "Unknown"}
Build Tool: ${technology.buildTool || "Unknown"}
Package Manager: ${technology.packageManager || "Unknown"}

========================================
Project Structure
========================================

${projectStructure}

========================================
Important Files
========================================

${importantFilesList}

========================================
File Contents
========================================

${fileContents}
`;
};

module.exports = {
    buildPrompt
};