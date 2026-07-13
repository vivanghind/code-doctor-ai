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
        .slice(0, 15)
        .map(file => `
========================================
File: ${file.path}
========================================

${file.content}
`)
        .join("\n");

    return `
You are a Principal Software Architect and Senior Code Reviewer.

Analyze the following software project.

Return your answer ONLY in Markdown.

Your report MUST contain the following sections:

# Overall Score (out of 10)

# Project Summary

# Technology Stack

# Architecture Review

# Code Quality

# Security Issues

# Performance Issues

# Best Practices

# Bugs / Risks

# Suggested Improvements

# Conclusion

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