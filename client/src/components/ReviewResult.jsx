import ReactMarkdown from "react-markdown";
import ProjectHealth from "./ProjectHealth";
import ScoreCard from "./ScoreCard";
import CategoryScores from "./CategoryScores";
import IssueStats from "./IssueStats";
import IssueCard from "./IssueCard";

function ReviewResult({ data, meta }) {
    if (!data) return null;

    const review = data.review;
    const score = data.score;
    const categoryScores = data.categoryScores;
    const summary = data.summary;

    const issues = Array.isArray(data.issues)
        ? data.issues
        : [];

    return (
        <section className="review-result">
            <div className="review-header">
                <div>
                    <h2>AI Code Review</h2>

                    <p>
                        Model: {data.model || "Gemini"}
                    </p>
                </div>

                {meta && (
                    <div className="review-meta">
                        <span>
                            {meta.cacheHit
                                ? "Loaded from cache"
                                : `${(
                                    Number(meta.totalTime || 0) /
                                    1000
                                ).toFixed(2)} seconds`}
                        </span>
                    </div>
                )}
            </div>

            <ProjectHealth
                score={score}
                categoryScores={categoryScores}
                issues={issues}
            />

            <ScoreCard score={score} />

            <CategoryScores
                scores={categoryScores}
            />

            {summary && (
                <div className="summary-card">
                    <h2>Summary</h2>
                    <p>{summary}</p>
                </div>
            )}

            <IssueStats issues={issues} />

            {issues.length > 0 && (
                <div className="issues-card">
                    <h2>Issues Found</h2>

                    {issues.map((issue, index) => (
                        <IssueCard
                            key={`${issue.file}-${issue.line}-${index}`}
                            issue={issue}
                        />
                    ))}
                </div>
            )}

            {review && (
                <div className="markdown-content">
                    <h2>Full AI Review</h2>

                    <ReactMarkdown>
                        {review}
                    </ReactMarkdown>
                </div>
            )}
        </section>
    );
}

export default ReviewResult;