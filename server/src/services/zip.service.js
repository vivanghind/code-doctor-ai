const AdmZip = require("adm-zip");
const fs = require("fs");
const path = require("path");

const MAX_EXTRACTED_SIZE =
    5 * 1024 * 1024 * 1024; // 5 GB

const MAX_FILE_COUNT = 50000;

const workspaceDirectory = path.join(
    __dirname,
    "../../storage/workspace"
);

fs.mkdirSync(workspaceDirectory, {
    recursive: true,
});

const validateZipEntries = (
    entries,
    extractPath
) => {
    if (entries.length === 0) {
        throw new Error(
            "The uploaded ZIP file is empty."
        );
    }

    if (entries.length > MAX_FILE_COUNT) {
        throw new Error(
            `ZIP contains too many files. Maximum allowed is ${MAX_FILE_COUNT}.`
        );
    }

    const safeRoot =
        `${path.resolve(extractPath)}${path.sep}`;

    let totalExtractedSize = 0;

    for (const entry of entries) {
        const destinationPath = path.resolve(
            extractPath,
            entry.entryName
        );

        const isInsideWorkspace =
            destinationPath.startsWith(safeRoot);

        if (!isInsideWorkspace) {
            throw new Error(
                "Unsafe ZIP file path detected."
            );
        }

        if (!entry.isDirectory) {
            totalExtractedSize += Number(
                entry.header?.size || 0
            );
        }

        if (
            totalExtractedSize >
            MAX_EXTRACTED_SIZE
        ) {
            throw new Error(
                "Extracted project size exceeds 5 GB."
            );
        }
    }
};

const extractZip = (zipPath, projectId) => {
    if (!fs.existsSync(zipPath)) {
        throw new Error(
            "Uploaded ZIP file was not found."
        );
    }

    const safeProjectId = String(projectId)
        .replace(/[^a-zA-Z0-9-_]/g, "");

    if (!safeProjectId) {
        throw new Error("Invalid project ID.");
    }

    const extractPath = path.join(
        workspaceDirectory,
        safeProjectId
    );

    if (fs.existsSync(extractPath)) {
        fs.rmSync(extractPath, {
            recursive: true,
            force: true,
        });
    }

    fs.mkdirSync(extractPath, {
        recursive: true,
    });

    try {
        const zip = new AdmZip(zipPath);
        const entries = zip.getEntries();

        validateZipEntries(
            entries,
            extractPath
        );

        zip.extractAllTo(extractPath, true);

        return extractPath;
    } catch (error) {
        fs.rmSync(extractPath, {
            recursive: true,
            force: true,
        });

        throw error;
    }
};

module.exports = {
    extractZip,
};