import {
    useEffect,
    useMemo,
    useState,
} from "react";

import ReactMarkdown from "react-markdown";

import ProjectHealth from "./ProjectHealth";
import ScoreCard from "./ScoreCard";
import CategoryScores from "./CategoryScores";
import IssueStats from "./IssueStats";
import IssueFilter from "./IssueFilter";
import IssueCard from "./IssueCard";
import DownloadReportButton from "./DownloadReportButton";

function ReviewResult({ data, meta }) {
    const [activeFilter, setActiveFilter] =
        useState("All");

    const issues = useMemo(() => {
        return Array.isArray(data?.issues)
            ? data.issues
            : [];
    }, [data?.issues]);

    const filteredIssues = useMemo(() => {
        if (activeFilter === "All") {
            return issues;
        }

        return issues.filter((issue) => {
            const severity = String(
                issue?.severity || ""
            )
                .trim()
                .toLowerCase();

            return (
                severity ===
                activeFilter.toLowerCase()
            );
        });
    }, [issues, activeFilter]);

    useEffect(() => {
        setActiveFilter("All");
    }, [data]);

    if (!data) {
        return null;
    }

    const totalTime = Number(
        meta?.totalTime || 0
    );

    return (
        <section className="review-result">
            <div className="review-header">
                <div>
                    <h2>AI Code Review</h2>

                    <p>
                        Model:{" "}
                        {data.model || "Gemini"}
                    </p>
                </div>

                <div className="review-header-actions">
                    <DownloadReportButton
                        data={data}
                    />

                    {meta && (
                        <div className="review-meta">
                            <span>
                                {meta.cacheHit
                                    ? "Loaded from cache"
                                    : `${(
                                        totalTime / 1000
                                    ).toFixed(2)} seconds`}
                            </span>
                        </div>
                    )}
                </div>
            </div>

            <ProjectHealth
                score={data.score}
                categoryScores={
                    data.categoryScores
                }
                issues={issues}
            />

            <ScoreCard score={data.score} />

            <CategoryScores
                scores={data.categoryScores}
            />

            {data.summary && (
                <div className="summary-card">
                    <h2>Summary</h2>
                    <p>{data.summary}</p>
                </div>
            )}

            <IssueStats issues={issues} />

            {issues.length > 0 && (
                <div className="issues-card">
                    <div className="issues-heading">
                        <div>
                            <h2>Issues Found</h2>

                            <p>
                                Showing{" "}
                                {filteredIssues.length} of{" "}
                                {issues.length} issues
                            </p>
                        </div>
                    </div>

                    <IssueFilter
                        activeFilter={activeFilter}
                        onFilterChange={
                            setActiveFilter
                        }
                        issues={issues}
                    />

                    <div className="filtered-issues">
                        {filteredIssues.length > 0 ? (
                            filteredIssues.map(
                                (issue, index) => (
                                    <IssueCard
                                        key={`${issue.file}-${issue.line}-${index}`}
                                        issue={issue}
                                    />
                                )
                            )
                        ) : (
                            <div className="no-filtered-issues">
                                <h3>
                                    No {activeFilter}{" "}
                                    issues
                                </h3>

                                <p>
                                    This project has no
                                    issues matching the
                                    selected severity.
                                </p>
                            </div>
                        )}
                    </div>
                </div>
            )}

            {data.review && (
                <div className="markdown-content">
                    <h2>Full AI Review</h2>

                    <ReactMarkdown>
                        {data.review}
                    </ReactMarkdown>
                </div>
            )}
        </section>
    );
}

export default ReviewResult;