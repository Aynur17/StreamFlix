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

// movie data

const movies = [
    {
        id: 1,
        title: "The Last Mission",
        year: 2024,
        genre: "Action",
        ageClassification: 16,
        description: "An agent must complete one final mission to save his country.",
        viewingGuidelines: ["Violence", "Coarse Language"]
    },
    {
        id: 2,
        title: "Summer Days",
        year: 2023,
        genre: "Comedy",
        ageClassification: 6,
        description: "Two friends spend their summer discovering new adventures.",
        viewingGuidelines: []
    },
    {
        id: 3,
        title: "Beyond the Stars",
        year: 2025,
        genre: "Science Fiction",
        ageClassification: 12,
        description: "A group of astronauts discovers a mysterious planet.",
        viewingGuidelines: ["Fear"]
    },
    {
        id: 4,
        title: "The Haunted House",
        year: 2022,
        genre: "Horror",
        ageClassification: 16,
        description: "A family discovers that their new home holds a dark secret.",
        viewingGuidelines: ["Fear", "Violence"]
    },
    {
        id: 5,
        title: "Little Heroes",
        year: 2024,
        genre: "Animation",
        ageClassification: 6,
        description: "A group of young animals works together to save their forest.",
        viewingGuidelines: []
    },
    {
        id: 6,
        title: "Broken Promises",
        year: 2021,
        genre: "Drama",
        ageClassification: 12,
        description: "A family tries to rebuild their relationship after a difficult year.",
        viewingGuidelines: ["Coarse Language"]
    },
    {
        id: 7,
        title: "Jungle Adventure",
        year: 2023,
        genre: "Adventure",
        ageClassification: 9,
        description: "Two explorers search for a lost city deep in the jungle.",
        viewingGuidelines: ["Fear"]
    },
    {
        id: 8,
        title: "Final Destination",
        year: 2025,
        genre: "Action",
        ageClassification: 18,
        description: "A detective investigates a dangerous international conspiracy.",
        viewingGuidelines: ["Violence", "Fear", "Coarse Language"]
    }
];

// check if a profile has been selected
if (!selectedProfile) {
    window.location.href = "profiles.html";
}
else {
    // display selected profile
    profileDescription.textContent = "Showing movies for " + selectedProfile.name + " (" + selectedProfile.ageCategory + "+)";

    const profileMaxAge = Number(selectedProfile.ageCategory);

    // display movies

    function displayMovies(movieList) {
        movieContainer.innerHTML = "";

        if (movieList.length === 0) {
            noResults.hidden = false;
        }
        else {
            noResults.hidden = true;
        }

        movieList.forEach(function(movie)
        {
            const movieCard = document.createElement("div");
            movieCard.classList.add("movie-card");

            const movieTitle = document.createElement("h3");
            movieTitle.textContent = movie.title;

            const movieYear = document.createElement("p");
            movieYear.textContent = movie.year;

            const movieGenre = document.createElement("p");
            movieGenre.textContent = movie.genre;

            const movieAge = document.createElement("p");
            movieAge.textContent = movie.ageClassification + "+";

            const detailsButton = document.createElement("button");
            detailsButton.textContent = "View details";
            detailsButton.type = "button";

            detailsButton.addEventListener("click", function ()
            {
                showMovieDetails(movie);
            });

            movieCard.appendChild(movieTitle);
            movieCard.appendChild(movieYear);
            movieCard.appendChild(movieGenre);
            movieCard.appendChild(movieAge);
            movieCard.appendChild(detailsButton);

            movieContainer.appendChild(movieCard);
        });
    }

    // Filter movies according to profile age
    function getAllowedMovies() {

        return movies.filter(function (movie) {
            return movie.ageClassification <= profileMaxAge;
        });

    }


    // Search and genre filtering
    function filterMovies() {

        const searchText = searchInput.value.toLowerCase();
        const selectedGenre = genreFilter.value;

        let filteredMovies = getAllowedMovies();

        // Filter by movie title
        filteredMovies = filteredMovies.filter(function (movie) {
            return movie.title.toLowerCase().includes(searchText);
        });

        // Filter by genre
        if (selectedGenre !== "All") {

            filteredMovies = filteredMovies.filter(function (movie) {
                return movie.genre === selectedGenre;
            });

        }

        displayMovies(filteredMovies);
    }


    // Display additional movie information
    function showMovieDetails(movie) {

        detailTitle.textContent = movie.title;
        detailYear.textContent = "Release year: " + movie.year;
        detailGenre.textContent = "Genre: " + movie.genre;
        detailAge.textContent =
            "Age classification: " + movie.ageClassification + "+";

        detailDescription.textContent = movie.description;

        if (movie.viewingGuidelines.length === 0) {
            detailGuidelines.textContent = "No viewing guidelines.";
        }
        else {
            detailGuidelines.textContent =
                movie.viewingGuidelines.join(", ");
        }

        movieDetails.hidden = false;
    }


    // Close movie details
    closeDetailsButton.addEventListener("click", function () {
        movieDetails.hidden = true;
    });


    // Update movies when the user searches
    searchInput.addEventListener("input", filterMovies);

    // Update movies when the user selects a genre
    genreFilter.addEventListener("change", filterMovies);


    // Initially display all allowed movies
    filterMovies();
}
