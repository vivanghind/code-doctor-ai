function ProblematicFiles({
    issues = [],
}) {
    const fileMap = {};

    issues.forEach((issue) => {
        const file =
            issue?.file || "Unknown File";

        fileMap[file] =
            (fileMap[file] || 0) + 1;
    });

    const topFiles = Object.entries(fileMap)
        .sort((a, b) => b[1] - a[1])
        .slice(0, 5);

    return (
        <section className="problematic-files-card">
            <div className="problematic-header">
                <h2>Most Problematic Files</h2>

                <p>
                    Files containing the highest
                    number of issues.
                </p>
            </div>

            <div className="problematic-list">
                {topFiles.length > 0 ? (
                    topFiles.map(
                        ([file, count]) => (
                            <div
                                key={file}
                                className="problematic-item"
                            >
                                <div>
                                    <strong>
                                        {file}
                                    </strong>
                                </div>

                                <span>
                                    {count}{" "}
                                    {count === 1
                                        ? "issue"
                                        : "issues"}
                                </span>
                            </div>
                        )
                    )
                ) : (
                    <p>
                        No issues detected.
                    </p>
                )}
            </div>
        </section>
    );
}

export default ProblematicFiles;