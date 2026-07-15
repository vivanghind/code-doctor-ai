const getDirectionLabel = (
    sortBy,
    sortDirection
) => {
    if (sortBy === "file") {
        return sortDirection === "asc"
            ? "A → Z"
            : "Z → A";
    }

    if (sortBy === "line") {
        return sortDirection === "asc"
            ? "Lowest → Highest"
            : "Highest → Lowest";
    }

    return sortDirection === "asc"
        ? "High → Low"
        : "Low → High";
};

function IssueSort({
    sortBy,
    onSortChange,
    sortDirection,
    onDirectionChange,
}) {
    const directionLabel = getDirectionLabel(
        sortBy,
        sortDirection
    );

    const handleDirectionToggle = () => {
        onDirectionChange(
            sortDirection === "asc"
                ? "desc"
                : "asc"
        );
    };

    return (
        <div className="issue-sort">
            <label htmlFor="issue-sort-select">
                Sort issues
            </label>

            <div className="issue-sort-controls">
                <select
                    id="issue-sort-select"
                    value={sortBy}
                    onChange={(event) =>
                        onSortChange(
                            event.target.value
                        )
                    }
                >
                    <option value="severity">
                        Severity
                    </option>

                    <option value="file">
                        File name
                    </option>

                    <option value="line">
                        Line number
                    </option>
                </select>

                <button
                    type="button"
                    className="sort-direction-button"
                    onClick={handleDirectionToggle}
                    aria-label={`Change sorting direction. Current order: ${directionLabel}`}
                    title={`Current order: ${directionLabel}`}
                >
                    <span aria-hidden="true">
                        {sortDirection === "asc"
                            ? "↑"
                            : "↓"}
                    </span>

                    {directionLabel}
                </button>
            </div>
        </div>
    );
}

export default IssueSort;