// FIX: Profiles now come from REST API instead of hardcoded array
// Requires js/api.js to be loaded first.

let profiles = [];


const profilesContainer = document.getElementById("profiles-container");
const addProfileSection = document.getElementById("add-profile-section");
const profileForm = document.getElementById("profile-form");
const cancelButton = document.getElementById("cancel");

// TEMPORARY: the form sends the category name ("AL", "6", ...), but the API wants
// ageCategoryId. These ids assume the age_categories rows were inserted in this order.
// Replace with GET /age-categories once Member 2 adds it.
const AGE_CATEGORY_IDS = {
    "AL": 1,
    "6": 2,
    "9": 3,
    "12": 4,
    "14": 5,
    "16": 6,
    "18": 7
};

// Error message shown inside the "add profile" form
let formError = document.getElementById("profile-form-error");

if (!formError) {
    formError = document.createElement("p");
    formError.id = "profile-form-error";
    formError.hidden = true;
    profileForm.appendChild(formError);
}

function showFormError(message) {
    formError.textContent = message;
    formError.hidden = false;
}

function clearFormError() {
    formError.textContent = "";
    formError.hidden = true;
}

// "AL" has no "+", the numbered categories do
function formatAgeCategory(profile) {
    return profile.ageCategory === "AL" ? "AL" : profile.ageCategory + "+";
}

// Load all profiles of the account from the API
async function loadProfiles() {
    try {
        profiles = await apiRequest("/accounts/" + ACCOUNT_ID + "/profiles");
        displayProfiles();
    }
    catch (error) {
        profilesContainer.textContent = "Could not load profiles. Is the API running?";
    }
}

// Display all profiles
function displayProfiles() {
    // clear existing profiles
    profilesContainer.innerHTML = "";

    profiles.forEach(function (profile) {
        const profileElement = document.createElement("div");
        profileElement.classList.add("profile");

        const profileImage = document.createElement("img");

        // the API calls the field "image" (it was "avatar" in the mock data)
        if (profile.image) {
            profileImage.src = "images/" + profile.image;
        } else {
            profileImage.src = "images/default-avatar.png";
        }

        profileImage.alt = profile.name;

        const profileName = document.createElement("h3");
        profileName.textContent = profile.name;

        const ageCategory = document.createElement("p");
        ageCategory.textContent = formatAgeCategory(profile);

        profileElement.appendChild(profileImage);
        profileElement.appendChild(profileName);
        profileElement.appendChild(ageCategory);

        profileElement.addEventListener("click", function () {
            sessionStorage.setItem("selectedProfile", JSON.stringify(profile));

            window.location.href = "index.html";
        });

        const preferencesButton = document.createElement("button");
        preferencesButton.textContent = "Manage preferences";
        preferencesButton.type = "button";

        preferencesButton.addEventListener("click", function (event) {
            // prevent the profile card click event
            event.stopPropagation();

            // Save the selected profile
            sessionStorage.setItem("selectedProfile", JSON.stringify(profile));

            window.location.href = "preferences.html";
        });

        profileElement.appendChild(preferencesButton);
        profilesContainer.appendChild(profileElement);
    });

    // add the Add Profile option
    const addProfileCard = document.createElement("div");
    addProfileCard.classList.add("add-profile-card");

    const plusSign = document.createElement("div");
    plusSign.classList.add("add-profile");
    plusSign.textContent = "+";

    const addProfileText = document.createElement("p");
    addProfileText.textContent = "Add Profile";

    addProfileCard.appendChild(plusSign);
    addProfileCard.appendChild(addProfileText);

    addProfileCard.addEventListener("click", function () {
        clearFormError();
        addProfileSection.hidden = false;
    });

    profilesContainer.appendChild(addProfileCard);
}

// Create a new profile through the API
profileForm.addEventListener("submit", async function (event) {
    event.preventDefault();
    clearFormError();

    const name = document.getElementById("profile-name").value;
    const ageCategoryName = document.getElementById("age-category").value;

    const selectedAvatar = document.querySelector('input[name="avatar"]:checked');

    const requestBody = {
        profileName: name,
        ageCategoryId: AGE_CATEGORY_IDS[ageCategoryName],
        profileImage: selectedAvatar !== null ? selectedAvatar.value : null
    };

    try {
        await apiRequest("/accounts/" + ACCOUNT_ID + "/profiles", {
            method: "POST",
            body: JSON.stringify(requestBody)
        });

        // reset the form and close it
        profileForm.reset();
        addProfileSection.hidden = true;

        // reload from the API so the new profile has its real id
        loadProfiles();
    }
    catch (error) {
        showFormError(getErrorMessage(error));
    }
});

// cancel button
cancelButton.addEventListener("click", function () {
    profileForm.reset();
    clearFormError();
    addProfileSection.hidden = true;
});

// Display profiles when page loads.
loadProfiles();