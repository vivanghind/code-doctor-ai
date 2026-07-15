import { useEffect, useRef, useState } from "react";

const copyUsingFallback = (text) => {
    const textarea = document.createElement("textarea");

    textarea.value = text;
    textarea.style.position = "fixed";
    textarea.style.opacity = "0";

    document.body.appendChild(textarea);

    textarea.focus();
    textarea.select();

    const copied = document.execCommand("copy");

    textarea.remove();

    return copied;
};

function CopyFixButton({ issue }) {
    const [status, setStatus] = useState("idle");
    const timerRef = useRef(null);

    useEffect(() => {
        return () => {
            if (timerRef.current) {
                clearTimeout(timerRef.current);
            }
        };
    }, []);

    const buildFixPrompt = () => {
        const lineNumber = Number(issue?.line);

        return `You are a senior software engineer.

Fix the following code issue safely and professionally.

Issue: ${issue?.title || "Untitled issue"}
Severity: ${issue?.severity || "Unknown"}
File: ${issue?.file || "Unknown file"}
Line: ${Number.isFinite(lineNumber) && lineNumber > 0
                ? lineNumber
                : "Not specified"
            }

Problem:
${issue?.description || "No description provided."}

Suggested Fix:
${issue?.fix || "No suggested fix provided."}

Instructions:
- Inspect the existing code before changing anything.
- Make the smallest safe change that fixes the issue.
- Do not break existing functionality.
- Do not invent files, functions, or dependencies.
- Follow the project's current architecture and coding style.
- Show the exact files changed.
- Explain the fix briefly after implementation.`;
    };

    const handleCopy = async () => {
        const prompt = buildFixPrompt();

        try {
            if (
                navigator.clipboard &&
                window.isSecureContext
            ) {
                await navigator.clipboard.writeText(
                    prompt
                );
            } else {
                const copied = copyUsingFallback(prompt);

                if (!copied) {
                    throw new Error(
                        "Clipboard copy failed."
                    );
                }
            }

            setStatus("copied");
        } catch (error) {
            console.error(
                "Unable to copy fix prompt:",
                error
            );

            setStatus("error");
        }

        if (timerRef.current) {
            clearTimeout(timerRef.current);
        }

        timerRef.current = setTimeout(() => {
            setStatus("idle");
        }, 2000);
    };

    const buttonText = {
        idle: "Copy Fix Prompt",
        copied: "Prompt Copied",
        error: "Copy Failed",
    };

    return (
        <button
            type="button"
            className={`copy-fix-button ${status}`}
            onClick={handleCopy}
        >
            {buttonText[status]}
        </button>
    );
}

export default CopyFixButton;