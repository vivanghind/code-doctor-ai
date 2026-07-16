const fs = require("fs");
const path = require("path");

const IGNORED_DIRECTORIES = new Set([
    "node_modules",
    ".git",
    "dist",
    "build",
    "coverage",
    ".next",
    ".cache",
    ".idea",
    ".vscode",
]);

const MAX_SCAN_DEPTH = 6;

const collectProjectFiles = (projectPath) => {
    const files = [];

    const walk = (directory, depth) => {
        if (depth > MAX_SCAN_DEPTH) {
            return;
        }

        let entries;

        try {
            entries = fs.readdirSync(directory, {
                withFileTypes: true,
            });
        } catch (error) {
            console.warn(
                `Unable to inspect directory: ${directory}`,
                error.message
            );

            return;
        }

        for (const entry of entries) {
            if (
                entry.isDirectory() &&
                IGNORED_DIRECTORIES.has(entry.name)
            ) {
                continue;
            }

            const fullPath = path.join(
                directory,
                entry.name
            );

            if (entry.isDirectory()) {
                walk(fullPath, depth + 1);
            } else if (entry.isFile()) {
                files.push(fullPath);
            }
        }
    };

    walk(projectPath, 0);

    return files;
};

const findFile = (files, fileName) => {
    return files.find(
        (filePath) =>
            path.basename(filePath).toLowerCase() ===
            fileName.toLowerCase()
    );
};

const hasExtension = (files, extensions) => {
    return files.some((filePath) =>
        extensions.includes(
            path.extname(filePath).toLowerCase()
        )
    );
};

const readJsonSafely = (filePath) => {
    if (!filePath) {
        return null;
    }

    try {
        return JSON.parse(
            fs.readFileSync(filePath, "utf8")
        );
    } catch (error) {
        console.warn(
            `Unable to parse JSON file: ${filePath}`,
            error.message
        );

        return null;
    }
};

const readTextSafely = (filePath) => {
    if (!filePath) {
        return "";
    }

    try {
        return fs.readFileSync(
            filePath,
            "utf8"
        );
    } catch {
        return "";
    }
};

const detectTechnology = (projectPath) => {
    const result = {
        frontend: null,
        backend: null,
        language: null,
        buildTool: null,
        packageManager: null,
    };

    const files =
        collectProjectFiles(projectPath);

    const packageJsonPath =
        findFile(files, "package.json");

    const packageJson =
        readJsonSafely(packageJsonPath);

    const dependencies = {
        ...(packageJson?.dependencies || {}),
        ...(packageJson?.devDependencies || {}),
    };

    /*
     * Frontend frameworks
     */

    if (
        dependencies.next ||
        findFile(files, "next.config.js") ||
        findFile(files, "next.config.mjs")
    ) {
        result.frontend = "Next.js";
    } else if (dependencies.react) {
        result.frontend = "React";
    } else if (dependencies.vue) {
        result.frontend = "Vue";
    } else if (
        dependencies["@angular/core"]
    ) {
        result.frontend = "Angular";
    } else if (dependencies.svelte) {
        result.frontend = "Svelte";
    } else if (
        findFile(files, "index.html") ||
        findFile(files, "index.htm")
    ) {
        result.frontend = "HTML";
    }

    /*
     * Backend frameworks
     */

    if (dependencies["@nestjs/core"]) {
        result.backend = "NestJS";
    } else if (dependencies.express) {
        result.backend = "Express";
    } else if (dependencies.fastify) {
        result.backend = "Fastify";
    } else if (dependencies.koa) {
        result.backend = "Koa";
    }

    /*
     * Java and Spring
     */

    const pomPath =
        findFile(files, "pom.xml");

    if (pomPath) {
        result.language = "Java";

        const pomContent =
            readTextSafely(pomPath);

        if (
            pomContent.includes(
                "spring-boot"
            )
        ) {
            result.backend = "Spring Boot";
        }
    }

    /*
     * Python frameworks
     */

    const requirementsPath =
        findFile(files, "requirements.txt");

    if (requirementsPath) {
        result.language = "Python";

        const requirements =
            readTextSafely(
                requirementsPath
            ).toLowerCase();

        if (
            requirements.includes("django")
        ) {
            result.backend = "Django";
        } else if (
            requirements.includes("fastapi")
        ) {
            result.backend = "FastAPI";
        } else if (
            requirements.includes("flask")
        ) {
            result.backend = "Flask";
        }
    }

    /*
     * Language detection
     */

    if (
        hasExtension(files, [
            ".ts",
            ".tsx",
        ]) ||
        findFile(files, "tsconfig.json")
    ) {
        result.language = "TypeScript";
    } else if (
        !result.language &&
        hasExtension(files, [
            ".js",
            ".jsx",
            ".mjs",
            ".cjs",
        ])
    ) {
        result.language = "JavaScript";
    } else if (
        !result.language &&
        hasExtension(files, [".java"])
    ) {
        result.language = "Java";
    } else if (
        !result.language &&
        hasExtension(files, [".py"])
    ) {
        result.language = "Python";
    } else if (
        !result.language &&
        hasExtension(files, [".php"])
    ) {
        result.language = "PHP";
    } else if (
        !result.language &&
        hasExtension(files, [".dart"])
    ) {
        result.language = "Dart";
    }

    /*
     * Build-tool detection
     */

    if (
        dependencies.vite ||
        findFile(files, "vite.config.js") ||
        findFile(files, "vite.config.ts") ||
        findFile(files, "vite.config.mjs")
    ) {
        result.buildTool = "Vite";
    } else if (
        dependencies.webpack ||
        findFile(files, "webpack.config.js")
    ) {
        result.buildTool = "Webpack";
    } else if (
        dependencies.parcel
    ) {
        result.buildTool = "Parcel";
    } else if (
        result.frontend === "Next.js"
    ) {
        result.buildTool = "Next.js";
    } else if (
        findFile(files, "index.html") ||
        findFile(files, "index.htm")
    ) {
        result.buildTool = "Static";
    }

    /*
     * Package-manager detection
     */

    if (
        findFile(files, "pnpm-lock.yaml")
    ) {
        result.packageManager = "pnpm";
    } else if (
        findFile(files, "yarn.lock")
    ) {
        result.packageManager = "Yarn";
    } else if (
        findFile(files, "bun.lockb") ||
        findFile(files, "bun.lock")
    ) {
        result.packageManager = "Bun";
    } else if (
        findFile(files, "package-lock.json") ||
        packageJsonPath
    ) {
        result.packageManager = "npm";
    }

    return result;
};

module.exports = {
    detectTechnology,
};