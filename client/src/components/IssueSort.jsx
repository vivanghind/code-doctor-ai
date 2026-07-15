function IssueSort({
    sortBy,
    onSortChange,
}) {
    return (
        <div className="issue-sort">
            <label htmlFor="issue-sort-select">
                Sort by
            </label>

            <select
                id="issue-sort-select"
                value={sortBy}
                onChange={(event) =>
                    onSortChange(event.target.value)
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
        </div>
    );
}

export default IssueSort;