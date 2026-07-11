const fs = require("fs");
const path = require("path");

const detectTechnology = (projectPath) => {
    const result = {
        frontend: null,
        backend: null,
        language: null,
        buildTool: null,
        packageManager: null
    };

    // ---------- package.json ----------
    const packageJsonPath = path.join(projectPath, "package.json");

    if (fs.existsSync(packageJsonPath)) {

        const packageJson = JSON.parse(
            fs.readFileSync(packageJsonPath, "utf-8")
        );

        const deps = {
            ...packageJson.dependencies,
            ...packageJson.devDependencies
        };

        // Frontend
        if (deps.react) result.frontend = "React";
        if (deps.vue) result.frontend = "Vue";
        if (deps.angular) result.frontend = "Angular";
        if (deps.next) result.frontend = "Next.js";

        // Backend
        if (deps.express) result.backend = "Express";
        if (deps.nestjs) result.backend = "NestJS";

        // Language
        result.language = "JavaScript";

        // Package Manager
        result.packageManager = "npm";
    }

    // ---------- Build Tools ----------
    if (fs.existsSync(path.join(projectPath, "vite.config.js"))) {
        result.buildTool = "Vite";
    }

    if (fs.existsSync(path.join(projectPath, "next.config.js"))) {
        result.buildTool = "Next.js";
    }

    // ---------- Java ----------
    if (fs.existsSync(path.join(projectPath, "pom.xml"))) {
        result.backend = "Spring Boot";
        result.language = "Java";
    }

    // ---------- Python ----------
    if (fs.existsSync(path.join(projectPath, "requirements.txt"))) {
        result.language = "Python";
    }

    return result;
};

module.exports = {
    detectTechnology
};