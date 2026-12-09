const API_BASE_URL = "http://localhost:8081/api/v1";

// TODO: replace with the logged-in account once login exists.
const ACCOUNT_ID = 1;

// Sends a request to the API and returns the parsed JSON (or null for 204).
// On an error status it throws an Error with .status and .body filled in.
async function apiRequest(path, options = {}) {
    const response = await fetch(API_BASE_URL + path, {
        headers: { "Content-Type": "application/json" },
        ...options
    });

    if (!response.ok) {
        let body = null;

        try {
            body = await response.json();
        }
        catch (parseError) {
            // the error response had no JSON body
        }

        const error = new Error("Request failed with status " + response.status);
        error.status = response.status;
        error.body = body;
        throw error;
    }

    if (response.status === 204) {
        return null;
    }

    return response.json();
}

// Turns an API error into a message that can be shown to the user.
// The exact error body shape depends on Member 2's exception handler,
// so this tries a few common shapes and falls back to a status-based message.
function getErrorMessage(error) {
    if (error.status === 409) {
        return (error.body && error.body.message) || "This already exists.";
    }

    if (error.status === 400 && error.body) {
        const fieldErrors = error.body.errors || error.body.fieldErrors || error.body;
        const messages = Object.values(fieldErrors).filter(function (value) {
            return typeof value === "string";
        });

        if (messages.length > 0) {
            return messages.join(" ");
        }
    }

    if (error.status === 404) {
        return "Not found.";
    }

    return "Something went wrong. Please try again.";
}