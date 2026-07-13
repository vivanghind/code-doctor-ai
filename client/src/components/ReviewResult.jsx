function ReviewResult({ data }) {
    if (!data) return null;

    return (
        <div>
            <h2>AI Review</h2>

            <p>
                <strong>Review:</strong>
            </p>
            <p>{data.review}</p>

            <br />

            <p>
                <strong>Generated Prompt:</strong>
            </p>

            <pre
                style={{
                    whiteSpace: "pre-wrap",
                    textAlign: "left",
                    padding: "10px",
                    border: "1px solid #444",
                    borderRadius: "8px",
                    overflowX: "auto",
                }}
            >
                {data.prompt}
            </pre>
        </div>
    );
}

export default ReviewResult;