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
import IssueSearch from "./IssueSearch";
import IssueSort from "./IssueSort";
import IssueFilter from "./IssueFilter";
import IssueCard from "./IssueCard";
import DownloadReportButton from "./DownloadReportButton";

const SEVERITY_ORDER = {
    critical: 0,
    high: 1,
    medium: 2,
    low: 3,
};

function ReviewResult({ data, meta }) {
    const [activeFilter, setActiveFilter] =
        useState("All");

    const [searchTerm, setSearchTerm] =
        useState("");

    const [sortBy, setSortBy] =
        useState("severity");

    const issues = useMemo(() => {
        return Array.isArray(data?.issues)
            ? data.issues
            : [];
    }, [data?.issues]);

    const filteredAndSortedIssues =
        useMemo(() => {
            const normalizedSearch = searchTerm
                .trim()
                .toLowerCase();

            const filtered = issues.filter(
                (issue) => {
                    const severity = String(
                        issue?.severity || ""
                    )
                        .trim()
                        .toLowerCase();

                    const matchesSeverity =
                        activeFilter === "All" ||
                        severity ===
                        activeFilter.toLowerCase();

                    if (!matchesSeverity) {
                        return false;
                    }

                    if (!normalizedSearch) {
                        return true;
                    }

                    const searchableContent = [
                        issue?.title,
                        issue?.file,
                        issue?.description,
                        issue?.fix,
                    ]
                        .map((value) =>
                            String(
                                value || ""
                            ).toLowerCase()
                        )
                        .join(" ");

                    return searchableContent.includes(
                        normalizedSearch
                    );
                }
            );

            return [...filtered].sort(
                (firstIssue, secondIssue) => {
                    if (sortBy === "file") {
                        const firstFile = String(
                            firstIssue?.file || ""
                        );

                        const secondFile = String(
                            secondIssue?.file || ""
                        );

                        return firstFile.localeCompare(
                            secondFile,
                            undefined,
                            {
                                sensitivity: "base",
                            }
                        );
                    }

                    if (sortBy === "line") {
                        const firstLine = Number(
                            firstIssue?.line
                        );

                        const secondLine = Number(
                            secondIssue?.line
                        );

                        const safeFirstLine =
                            Number.isFinite(
                                firstLine
                            ) && firstLine > 0
                                ? firstLine
                                : Number.POSITIVE_INFINITY;

                        const safeSecondLine =
                            Number.isFinite(
                                secondLine
                            ) && secondLine > 0
                                ? secondLine
                                : Number.POSITIVE_INFINITY;

                        return (
                            safeFirstLine -
                            safeSecondLine
                        );
                    }

                    const firstSeverity =
                        String(
                            firstIssue?.severity ||
                            ""
                        )
                            .trim()
                            .toLowerCase();

                    const secondSeverity =
                        String(
                            secondIssue?.severity ||
                            ""
                        )
                            .trim()
                            .toLowerCase();

                    const firstRank =
                        SEVERITY_ORDER[
                        firstSeverity
                        ] ?? 4;

                    const secondRank =
                        SEVERITY_ORDER[
                        secondSeverity
                        ] ?? 4;

                    return firstRank - secondRank;
                }
            );
        }, [
            issues,
            activeFilter,
            searchTerm,
            sortBy,
        ]);

    useEffect(() => {
        setActiveFilter("All");
        setSearchTerm("");
        setSortBy("severity");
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
                                        totalTime /
                                        1000
                                    ).toFixed(
                                        2
                                    )} seconds`}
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
                                {
                                    filteredAndSortedIssues.length
                                }{" "}
                                of {issues.length} issues
                            </p>
                        </div>
                    </div>

                    <IssueSearch
                        searchTerm={searchTerm}
                        onSearchChange={
                            setSearchTerm
                        }
                        resultCount={
                            filteredAndSortedIssues.length
                        }
                    />

                    <IssueSort
                        sortBy={sortBy}
                        onSortChange={setSortBy}
                    />

                    <IssueFilter
                        activeFilter={activeFilter}
                        onFilterChange={
                            setActiveFilter
                        }
                        issues={issues}
                    />

                    <div className="filtered-issues">
                        {filteredAndSortedIssues.length >
                            0 ? (
                            filteredAndSortedIssues.map(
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
                                    No matching issues
                                </h3>

                                <p>
                                    Try another search
                                    term or select a
                                    different severity.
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