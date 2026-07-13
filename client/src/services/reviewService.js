const API_URL = "http://localhost:5000";

export const reviewProject = async (workspacePath) => {
    const response = await fetch(`${API_URL}/api/review`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
        },
        body: JSON.stringify({ workspacePath }),
    });

    const data = await response.json();

    if (!response.ok) {
        throw new Error(data.error || `Request failed with status ${response.status}`);
    }

    return data;
};