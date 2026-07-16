function AIVerdict({ data }) {
    const score = Number(data.score || 0);

    let verdict = "Needs Improvement";
    let color = "#ef4444";

    if (score >= 8.5) {
        verdict = "Excellent";
        color = "#22c55e";
    } else if (score >= 7) {
        verdict = "Good";
        color = "#3b82f6";
    } else if (score >= 5) {
        verdict = "Fair";
        color = "#f59e0b";
    }

    return (
        <section className="ai-verdict-card">
            <div className="ai-header">
                <h2>🤖 AI Verdict</h2>

                <p>
                    Overall assessment of your
                    project.
                </p>
            </div>

            <div className="verdict-content">
                <div
                    className="verdict-score"
                    style={{
                        borderColor: color,
                    }}
                >
                    <strong>{score}/10</strong>

                    <span>{verdict}</span>
                </div>

                <div className="verdict-summary">
                    <h3>Summary</h3>

                    <p>{data.summary}</p>
                </div>
            </div>
        </section>
    );
}

export default AIVerdict;