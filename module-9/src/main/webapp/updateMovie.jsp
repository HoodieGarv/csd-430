<%--
    Name:       Garvin Stewart
    Date:       December 6, 2026
    Assignment: CSD 430 Module 8 - UPDATE, JDBC, and JavaBeans (Project Part 3)
    Purpose:    Edit page: shows the selected record in input fields (key read-only).
                On submit, MovieBean validates and saves the changes, and the user is
                sent to updateResult.jsp to see the updated record.

    Citation:   Drafted with assistance from Claude (Anthropic AI), December 2026;
                reviewed and tested by Garvin Stewart.
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="csd430.module6.MovieBean" %>

<%-- Create the bean for this request --%>
<jsp:useBean id="movieBean" class="csd430.module6.MovieBean" scope="request" />

<%
    // Read form text as UTF-8 so titles with accents are stored correctly
    request.setCharacterEncoding("UTF-8");

    boolean isPost = "POST".equalsIgnoreCase(request.getMethod());
    List<String> problems = new ArrayList<>();

    // ---- Identify the record from the key (dropdown on GET, read-only field on POST)
    int movieId = -1;
    try {
        movieId = Integer.parseInt(request.getParameter("movieId").trim());
    } catch (NumberFormatException | NullPointerException e) {
        movieId = -1;
    }

    // Load the record as it is now; this also confirms the key exists
    MovieBean original = new MovieBean();
    boolean recordFound = (movieId > 0) && original.loadMovie(movieId);
    if (movieId <= 0) {
        problems.add("No valid movie key was selected.");
    } else if (!recordFound) {
        problems.add(original.getErrorMessage());
    }

    // ---- Values shown in the form: submitted text after a POST, database values on GET
    String titleValue, directorValue, yearValue, genreValue, runtimeValue, ratingValue;

    if (isPost) {
        titleValue    = request.getParameter("title");
        directorValue = request.getParameter("director");
        yearValue     = request.getParameter("releaseYear");
        genreValue    = request.getParameter("genre");
        runtimeValue  = request.getParameter("runtimeMinutes");
        ratingValue   = request.getParameter("mpaaRating");
    } else {
        titleValue    = original.getTitle();
        directorValue = original.getDirector();
        yearValue     = recordFound ? String.valueOf(original.getReleaseYear()) : "";
        genreValue    = original.getGenre();
        runtimeValue  = recordFound ? String.valueOf(original.getRuntimeMinutes()) : "";
        ratingValue   = original.getMpaaRating();
    }

    // ---- Process a submission: validate, save, then redirect to the result page
    if (isPost && recordFound) {
        problems = movieBean.loadFromForm(titleValue, directorValue, yearValue,
                                          genreValue, runtimeValue, ratingValue);
        movieBean.setMovieId(movieId);

        if (problems.isEmpty()) {
            if (movieBean.updateMovie()) {
                // Remember which fields changed so the result page can highlight them
                session.setAttribute("updatedMovieId", movieId);
                session.setAttribute("updatedFields", movieBean.describeChanges(original));

                // Redirect so refreshing the result page does not resubmit the form
                response.sendRedirect("updateResult.jsp?movieId=" + movieId);
                return;
            }
            problems.add(movieBean.getErrorMessage());
        }
    }

    // Genre suggestions come from values already in the table
    List<String> genreSuggestions = movieBean.getGenres();
    int maxYear = MovieBean.getMaxYear();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Garvin's Movies Database - Edit Movie</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <main class="container">

        <h1>Edit Movie Record</h1>

        <%-- Overall description of this page --%>
        <p class="description">
            Change any of the six fields below and select <strong>Save Changes</strong> to update
            this record in the <strong>garvin_movies_data</strong> table. The key
            (<code>movie_id</code>) identifies the record and cannot be edited.
        </p>

        <ol class="steps">
            <li class="done">Select a record</li>
            <li class="current">Edit its fields</li>
            <li>Review the updated record</li>
        </ol>

        <%-- Validation, missing-key, or database problems --%>
        <% if (!problems.isEmpty()) { %>
            <div class="error">
                <strong><%= isPost && recordFound ? "The record was not updated:" : "This record cannot be edited:" %></strong>
                <ul>
                    <% for (String problem : problems) { %>
                        <li><%= MovieBean.escapeHtml(problem) %></li>
                    <% } %>
                </ul>
            </div>
        <% } %>

        <% if (recordFound) { %>

            <%-- Record description: what is being edited --%>
            <p class="record-summary">
                Editing record <strong><%= movieId %></strong>, currently saved as
                <em><%= MovieBean.escapeHtml(original.getTitle()) %></em>
                (<%= original.getReleaseYear() %>).
            </p>

            <form action="updateMovie.jsp" method="post" class="entry-form">

                <%-- Key: shown read-only; submitted so the bean knows which row to update --%>
                <label for="movieId">Movie ID (key)</label>
                <input type="text" id="movieId" name="movieId" value="<%= movieId %>"
                       readonly class="readonly-key" tabindex="-1">
                <span class="hint">Primary key assigned by MySQL. It cannot be changed.</span>

                <%-- Title --%>
                <label for="title">Title</label>
                <input type="text" id="title" name="title" required
                       maxlength="<%= MovieBean.TITLE_MAX_LENGTH %>"
                       value="<%= MovieBean.escapeHtml(titleValue) %>">
                <span class="hint">Official film title (up to <%= MovieBean.TITLE_MAX_LENGTH %> characters).</span>

                <%-- Director --%>
                <label for="director">Director</label>
                <input type="text" id="director" name="director" required
                       maxlength="<%= MovieBean.DIRECTOR_MAX_LENGTH %>"
                       value="<%= MovieBean.escapeHtml(directorValue) %>">
                <span class="hint">Credited director or directing team.</span>

                <%-- Release year --%>
                <label for="releaseYear">Release Year</label>
                <input type="number" id="releaseYear" name="releaseYear" required
                       min="<%= MovieBean.MIN_YEAR %>" max="<%= maxYear %>" step="1"
                       value="<%= MovieBean.escapeHtml(yearValue) %>">
                <span class="hint">Year of U.S. theatrical release (<%= MovieBean.MIN_YEAR %>&ndash;<%= maxYear %>).</span>

                <%-- Genre: free text with suggestions from existing records --%>
                <label for="genre">Genre</label>
                <input type="text" id="genre" name="genre" list="genreList" required
                       maxlength="<%= MovieBean.GENRE_MAX_LENGTH %>"
                       value="<%= MovieBean.escapeHtml(genreValue) %>">
                <datalist id="genreList">
                    <% for (String genreOption : genreSuggestions) { %>
                        <option value="<%= MovieBean.escapeHtml(genreOption) %>"></option>
                    <% } %>
                </datalist>
                <span class="hint">Primary genre; pick a suggestion or type a new one.</span>

                <%-- Runtime --%>
                <label for="runtimeMinutes">Runtime (min)</label>
                <input type="number" id="runtimeMinutes" name="runtimeMinutes" required
                       min="<%= MovieBean.MIN_RUNTIME %>" max="<%= MovieBean.MAX_RUNTIME %>" step="1"
                       value="<%= MovieBean.escapeHtml(runtimeValue) %>">
                <span class="hint">Theatrical running time in whole minutes.</span>

                <%-- MPAA rating: fixed list of allowed values --%>
                <label for="mpaaRating">MPAA Rating</label>
                <select id="mpaaRating" name="mpaaRating" required>
                    <% for (String rating : MovieBean.MPAA_RATINGS) { %>
                        <option value="<%= rating %>" <%= rating.equals(ratingValue) ? "selected" : "" %>><%= rating %></option>
                    <% } %>
                </select>
                <span class="hint">Motion Picture Association content rating.</span>

                <div class="form-actions">
                    <button type="submit">Save Changes</button>
                    <a href="updateMovie.jsp?movieId=<%= movieId %>" class="button-link secondary">Discard Edits</a>
                </div>
            </form>

        <% } %>

        <p>
            <a href="selectUpdate.jsp" class="back-link">&larr; Choose a different record</a>
            &nbsp;|&nbsp;
            <a href="index.jsp" class="back-link">Back to home</a>
        </p>

    </main>
</body>
</html>
