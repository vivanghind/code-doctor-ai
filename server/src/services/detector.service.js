const fs = require("fs");
const path = require("path");

const detectTechnology = (projectPath) => {
    const result = {
        frontend: null,
        backend: null,
        language: null,
        buildTool: null,
        packageManager: null,
    };

    const hasFile = (file) =>
        fs.existsSync(path.join(projectPath, file));

    // -------------------------------------------------
    // package.json
    // -------------------------------------------------

    const packageJsonPath = path.join(
        projectPath,
        "package.json"
    );

    if (fs.existsSync(packageJsonPath)) {

        const packageJson = JSON.parse(
            fs.readFileSync(packageJsonPath, "utf8")
        );

        const deps = {

            ...(packageJson.dependencies || {}),

            ...(packageJson.devDependencies || {}),

        };

        // ---------------- Frontend ----------------

        if (deps.react)
            result.frontend = "React";

        else if (deps.vue)
            result.frontend = "Vue";

        else if (deps.angular)
            result.frontend = "Angular";

        else if (deps.next)
            result.frontend = "Next.js";

        // ---------------- Backend ----------------

        if (deps.express)
            result.backend = "Express";

        else if (deps.nestjs)
            result.backend = "NestJS";

        else if (deps.fastify)
            result.backend = "Fastify";

        // ---------------- Language ----------------

        if (deps.typescript)
            result.language = "TypeScript";

        else
            result.language = "JavaScript";

        // ---------------- Package Manager ----------------

        if (hasFile("pnpm-lock.yaml"))
            result.packageManager = "pnpm";

        else if (hasFile("yarn.lock"))
            result.packageManager = "Yarn";

        else
            result.packageManager = "npm";
    }

    // -------------------------------------------------
    // Build Tools
    // -------------------------------------------------

    if (
        hasFile("vite.config.js") ||
        hasFile("vite.config.ts")
    ) {
        result.buildTool = "Vite";
    }

    if (
        hasFile("webpack.config.js")
    ) {
        result.buildTool = "Webpack";
    }

    if (
        hasFile("next.config.js")
    ) {
        result.buildTool = "Next.js";
    }

    // -------------------------------------------------
    // Java
    // -------------------------------------------------

    if (hasFile("pom.xml")) {

        result.language = "Java";

        result.backend = "Spring Boot";

    }

    // -------------------------------------------------
    // Python
    // -------------------------------------------------

    if (hasFile("requirements.txt")) {

        result.language = "Python";

    }

    // -------------------------------------------------
    // Static HTML Project Detection
    // -------------------------------------------------

    if (
        !result.frontend &&
        hasFile("index.html")
    ) {

        result.frontend = "HTML";

    }

    if (
        !result.language &&
        (
            hasFile("script.js") ||
            hasFile("index.js") ||
            hasFile("main.js")
        )
    ) {

        result.language = "JavaScript";

    }

    if (
        !result.buildTool &&
        hasFile("index.html")
    ) {

        result.buildTool = "Static";

    }

    return result;
};

module.exports = {

    detectTechnology,

};