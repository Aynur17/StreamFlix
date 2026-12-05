const selectedProfile = JSON.parse(
    sessionStorage.getItem("selectedProfile")
);

const preferencesForm = document.getElementById("preferences-form");

const profileDescription = document.getElementById("profile-description");

const minimumAgeSelect = document.getElementById("minimum-age");
const maximumAgeSelect = document.getElementById("maximum-age");

const ageInformation = document.getElementById("age-information");
const saveMessage = document.getElementById("save-message");

// Available age classifications according to design document.
const AGE_CATEGORIES = [6, 9, 12, 16, 18];

if (!selectedProfile) {
    window.location.href = "profiles.html";
}
else {
    // Display the selected profile
    profileDescription.textContent =
        "Manage the viewing preferences for " + selectedProfile.name;

    // Get maximum age allowed for this profile
    const profileMaxAge = Number(selectedProfile.ageCategory);

    // Load previously saved preferences
    /*const savedPreferences = JSON.parse(
        localStorage.getItem("preferences_" + selectedProfile.id)
    );*/

    const savedPreferences = JSON.parse(
        localStorage.getItem("preferences_" + selectedProfile.id)
    );

    // find the lowest allowed age category
    function allowedMinimumAge() {
        return AGE_CATEGORIES.find(function (age)
        {
            return age <= profileMaxAge;
        });
    }

    function displayAgeCategories() {

        const allowedAges = AGE_CATEGORIES.filter(function (age) {
            return age <= profileMaxAge;
        });

        allowedAges.forEach(function (age) {

            // Create minimum age option
            const minimumOption = document.createElement("option");

            minimumOption.value = age;
            minimumOption.textContent = age + "+";

            minimumAgeSelect.appendChild(minimumOption);

            // Create maximum age option
            const maximumOption = document.createElement("option");

            maximumOption.value = age;
            maximumOption.textContent = age + "+";

            maximumAgeSelect.appendChild(maximumOption);

        });

        // Default values
        minimumAgeSelect.value = allowedAges[0];
        maximumAgeSelect.value = profileMaxAge;

        ageInformation.textContent =
            "Your profile is limited to content classified " +
            profileMaxAge + "+ or lower.";
    }

    // Load saved preferences into the form
    function loadPreferences() {

        if (!savedPreferences) {
            return;
        }

        // Load genres
        (savedPreferences.genres || []).forEach(function (genre) {
            const checkbox = document.querySelector(
                'input[name="genre"][value="' + genre + '"]'
            );

            if (checkbox) {
                checkbox.checked = true;
            }
        });

        // Load content types
        (savedPreferences.contentTypes || []).forEach(function (type) {

            const checkbox = document.querySelector(
                'input[name="content-type"][value="' + type + '"]'
            );

            if (checkbox) {
                checkbox.checked = true;
            }
        });

        // Load age classifications
        /*minimumAgeSelect.value = savedPreferences.minimumAge;
        maximumAgeSelect.value = savedPreferences.maximumAge;*/

        if (savedPreferences) {
            minimumAgeSelect.value =
                savedPreferences.minimumAge <= profileMaxAge
                    ? savedPreferences.minimumAge
                    : allowedMinimumAge();

            maximumAgeSelect.value =
                savedPreferences.maximumAge <= profileMaxAge
                    ? savedPreferences.maximumAge
                    : profileMaxAge;
        }

        // Load viewing guide filters
        (savedPreferences.filters || []).forEach(function (filter) {

            const checkbox = document.querySelector(
                'input[name="filter"][value="' + filter + '"]'
            );

            if (checkbox) {
                checkbox.checked = true;
            }
        });
    }

    // Keep minimum and maximum age classifications consistent
    minimumAgeSelect.addEventListener("change", function () {

        if (Number(minimumAgeSelect.value) > Number(maximumAgeSelect.value)) {
            maximumAgeSelect.value = minimumAgeSelect.value;
        }
    });

    maximumAgeSelect.addEventListener("change", function () {

        if (Number(maximumAgeSelect.value) <
            Number(minimumAgeSelect.value)) {

            minimumAgeSelect.value = maximumAgeSelect.value;
        }
    });

    // Save preferences
    preferencesForm.addEventListener("submit", function (event) {

        event.preventDefault();

        // Get selected genres
        const selectedGenres = Array.from(
            document.querySelectorAll('input[name="genre"]:checked')
        ).map(function (checkbox) {
            return checkbox.value;
        });

        // Get selected content types
        const selectedContentTypes = Array.from(
            document.querySelectorAll('input[name="content-type"]:checked')
        ).map(function (checkbox) {
            return checkbox.value;
        });

        // Get selected viewing guide filters
        const selectedFilters = Array.from(
            document.querySelectorAll('input[name="filter"]:checked')
        ).map(function (checkbox) {
            return checkbox.value;
        });

        // Get selected age classifications
        const minimumAge = Number(minimumAgeSelect.value);
        const maximumAge = Number(maximumAgeSelect.value);

        // Create a preferences object
        const preferences = {
            genres: selectedGenres,
            contentTypes: selectedContentTypes,
            minimumAge: minimumAge,
            maximumAge: maximumAge,
            filters: selectedFilters
        };

        // Save preferences for the selected profile
        localStorage.setItem(
            "preferences_" + selectedProfile.id,
            JSON.stringify(preferences)
        );

        saveMessage.textContent = "Your preferences have been saved!";
    });

    // initialize the page
    displayAgeCategories();

    loadPreferences();
}
