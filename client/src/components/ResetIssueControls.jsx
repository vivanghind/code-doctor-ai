function ResetIssueControls({
    onReset,
    disabled = false,
}) {
    return (
        <button
            type="button"
            className="reset-issue-controls"
            onClick={onReset}
            disabled={disabled}
            aria-label="Reset issue search, filters, and sorting"
        >
            <span aria-hidden="true">↺</span>
            Reset Controls
        </button>
    );
}

export default ResetIssueControls;