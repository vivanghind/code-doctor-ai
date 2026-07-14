import ReactMarkdown from "react-markdown";
import ScoreCard from "./ScoreCard";
import IssueCard from "./IssueCard";

function ReviewResult({ data, meta }) {
    if (!data) {
        return null;
    }

    const review = data.review;

    // Future JSON fields
    const score = data.score;
    const summary = data.summary;
    const issues = data.issues;

    return (
        <section className="review-result">

            <div className="review-header">
                <div>
                    <h2>AI Code Review</h2>
                    <p>Model: {data.model || "Gemini"}</p>
                </div>

                {meta && (
                    <div className="review-meta">
                        <span>
                            {meta.cacheHit
                                ? "Loaded from cache"
                                : `${(meta.totalTime / 1000).toFixed(2)} seconds`}
                        </span>
                    </div>
                )}
            </div>

            {/* Future Dashboard */}

            <ScoreCard score={score} />

            {summary && (
                <div className="summary-card">
                    <h2>Summary</h2>
                    <p>{summary}</p>
                </div>
            )}

            {issues && issues.length > 0 && (
                <div className="issues-card">

                    <h2>Issues Found</h2>

                    {issues.map((issue, index) => (
                        <IssueCard
                            key={index}
                            issue={issue}
                        />
                    ))}

                </div>
            )}

            {/* Current Markdown */}

            {review && (
                <div className="markdown-content">
                    <ReactMarkdown>
                        {review}
                    </ReactMarkdown>
                </div>
            )}

        </section>
    );
}

export default ReviewResult;