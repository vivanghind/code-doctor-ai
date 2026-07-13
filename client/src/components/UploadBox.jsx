import ReviewResult from "./ReviewResult";
import { useState } from "react";
import { reviewProject } from "../services/reviewService";

function UploadBox() {
    const [workspacePath, setWorkspacePath] = useState("");
    const [result, setResult] = useState(null);

    const handleReview = async () => {
        if (!workspacePath) {
            alert("Enter a workspace ID");
            return;
        }

        try {
            const response = await reviewProject(workspacePath);
            setResult(response);
        } catch (error) {
            console.error(error);
            alert("Something went wrong.");
        }
    };

    return (
        <section>
            <h2>Review Project</h2>

            <input
                type="text"
                placeholder="Enter Workspace ID"
                value={workspacePath}
                onChange={(e) => setWorkspacePath(e.target.value)}
            />

            <br />
            <br />

            <button onClick={handleReview}>
                Review Project
            </button>

            <br />
            <br />

            {result && (
                <ReviewResult data={result?.data} />
            )}
        </section>
    );
}

export default UploadBox;