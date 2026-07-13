import ReviewResult from "./ReviewResult";
import { useState } from "react";
import { reviewProject } from "../services/reviewService";

function UploadBox() {
    const [workspacePath, setWorkspacePath] = useState("");
    const [result, setResult] = useState(null);
    const [loading, setLoading] = useState(false);
    const [errorMessage, setErrorMessage] = useState("");

    const handleReview = async () => {
        if (!workspacePath.trim() || loading) {
            return;
        }

        setLoading(true);
        setResult(null);
        setErrorMessage("");

        try {
            const response = await reviewProject(workspacePath.trim());

            if (!response.success) {
                throw new Error(response.error || "Review failed.");
            }

            setResult(response);
        } catch (error) {
            console.error(error);
            setErrorMessage(error.message || "Something went wrong.");
        } finally {
            setLoading(false);
        }
    };

    return (
        <section>
            <h2>Review Project</h2>

            <input
                type="text"
                placeholder="Enter Workspace ID"
                value={workspacePath}
                onChange={(event) => setWorkspacePath(event.target.value)}
                disabled={loading}
            />

            <br />
            <br />

            <button
                type="button"
                onClick={handleReview}
                disabled={loading || !workspacePath.trim()}
            >
                {loading ? "Reviewing..." : "Review Project"}
            </button>

            {errorMessage && <p>{errorMessage}</p>}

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