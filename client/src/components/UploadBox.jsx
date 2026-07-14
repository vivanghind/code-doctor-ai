import { useState } from "react";

import ReviewResult from "./ReviewResult";

import {
    uploadProject,
} from "../services/uploadService";

import {
    reviewProject,
} from "../services/reviewService";

const MAX_FILE_SIZE =
    1000 * 1024 * 1024; // 1000 MB

function UploadBox() {
    const [
        selectedFile,
        setSelectedFile,
    ] = useState(null);

    const [result, setResult] =
        useState(null);

    const [loading, setLoading] =
        useState(false);

    const [
        statusMessage,
        setStatusMessage,
    ] = useState("");

    const [
        errorMessage,
        setErrorMessage,
    ] = useState("");

    const handleFileChange = (
        event
    ) => {
        const file =
            event.target.files?.[0];

        setResult(null);
        setErrorMessage("");
        setStatusMessage("");

        if (!file) {
            setSelectedFile(null);
            return;
        }

        const isZip = file.name
            .toLowerCase()
            .endsWith(".zip");

        if (!isZip) {
            setSelectedFile(null);

            setErrorMessage(
                "Please select a ZIP file only."
            );

            event.target.value = "";
            return;
        }

        if (file.size > MAX_FILE_SIZE) {
            setSelectedFile(null);

            setErrorMessage(
                "ZIP file must be smaller than 1000 MB."
            );

            event.target.value = "";
            return;
        }

        setSelectedFile(file);
    };

    const handleUploadAndReview =
        async () => {
            if (
                !selectedFile ||
                loading
            ) {
                return;
            }

            setLoading(true);
            setResult(null);
            setErrorMessage("");

            try {
                setStatusMessage(
                    "Uploading and extracting project..."
                );

                const uploadResponse =
                    await uploadProject(
                        selectedFile
                    );

                setStatusMessage(
                    "Reviewing project with AI..."
                );

                const reviewResponse =
                    await reviewProject(
                        uploadResponse.projectId
                    );

                setResult(reviewResponse);

                setStatusMessage(
                    "Review completed successfully."
                );
            } catch (error) {
                console.error(error);

                setStatusMessage("");

                setErrorMessage(
                    error.message ||
                    "Something went wrong."
                );
            } finally {
                setLoading(false);
            }
        };

    return (
        <section className="upload-section">
            <h2>Upload Project</h2>

            <div className="upload-box">
                <input
                    id="project-zip"
                    type="file"
                    accept=".zip,application/zip"
                    onChange={
                        handleFileChange
                    }
                    disabled={loading}
                />

                {selectedFile && (
                    <p className="selected-file">
                        Selected:{" "}
                        {selectedFile.name}
                    </p>
                )}

                <button
                    type="button"
                    onClick={
                        handleUploadAndReview
                    }
                    disabled={
                        !selectedFile ||
                        loading
                    }
                >
                    {loading
                        ? "Processing..."
                        : "Upload and Review"}
                </button>
            </div>

            {statusMessage && (
                <p className="status-message">
                    {statusMessage}
                </p>
            )}

            {errorMessage && (
                <p className="error-message">
                    {errorMessage}
                </p>
            )}

            {result && (
                <ReviewResult
                    data={result.data}
                    meta={result.meta}
                />
            )}
        </section>
    );
}

export default UploadBox;