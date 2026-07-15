function IssueSearch({
    searchTerm,
    onSearchChange,
    resultCount,
}) {
    return (
        <div className="issue-search">
            <div className="issue-search-input-wrapper">
                <span className="issue-search-icon">
                    ⌕
                </span>

                <input
                    type="text"
                    value={searchTerm}
                    onChange={(event) =>
                        onSearchChange(event.target.value)
                    }
                    placeholder="Search issues..."
                    aria-label="Search issues"
                    autoComplete="off"
                    spellCheck="false"
                    onKeyDown={(event) => {
                        if (event.key === "Escape") {
                            onSearchChange("");
                        }
                    }}
                />

                {searchTerm && (
                    <button
                        type="button"
                        className="issue-search-clear"
                        onClick={() => onSearchChange("")}
                        aria-label="Clear search"
                    >
                        Clear
                    </button>
                )}
            </div>

            <span className="issue-search-count">
                {resultCount}{" "}
                {resultCount === 1
                    ? "result"
                    : "results"}
            </span>
        </div>
    );
}

export default IssueSearch;