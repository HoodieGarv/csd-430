<%--
    Name:       Garvin Stewart
    Date:       November 22, 2026
    Updated:    November 29, 2026 - Module 7: added the Create section (link to
                addMovie.jsp), a View All link, and new rows in the deliverables table.
    Updated:    December 6, 2026 - Module 8: added the Update section (link to
                selectUpdate.jsp) and Update rows in the deliverables table.
    Updated:    December 13, 2026 - Module 9: added the Delete section (link to
                deleteMovie.jsp) and a Delete row in the deliverables table.
    Assignment: CSD 430 Module 9 - DELETE, JDBC, and JavaBeans (Project Part 4)
    Purpose:    Home page: uses MovieBean to list every key in garvin_movies_data in a dropdown,
                links to the add, update, and delete pages, and links to the project's CRUD deliverables.

    Citation:   Drafted with assistance from Claude (Anthropic AI), November 2026;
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
    <title>Garvin's Movies Database - Lookup</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body>
    <main class="container">

        <h1>Garvin's Movies Database</h1>

        <%-- Overall data description --%>
        <p class="description">
            This application reads from the <strong>garvin_movies_data</strong> table in the
            <strong>CSD430</strong> MySQL database. Each record describes one feature film:
            its title, director, release year, genre, runtime, and MPAA rating. The table starts
            with 12 well-known films (1972&ndash;2018); films can be added, updated, and deleted
            below. Choose a movie key to view one record, add a new movie, update or delete an
            existing one, or view every record.
        </p>


        <%-- READ: lookup form --%>
        <h2>Read a Record</h2>

        <%-- Show a database error if the keys could not be loaded --%>
        <% if (loadError != null) { %>
            <p class="error"><%= MovieBean.escapeHtml(loadError) %></p>
        <% } %>

        <% if (hasOptions) { %>
            <form action="display.jsp" method="get" class="lookup-form">
                <label for="movieId">Movie key (movie_id):</label>

                <select id="movieId" name="movieId" required>
                    <option value="" disabled selected>-- Select a key --</option>

                    <%-- One option per key held in the database --%>
                    <% for (Map.Entry<Integer, String> entry : movieOptions.entrySet()) { %>
                        <option value="<%= entry.getKey() %>"><%= entry.getKey() %> - <%= MovieBean.escapeHtml(entry.getValue()) %></option>
                    <% } %>
                </select>

                <button type="submit">View Record</button>
            </form>

            <p class="note"><%= movieOptions.size() %> keys found in the database.</p>
        <% } else if (loadError == null) { %>
            <p class="error">The garvin_movies_data table is empty. Run garvinpopulateTable.sql first.</p>
        <% } %>


        <%-- CREATE: link to the add-record form (Module 7) --%>
        <h2>Create a Record</h2>
        <p>
            Add a new movie to the table. You enter six fields; MySQL assigns the key.
        </p>
        <p class="action-links">
            <a href="addMovie.jsp" class="button-link">+ Add a Movie</a>
            <a href="movieList.jsp" class="button-link secondary">View All Movies</a>
        </p>


        <%-- UPDATE: link to the record-selection page (Module 8) --%>
        <h2>Update a Record</h2>
        <p>
            Pick a movie by key, edit any of its six fields, and review the saved result.
            The key itself cannot be changed.
        </p>
        <p class="action-links">
            <a href="selectUpdate.jsp" class="button-link">Update a Movie</a>
        </p>


        <%-- DELETE: link to the delete page (Module 9) --%>
        <h2>Delete a Record</h2>
        <p>
            View every record, pick a key, and delete that movie. The list refreshes after each
            delete so you can keep going until the table is empty.
        </p>
        <p class="action-links">
            <a href="deleteMovie.jsp" class="button-link danger">Delete Movies</a>
        </p>


        <%-- Links to every CRUD deliverable for this project --%>
        <h2>Module Deliverables</h2>
        <table class="field-table">
            <thead>
                <tr>
                    <th>CRUD Operation</th>
                    <th>Deliverable</th>
                    <th>Description</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td>Create</td>
                    <td><a href="sql/garvincreateTable.sql">garvincreateTable.sql</a></td>
                    <td>Creates the CSD430 database, grants student1 access, and creates the table.</td>
                </tr>
                <tr>
                    <td>Create</td>
                    <td><a href="sql/garvinpopulateTable.sql">garvinpopulateTable.sql</a></td>
                    <td>Inserts the 12 movie records.</td>
                </tr>
                <tr>
                    <td>Create</td>
                    <td><a href="addMovie.jsp">addMovie.jsp</a> &rarr; movieList.jsp</td>
                    <td>Module 7: form adds one record through MovieBean; MySQL assigns the key; all records are then displayed.</td>
                </tr>
                <tr>
                    <td>Read</td>
                    <td><a href="index.jsp">index.jsp</a> &rarr; display.jsp</td>
                    <td>Selects a key from the dropdown above and displays that record through MovieBean.</td>
                </tr>
                <tr>
                    <td>Read</td>
                    <td><a href="movieList.jsp">movieList.jsp</a></td>
                    <td>Displays every record in the table through MovieBean.</td>
                </tr>
                <tr>
                    <td>Update</td>
                    <td><a href="selectUpdate.jsp">selectUpdate.jsp</a> &rarr; updateMovie.jsp &rarr; updateResult.jsp</td>
                    <td>Module 8: choose a key, edit the record (key read-only), and view the updated record with field types.</td>
                </tr>
                <tr>
                    <td>Delete</td>
                    <td><a href="deleteMovie.jsp">deleteMovie.jsp</a></td>
                    <td>Module 9: shows all records with a key dropdown; deletes the selected record and redisplays the remaining records and keys.</td>
                </tr>
                <tr>
                    <td>Delete</td>
                    <td><a href="sql/garvindropTable.sql">garvindropTable.sql</a></td>
                    <td>Drops the table so it can be rebuilt.</td>
                </tr>
            </tbody>
        </table>

    </main>
</body>
</html>
