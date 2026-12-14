<%--
    Name:       Garvin Stewart
    Date:       December 6, 2026
    Assignment: CSD 430 Module 8 - UPDATE, JDBC, and JavaBeans (Project Part 3)
    Purpose:    Result page: uses MovieBean to re-read the updated record from the
                database and shows it in a table whose header lists each field's name
                and SQL type, highlighting the fields that changed.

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
    // ---- Key of the record that was updated
    int movieId = -1;
    try {
        movieId = Integer.parseInt(request.getParameter("movieId").trim());
    } catch (NumberFormatException | NullPointerException e) {
        movieId = -1;
    }

    // Re-read the record so the page shows what is actually stored now
    boolean recordFound = (movieId > 0) && movieBean.loadMovie(movieId);
    String problem = (movieId <= 0) ? "No valid movie key was given." : movieBean.getErrorMessage();

    // ---- Fields changed by the update, saved by updateMovie.jsp.
    // Read once, then removed so a later visit does not show stale highlights.
    List<String> changedFields = new ArrayList<>();
    boolean justUpdated = false;
    Object updatedId = session.getAttribute("updatedMovieId");

    if (updatedId != null && updatedId.equals(movieId)) {
        @SuppressWarnings("unchecked")
        List<String> saved = (List<String>) session.getAttribute("updatedFields");
        if (saved != null) {
            changedFields = saved;
        }
        justUpdated = true;
        session.removeAttribute("updatedMovieId");
        session.removeAttribute("updatedFields");
    }

    // CSS class for each data cell: "changed-cell" if that field was updated
    String titleClass    = changedFields.contains("Title")         ? "changed-cell" : "";
    String directorClass = changedFields.contains("Director")      ? "changed-cell" : "";
    String yearClass     = changedFields.contains("Release Year")  ? "changed-cell" : "";
    String genreClass    = changedFields.contains("Genre")         ? "changed-cell" : "";
    String runtimeClass  = changedFields.contains("Runtime (min)") ? "changed-cell" : "";
    String ratingClass   = changedFields.contains("MPAA Rating")   ? "changed-cell" : "";
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Garvin's Movies Database - Updated Record</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <main class="container">

        <h1>Updated Movie Record</h1>

        <%-- Overall data description --%>
        <p class="description">
            The record below was read back from the <strong>garvin_movies_data</strong> table in
            the <strong>CSD430</strong> database through the MovieBean JavaBean after the update,
            so it shows exactly what is now stored. The table header lists each field's name and
            its MySQL data type.
        </p>

        <ol class="steps">
            <li class="done">Select a record</li>
            <li class="done">Edit its fields</li>
            <li class="current">Review the updated record</li>
        </ol>

        <% if (recordFound) { %>

            <%-- Outcome of the update --%>
            <% if (justUpdated && !changedFields.isEmpty()) { %>
                <p class="success">
                    <strong>Record <%= movieId %> updated.</strong>
                    Changed <%= changedFields.size() %> of 6 fields:
                    <%= MovieBean.escapeHtml(String.join(", ", changedFields)) %>.
                    Changed values are highlighted.
                </p>
            <% } else if (justUpdated) { %>
                <p class="note-box">
                    <strong>Record <%= movieId %> saved with no changes.</strong>
                    The submitted values matched what was already stored.
                </p>
            <% } %>

            <%-- Record description: plain-language summary of the stored row --%>
            <p class="record-summary">
                Record <%= movieBean.getMovieId() %> describes
                <em><%= MovieBean.escapeHtml(movieBean.getTitle()) %></em>, a
                <%= movieBean.getReleaseYear() %> <%= MovieBean.escapeHtml(movieBean.getGenre()) %>
                film directed by <%= MovieBean.escapeHtml(movieBean.getDirector()) %>. It runs
                <%= movieBean.getRuntimeMinutes() %> minutes and is rated
                <%= MovieBean.escapeHtml(movieBean.getMpaaRating()) %>.
            </p>

            <%-- The updated record: field names and field types in thead --%>
            <table class="record-table typed-header">
                <caption>Updated record (key <%= movieBean.getMovieId() %>)</caption>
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
                    <tr class="type-row">
                        <th>INT (key)</th>
                        <th>VARCHAR(100)</th>
                        <th>VARCHAR(100)</th>
                        <th>YEAR</th>
                        <th>VARCHAR(30)</th>
                        <th>SMALLINT</th>
                        <th>VARCHAR(5)</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td><%= movieBean.getMovieId() %></td>
                        <td class="<%= titleClass %>"><%= MovieBean.escapeHtml(movieBean.getTitle()) %></td>
                        <td class="<%= directorClass %>"><%= MovieBean.escapeHtml(movieBean.getDirector()) %></td>
                        <td class="<%= yearClass %>"><%= movieBean.getReleaseYear() %></td>
                        <td class="<%= genreClass %>"><%= MovieBean.escapeHtml(movieBean.getGenre()) %></td>
                        <td class="<%= runtimeClass %>"><%= movieBean.getRuntimeMinutes() %></td>
                        <td class="<%= ratingClass %>"><%= MovieBean.escapeHtml(movieBean.getMpaaRating()) %></td>
                    </tr>
                </tbody>
            </table>

            <%-- Field descriptions --%>
            <h2>Field Descriptions</h2>
            <table class="field-table">
                <thead>
                    <tr>
                        <th>Field</th>
                        <th>Column</th>
                        <th>Type</th>
                        <th>Editable</th>
                        <th>Description</th>
                    </tr>
                </thead>
                <tbody>
                    <tr><td>Movie ID</td><td>movie_id</td><td>INT, primary key</td><td>No</td><td>Unique key assigned by MySQL (AUTO_INCREMENT); identifies the record to update.</td></tr>
                    <tr><td>Title</td><td>title</td><td>VARCHAR(100)</td><td>Yes</td><td>Official title of the film.</td></tr>
                    <tr><td>Director</td><td>director</td><td>VARCHAR(100)</td><td>Yes</td><td>Credited director (or directing team).</td></tr>
                    <tr><td>Release Year</td><td>release_year</td><td>YEAR</td><td>Yes</td><td>Year the film opened in U.S. theaters.</td></tr>
                    <tr><td>Genre</td><td>genre</td><td>VARCHAR(30)</td><td>Yes</td><td>Primary genre the film is classified under.</td></tr>
                    <tr><td>Runtime (min)</td><td>runtime_minutes</td><td>SMALLINT</td><td>Yes</td><td>Theatrical running time in minutes.</td></tr>
                    <tr><td>MPAA Rating</td><td>mpaa_rating</td><td>VARCHAR(5)</td><td>Yes</td><td>Motion Picture Association content rating (G, PG, PG-13, R, NC-17).</td></tr>
                </tbody>
            </table>

        <% } else { %>

            <p class="error"><%= MovieBean.escapeHtml(problem) %></p>

        <% } %>

        <p>
            <% if (recordFound) { %>
                <a href="updateMovie.jsp?movieId=<%= movieId %>" class="back-link">Edit this record again</a>
                &nbsp;|&nbsp;
            <% } %>
            <a href="selectUpdate.jsp" class="back-link">Update another movie</a>
            &nbsp;|&nbsp;
            <a href="movieList.jsp" class="back-link">View all movies</a>
            &nbsp;|&nbsp;
            <a href="index.jsp" class="back-link">&larr; Back to home</a>
        </p>

    </main>
</body>
</html>
