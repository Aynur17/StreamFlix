// FIX: Movies (catalogue) page: titles now come from the REST API instead of hardcoded array
// Requires js/api.js to be loaded first!!

const PAGE_SIZE = 12;

const selectedProfile = JSON.parse(
    sessionStorage.getItem("selectedProfile")
);

// get HTML elements by ID
const profileDescription = document.getElementById("profile-description");
const movieContainer = document.getElementById("movie-container");
const searchInput = document.getElementById("search-input");
const genreFilter = document.getElementById("genre-filter");
const noResults = document.getElementById("no-results");

// movie details elements by ID
const movieDetails = document.getElementById("movie-details");
const closeDetailsButton = document.getElementById("close-details");

const detailTitle = document.getElementById("detail-title");
const detailYear = document.getElementById("detail-year");
const detailGenre = document.getElementById("detail-genre");
const detailAge= document.getElementById("detail-age");
const detailDescription = document.getElementById("detail-description");
const detailGuidelines = document.getElementById("detail-guidelines");

// check if a profile is selected
if (!selectedProfile) {
    window.location.href="/profiles.html";
}
else {
    let currentPage = 0;
    let totalPages = 0;
    let titlesOnPage = []; // =the titles of the page that is currently shown

    const titlesPath = "/accounts/" + ACCOUNT_ID + "/profiles/" + selectedProfile.id + "/titles";

    // Pagination controls

    const pagination = document.createElement("div");
    pagination.id = "pagination";

    const previousButton = document.createElement("button");
    previousButton.type = "button";
    previousButton.textContent = "Previous";

    const pageInfo = document.createElement("span")

    const nextButton = document.createElement("button");
    nextButton.type = "button";
    nextButton.textContent = "Next";

    pagination.appendChild(previousButton);
    pagination.appendChild(pageInfo);
    pagination.appendChild(nextButton);
    movieContainer.insertAdjacentElement("afterend", pagination);

    // GENRE FILTER HIDDEN NOW BECAUSE THE API HAS NO GENRE DATA YET
    if (genreFilter) {
        genreFilter.hidden = true;
    }

    function formatAge(ageCategory) {
        return ageCategory === "AL" ? "AL" : ageCategory + "+";
    }

    function getYear(releaseDate) {
        return releaseDate ? releaseDate.substring(0, 4) : "Unknown";
    }

    function formatType(type) {
        return type === "SERIES" ? "Series" : "Film";
    }

    profileDescription.textContent = "Showing titles for " + selectedProfile.name + "(" + formatAge(selectedProfile.ageCategory) + ")";

    // load one page of titles from the API.
    // the server already hides titles, see above the profile's age category.

    async function loadTitles(page) {
        try {
            const result = await apiRequest(
                titlesPath + "?page=" + page + "&size=" + PAGE_SIZE
            );

            currentPage = result.page;
            totalPages = result.totalPages;
            titlesOnPage = result.items;

            filterMovies();
            updatePagination();
        }
        catch (error) {
            console.error("Could not load titles:", error);

            movieContainer.innerHTML = "";
            noResults.textContent = "Could not load titles. Is the API running?";
            noResults.hidden = false;
            pagination.hidden = true;
        }
    }

    function updatePagination() {
        pagination.hidden = totalPages <= 1;
        pageInfo.textContent = " Page " + (currentPage + 1) + " of " +
            totalPages + " ";
        previousButton.disabled = currentPage === 0;
        nextButton.disabled = currentPage >= totalPages - 1;
    }

    // display titles
    function displayMovies(movieList) {
        movieContainer.innerHTML = "";

        noResults.hidden =movieList.length > 0;

        movieList.forEach(function (movie) {
            const movieCard = document.createElement("div");
            movieCard.classList.add("movie-card");

            const movieTitle = document.createElement("h3");
            movieTitle.textContent = movie.name;

            const movieYear = document.createElement("p");
            movieYear.textContent = getYear(movie.releaseDate);

            const movieType = document.createElement("p");
            movieType.textContent = formatType(movie.type);

            const movieAge = document.createElement("p");
            movieAge.textContent = formatAge(movie.ageCategory);

            const detailsButton = document.createElement("button");
            detailsButton.textContent = "View Details";
            detailsButton.type = "button";

            detailsButton.addEventListener("click", function () {
                showMovieDetails(movie.id);
            });

            movieCard.appendChild(movieTitle);
            movieCard.appendChild(movieYear);
            movieCard.appendChild(movieType);
            movieCard.appendChild(movieAge);
            movieCard.appendChild(detailsButton);

            movieContainer.appendChild(movieCard);
        });
    }

    // Search. TEMPORARY: API needs search parameter. ask Member 2 for ?search=

    function filterMovies() {
        const searchText = searchInput.value.toLowerCase();

        const filteredMovies = titlesOnPage.filter(function (movie) {
            return movie.name.toLowerCase().includes(searchText);
        });

        noResults.textContent = "No titles found.";
        displayMovies(filteredMovies);
    }

    // Load  the full details of one title from the API
    async function showMovieDetails(titleId) {
        try {
            const movie = await apiRequest(titlesPath + "/" + titleId);

            detailTitle.textContent = movie.name;
            detailYear.textContent = "Release year: " + getYear(movie.releaseDate);
            detailGenre.textContent = "Type: " + formatType(movie.type);
            detailAge.textContent = "Age classification: " + formatAge(movie.ageCategory);
            detailDescription.textContent = movie.description || "No description available.";

            // viewing guidelines that are not in the api yet (or i couldn't find it)
            detailGuidelines.textContent = "";

            movieDetails.hidden = false;
        } catch (error) {
        alert("Could not load movie details");
        }
    }

    // close movie details
    closeDetailsButton.addEventListener("click", function () {
        movieDetails.hidden = true;
    });

    previousButton.addEventListener("click", function () {
        loadTitles(currentPage - 1);
    });

    nextButton.addEventListener("click", function () {
        loadTitles(currentPage + 1);
    });

    // Filter the current page while typing
    searchInput.addEventListener("input", filterMovies);

    // Initially load the first page
    loadTitles(0);
}