<%--
    Name:       Garvin Stewart
    Date:       November 29, 2026
    Assignment: CSD 430 Module 7 - CREATE, JDBC, and JavaBeans (Project Part 2)
    Purpose:    Entry form for a new movie record. On submit, MovieBean validates
                the input and inserts it; MySQL assigns the new key, and the user
                is sent to movieList.jsp to see every record.

    Citation:   Drafted with assistance from Claude (Anthropic AI), November 2026;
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

    // Raw submitted values, kept so the form can be refilled after an error
    String titleValue    = request.getParameter("title");
    String directorValue = request.getParameter("director");
    String yearValue     = request.getParameter("releaseYear");
    String genreValue    = request.getParameter("genre");
    String runtimeValue  = request.getParameter("runtimeMinutes");
    String ratingValue   = request.getParameter("mpaaRating");

    List<String> problems = new ArrayList<>();

    // Process a submission (POST); a plain visit (GET) only shows the form
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        problems = movieBean.loadFromForm(titleValue, directorValue, yearValue,
                                          genreValue, runtimeValue, ratingValue);

        if (problems.isEmpty()) {
            int newId = movieBean.insertMovie();

            if (newId > 0) {
                // Redirect after a successful insert so refreshing the
                // results page cannot submit the same record twice
                response.sendRedirect("movieList.jsp?newId=" + newId);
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
    <title>Garvin's Movies Database - Add a Movie</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <main class="container">

        <h1>Add a Movie</h1>

        <%-- Overall description of what this form does --%>
        <p class="description">
            Use this form to add a new record to the <strong>garvin_movies_data</strong> table
            in the <strong>CSD430</strong> database. Fill in all six fields. You do not enter a
            key: MySQL assigns the next <code>movie_id</code> automatically when the record is
            saved, and the full table is then displayed with the new record highlighted.
        </p>

        <%-- Validation or database problems from the last submission --%>
        <% if (!problems.isEmpty()) { %>
            <div class="error">
                <strong>The movie was not added:</strong>
                <ul>
                    <% for (String problem : problems) { %>
                        <li><%= MovieBean.escapeHtml(problem) %></li>
                    <% } %>
                </ul>
            </div>
        <% } %>

        <form action="addMovie.jsp" method="post" class="entry-form">

            <%-- Title --%>
            <label for="title">Title</label>
            <input type="text" id="title" name="title" required
                   maxlength="<%= MovieBean.TITLE_MAX_LENGTH %>"
                   placeholder="e.g. Interstellar"
                   value="<%= MovieBean.escapeHtml(titleValue) %>">
            <span class="hint">Official film title (up to <%= MovieBean.TITLE_MAX_LENGTH %> characters).</span>

            <%-- Director --%>
            <label for="director">Director</label>
            <input type="text" id="director" name="director" required
                   maxlength="<%= MovieBean.DIRECTOR_MAX_LENGTH %>"
                   placeholder="e.g. Christopher Nolan"
                   value="<%= MovieBean.escapeHtml(directorValue) %>">
            <span class="hint">Credited director or directing team.</span>

            <%-- Release year --%>
            <label for="releaseYear">Release Year</label>
            <input type="number" id="releaseYear" name="releaseYear" required
                   min="<%= MovieBean.MIN_YEAR %>" max="<%= maxYear %>" step="1"
                   placeholder="e.g. 2014"
                   value="<%= MovieBean.escapeHtml(yearValue) %>">
            <span class="hint">Year of U.S. theatrical release (<%= MovieBean.MIN_YEAR %>&ndash;<%= maxYear %>).</span>

            <%-- Genre: free text with suggestions from existing records --%>
            <label for="genre">Genre</label>
            <input type="text" id="genre" name="genre" list="genreList" required
                   maxlength="<%= MovieBean.GENRE_MAX_LENGTH %>"
                   placeholder="e.g. Sci-Fi"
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
                   placeholder="e.g. 169"
                   value="<%= MovieBean.escapeHtml(runtimeValue) %>">
            <span class="hint">Theatrical running time in whole minutes.</span>

            <%-- MPAA rating: fixed list of allowed values --%>
            <label for="mpaaRating">MPAA Rating</label>
            <select id="mpaaRating" name="mpaaRating" required>
                <option value="" disabled <%= (ratingValue == null) ? "selected" : "" %>>-- Select a rating --</option>
                <% for (String rating : MovieBean.MPAA_RATINGS) { %>
                    <option value="<%= rating %>" <%= rating.equals(ratingValue) ? "selected" : "" %>><%= rating %></option>
                <% } %>
            </select>
            <span class="hint">Motion Picture Association content rating.</span>

            <div class="form-actions">
                <button type="submit">Add Movie</button>
                <button type="reset" class="secondary">Clear</button>
            </div>
        </form>

        <p>
            <a href="movieList.jsp" class="back-link">View all movies</a>
            &nbsp;|&nbsp;
            <a href="index.jsp" class="back-link">&larr; Back to home</a>
        </p>

    </main>
</body>
</html>
