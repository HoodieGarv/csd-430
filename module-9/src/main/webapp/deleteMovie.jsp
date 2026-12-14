<%--
    Name:       Garvin Stewart
    Date:       December 13, 2026
    Assignment: CSD 430 Module 9 - DELETE, JDBC, and JavaBeans (Project Part 4)
    Purpose:    Shows every record in garvin_movies_data with a dropdown of keys;
                deletes the selected record through MovieBean, then redisplays the
                remaining records and keys so another record can be deleted.

    Citation:   Drafted with assistance from Claude (Anthropic AI), December 2026;
                reviewed and tested by Garvin Stewart.
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="csd430.module6.MovieBean" %>

<%-- Create the bean for this request --%>
<jsp:useBean id="movieBean" class="csd430.module6.MovieBean" scope="request" />

<%
    // ---- Process a delete request (POST from the form below)
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        int selectedId = -1;
        try {
            selectedId = Integer.parseInt(request.getParameter("movieId").trim());
        } catch (NumberFormatException | NullPointerException e) {
            selectedId = -1;
        }

        if (selectedId <= 0) {
            session.setAttribute("deleteError", "No valid movie key was selected.");
        } else if (movieBean.deleteMovie(selectedId)) {
            // Record description of what was removed, shown once after the redirect
            session.setAttribute("deletedSummary",
                    "Record " + selectedId + " (" + movieBean.getTitle() + ", "
                    + movieBean.getReleaseYear() + ", directed by "
                    + movieBean.getDirector() + ") was deleted.");
        } else {
            session.setAttribute("deleteError", movieBean.getErrorMessage());
        }

        // Redirect so refreshing the page cannot repeat the delete request
        response.sendRedirect("deleteMovie.jsp");
        return;
    }

    // ---- Messages from the last delete (read once, then cleared)
    String deletedSummary = (String) session.getAttribute("deletedSummary");
    String deleteError    = (String) session.getAttribute("deleteError");
    session.removeAttribute("deletedSummary");
    session.removeAttribute("deleteError");

    // ---- Remaining records; the dropdown is built from these same rows
    List<MovieBean> movies = movieBean.getAllMovies();
    String loadError = movieBean.getErrorMessage();
    boolean hasRecords = !movies.isEmpty();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Garvin's Movies Database - Delete Movies</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <main class="container">

        <h1>Delete Movies</h1>

        <%-- Overall data description --%>
        <p class="description">
            Every record currently in the <strong>garvin_movies_data</strong> table of the
            <strong>CSD430</strong> database, read through the MovieBean JavaBean. Each row is one
            feature film: its key, title, director, release year, genre, runtime, and MPAA rating.
            Select a key and choose <strong>Delete Record</strong> to remove that film. The table
            and the key list refresh after each delete, so you can keep deleting until the table
            is empty.
        </p>

        <%-- Result of the last delete --%>
        <% if (deletedSummary != null) { %>
            <p class="success"><strong>Deleted.</strong> <%= MovieBean.escapeHtml(deletedSummary) %></p>
        <% } %>
        <% if (deleteError != null) { %>
            <p class="error"><strong>Nothing was deleted.</strong> <%= MovieBean.escapeHtml(deleteError) %></p>
        <% } %>
        <% if (loadError != null) { %>
            <p class="error"><%= MovieBean.escapeHtml(loadError) %></p>
        <% } %>

        <%-- Delete form: dropdown of every remaining key --%>
        <form action="deleteMovie.jsp" method="post" class="lookup-form delete-form"
              onsubmit="return confirm('Delete the selected movie? This cannot be undone.');">
            <label for="movieId">Movie key to delete:</label>

            <% if (hasRecords) { %>
                <select id="movieId" name="movieId" required>
                    <option value="" disabled selected>-- Select a key --</option>

                    <%-- One option per remaining key --%>
                    <% for (MovieBean movie : movies) { %>
                        <option value="<%= movie.getMovieId() %>"><%= movie.getMovieId() %> - <%= MovieBean.escapeHtml(movie.getTitle()) %></option>
                    <% } %>
                </select>
                <button type="submit" class="danger">Delete Record</button>
            <% } else { %>
                <select id="movieId" name="movieId" disabled>
                    <option>-- No keys remain --</option>
                </select>
                <button type="submit" class="danger" disabled>Delete Record</button>
            <% } %>
        </form>

        <%-- All remaining records; thead always shows, even when no rows remain --%>
        <table class="record-table">
            <caption><%= movies.size() %> <%= (movies.size() == 1) ? "record" : "records" %> remaining in garvin_movies_data</caption>
            <thead>
                <tr>
                    <th>Movie ID</th>
                    <th>Title</th>
                    <th>Director</th>
                    <th>Release Year</th>
                    <th>Genre</th>
                    <th>Runtime (min)</th>
                    <th>MPAA Rating</th>
                </tr>
            </thead>
            <tbody>
                <% for (MovieBean movie : movies) { %>
                    <tr>
                        <td><%= movie.getMovieId() %></td>
                        <td><%= MovieBean.escapeHtml(movie.getTitle()) %></td>
                        <td><%= MovieBean.escapeHtml(movie.getDirector()) %></td>
                        <td><%= movie.getReleaseYear() %></td>
                        <td><%= MovieBean.escapeHtml(movie.getGenre()) %></td>
                        <td><%= movie.getRuntimeMinutes() %></td>
                        <td><%= MovieBean.escapeHtml(movie.getMpaaRating()) %></td>
                    </tr>
                <% } %>
            </tbody>
        </table>

        <% if (!hasRecords && loadError == null) { %>
            <p class="note-box">
                <strong>All records have been deleted.</strong> The table above keeps its header
                row. To restore the 12 sample movies, run <code>garvinpopulateTable.sql</code> or
                <code>MovieTableManager populate</code>.
            </p>
        <% } %>

        <%-- Field descriptions --%>
        <h2>Field Descriptions</h2>
        <table class="field-table">
            <thead>
                <tr>
                    <th>Field</th>
                    <th>Column</th>
                    <th>Type</th>
                    <th>Description</th>
                </tr>
            </thead>
            <tbody>
                <tr><td>Movie ID</td><td>movie_id</td><td>INT, primary key</td><td>Unique key assigned by MySQL (AUTO_INCREMENT); the value chosen in the delete dropdown.</td></tr>
                <tr><td>Title</td><td>title</td><td>VARCHAR(100)</td><td>Official title of the film.</td></tr>
                <tr><td>Director</td><td>director</td><td>VARCHAR(100)</td><td>Credited director (or directing team).</td></tr>
                <tr><td>Release Year</td><td>release_year</td><td>YEAR</td><td>Year the film opened in U.S. theaters.</td></tr>
                <tr><td>Genre</td><td>genre</td><td>VARCHAR(30)</td><td>Primary genre the film is classified under.</td></tr>
                <tr><td>Runtime (min)</td><td>runtime_minutes</td><td>SMALLINT</td><td>Theatrical running time in minutes.</td></tr>
                <tr><td>MPAA Rating</td><td>mpaa_rating</td><td>VARCHAR(5)</td><td>Motion Picture Association content rating (G, PG, PG-13, R, NC-17).</td></tr>
            </tbody>
        </table>

        <p>
            <a href="addMovie.jsp" class="back-link">+ Add a movie</a>
            &nbsp;|&nbsp;
            <a href="index.jsp" class="back-link">&larr; Back to home</a>
        </p>

    </main>
</body>
</html>
