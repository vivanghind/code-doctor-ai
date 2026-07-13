import ReactMarkdown from "react-markdown";

function ReviewResult({ data, meta }) {
    const review = data?.review;

    if (!review) {
        return null;
    }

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

            <div className="markdown-content">
                <ReactMarkdown>{review}</ReactMarkdown>
            </div>
        </section>
    );
}

export default ReviewResult;