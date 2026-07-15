const FILTERS = [
    "All",
    "Critical",
    "High",
    "Medium",
    "Low",
];

function IssueFilter({
    activeFilter,
    onFilterChange,
    issues = [],
}) {
    const getCount = (filter) => {
        if (filter === "All") {
            return issues.length;
        }

        return issues.filter((issue) => {
            const severity = String(
                issue?.severity || ""
            )
                .trim()
                .toLowerCase();

            return severity === filter.toLowerCase();
        }).length;
    };

    if (issues.length === 0) {
        return null;
    }

    return (
        <div className="issue-filter">
            {FILTERS.map((filter) => (
                <button
                    key={filter}
                    type="button"
                    className={
                        activeFilter === filter
                            ? "issue-filter-button active"
                            : "issue-filter-button"
                    }
                    onClick={() =>
                        onFilterChange(filter)
                    }
                >
                    {filter}

                    <span>
                        {getCount(filter)}
                    </span>
                </button>
            ))}
        </div>
    );
}

export default IssueFilter;