<%--
    Name:       Garvin Stewart
    Date:       November 29, 2026
    Assignment: CSD 430 Module 7 - CREATE, JDBC, and JavaBeans (Project Part 2)
    Purpose:    Display page: uses MovieBean to read every record in garvin_movies_data
                and shows them in an HTML table, highlighting a newly added record.

    Citation:   Drafted with assistance from Claude (Anthropic AI), November 2026;
                reviewed and tested by Garvin Stewart.
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="csd430.module6.MovieBean" %>

<%-- Create the bean for this request --%>
<jsp:useBean id="movieBean" class="csd430.module6.MovieBean" scope="request" />

<%
    // Read every record from the database through the bean
    List<MovieBean> movies = movieBean.getAllMovies();
    String loadError = movieBean.getErrorMessage();

    // Key of the record just added (sent by addMovie.jsp), or -1 if none
    int newId = -1;
    try {
        newId = Integer.parseInt(request.getParameter("newId"));
    } catch (NumberFormatException e) {
        newId = -1;
    }

    // Find the new record in the list so it can be described above the table
    MovieBean newMovie = null;
    for (MovieBean movie : movies) {
        if (movie.getMovieId() == newId) {
            newMovie = movie;
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Garvin's Movies Database - All Movies</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <main class="container">

        <h1>All Movies</h1>

        <%-- Overall data description --%>
        <p class="description">
            Every record in the <strong>garvin_movies_data</strong> table in the
            <strong>CSD430</strong> database, read through the MovieBean JavaBean and sorted by
            key. Each row is one feature film: its title, director, release year, genre,
            runtime, and MPAA rating. Keys are assigned by MySQL when a record is added.
        </p>

        <%-- Record description for the movie just added --%>
        <% if (newMovie != null) { %>
            <p class="success">
                <strong>Record added.</strong> MySQL assigned key <%= newMovie.getMovieId() %> to
                <em><%= MovieBean.escapeHtml(newMovie.getTitle()) %></em>, a
                <%= newMovie.getReleaseYear() %> <%= MovieBean.escapeHtml(newMovie.getGenre()) %>
                film directed by <%= MovieBean.escapeHtml(newMovie.getDirector()) %>
                (<%= newMovie.getRuntimeMinutes() %> minutes, rated
                <%= MovieBean.escapeHtml(newMovie.getMpaaRating()) %>). It is highlighted below.
            </p>
        <% } %>

        <% if (loadError != null) { %>

            <p class="error"><%= MovieBean.escapeHtml(loadError) %></p>

        <% } else if (movies.isEmpty()) { %>

            <p class="error">The garvin_movies_data table is empty. Run garvinpopulateTable.sql or add a movie.</p>

        <% } else { %>

            <%-- All records: one column per field, titles in thead --%>
            <table class="record-table">
                <caption><%= movies.size() %> records in garvin_movies_data</caption>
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
                        <tr class="<%= (movie.getMovieId() == newId) ? "new-record" : "" %>">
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
                <tr><td>Movie ID</td><td>movie_id</td><td>INT, primary key</td><td>Unique key, assigned automatically (AUTO_INCREMENT) when a record is added.</td></tr>
                <tr><td>Title</td><td>title</td><td>VARCHAR(100)</td><td>Official title of the film.</td></tr>
                <tr><td>Director</td><td>director</td><td>VARCHAR(100)</td><td>Credited director (or directing team).</td></tr>
                <tr><td>Release Year</td><td>release_year</td><td>YEAR</td><td>Year the film opened in U.S. theaters.</td></tr>
                <tr><td>Genre</td><td>genre</td><td>VARCHAR(30)</td><td>Primary genre the film is classified under.</td></tr>
                <tr><td>Runtime (min)</td><td>runtime_minutes</td><td>SMALLINT</td><td>Theatrical running time in minutes.</td></tr>
                <tr><td>MPAA Rating</td><td>mpaa_rating</td><td>VARCHAR(5)</td><td>Motion Picture Association content rating (G, PG, PG-13, R, NC-17).</td></tr>
            </tbody>
        </table>

        <p>
            <a href="addMovie.jsp" class="back-link">+ Add another movie</a>
            &nbsp;|&nbsp;
            <a href="index.jsp" class="back-link">&larr; Back to home</a>
        </p>

    </main>
</body>
</html>
