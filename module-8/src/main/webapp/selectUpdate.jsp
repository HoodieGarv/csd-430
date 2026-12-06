<%--
    Name:       Garvin Stewart
    Date:       December 6, 2026
    Assignment: CSD 430 Module 8 - UPDATE, JDBC, and JavaBeans (Project Part 3)
    Purpose:    First update page: uses MovieBean to list every key in
                garvin_movies_data in a dropdown so the user can pick a record to edit.

    Citation:   Drafted with assistance from Claude (Anthropic AI), December 2026;
                reviewed and tested by Garvin Stewart.
--%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Map" %>
<%@ page import="csd430.module6.MovieBean" %>

<%-- Create the bean for this request --%>
<jsp:useBean id="movieBean" class="csd430.module6.MovieBean" scope="request" />

<%
    // Read every key (and its title) from the database through the bean
    Map<Integer, String> movieOptions = movieBean.getMovieOptions();
    String loadError = movieBean.getErrorMessage();
    boolean hasOptions = !movieOptions.isEmpty();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Garvin's Movies Database - Update a Movie</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <main class="container">

        <h1>Update a Movie</h1>

        <%-- Overall description of the update process --%>
        <p class="description">
            Choose the record to change in the <strong>garvin_movies_data</strong> table of the
            <strong>CSD430</strong> database. The next page shows that record's fields in an
            editable form. The key (<code>movie_id</code>) identifies the record, so it is shown
            but cannot be changed.
        </p>

        <ol class="steps">
            <li class="current">Select a record</li>
            <li>Edit its fields</li>
            <li>Review the updated record</li>
        </ol>

        <%-- Show a database error if the keys could not be loaded --%>
        <% if (loadError != null) { %>
            <p class="error"><%= MovieBean.escapeHtml(loadError) %></p>
        <% } %>

        <% if (hasOptions) { %>
            <form action="updateMovie.jsp" method="get" class="lookup-form">
                <label for="movieId">Movie key (movie_id):</label>

                <select id="movieId" name="movieId" required>
                    <option value="" disabled selected>-- Select a key --</option>

                    <%-- One option per key held in the database --%>
                    <% for (Map.Entry<Integer, String> entry : movieOptions.entrySet()) { %>
                        <option value="<%= entry.getKey() %>"><%= entry.getKey() %> - <%= MovieBean.escapeHtml(entry.getValue()) %></option>
                    <% } %>
                </select>

                <button type="submit">Edit Record</button>
            </form>

            <p class="note"><%= movieOptions.size() %> keys found in the database.</p>
        <% } else if (loadError == null) { %>
            <p class="error">The garvin_movies_data table is empty. Run garvinpopulateTable.sql first.</p>
        <% } %>

        <p>
            <a href="movieList.jsp" class="back-link">View all movies</a>
            &nbsp;|&nbsp;
            <a href="index.jsp" class="back-link">&larr; Back to home</a>
        </p>

    </main>
</body>
</html>
