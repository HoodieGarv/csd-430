/*
 * Name:       Garvin Stewart
 * Date:       November 22, 2026
 * Updated:    November 29, 2026 - Module 7 (CREATE): added form validation,
 *             insertMovie(), and getAllMovies().
 * Updated:    December 6, 2026 - Module 8 (UPDATE): added updateMovie()
 *             and describeChanges().
 * Updated:    December 13, 2026 - Module 9 (DELETE): added deleteMovie().
 * Assignment: CSD 430 Module 9 - DELETE, JDBC, and JavaBeans (Project Part 4)
 * Purpose:    JavaBean that reads, creates, updates, and deletes movie records in CSD430.garvin_movies_data over JDBC for the JSP pages.
 *
 * Citation:   Drafted with assistance from Claude (Anthropic AI), November 2026;
 *             reviewed and tested by Garvin Stewart.
 */
package csd430.module6;

import java.io.Serializable;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.Year;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class MovieBean implements Serializable {

    private static final long serialVersionUID = 1L;

    // ---------------------------------------------------------------
    // Connection settings required by the assignment. Shared with
    // MovieTableManager so both use the same database, user, and table.
    // ---------------------------------------------------------------
    public static final String JDBC_DRIVER = "com.mysql.cj.jdbc.Driver";
    public static final String DB_URL      = "jdbc:mysql://localhost:3306/CSD430";
    public static final String DB_USER     = "student1";
    public static final String DB_PASSWORD = "pass";
    public static final String TABLE_NAME  = "garvin_movies_data";

    // ---------------------------------------------------------------
    // Input limits for new records. These match the column types in
    // garvincreateTable.sql so MySQL never rejects a validated record.
    // ---------------------------------------------------------------
    public static final int TITLE_MAX_LENGTH    = 100;   // VARCHAR(100)
    public static final int DIRECTOR_MAX_LENGTH = 100;   // VARCHAR(100)
    public static final int GENRE_MAX_LENGTH    = 30;    // VARCHAR(30)
    public static final int MIN_YEAR            = 1901;  // lowest value a MySQL YEAR column holds
    public static final int MIN_RUNTIME         = 1;
    public static final int MAX_RUNTIME         = 999;
    public static final List<String> MPAA_RATINGS =
            Arrays.asList("G", "PG", "PG-13", "R", "NC-17");


    // ---------------------------------------------------------------
    // Properties for one movie record (one per table column)
    // ---------------------------------------------------------------
    private int    movieId;
    private String title;
    private String director;
    private int    releaseYear;
    private String genre;
    private int    runtimeMinutes;
    private String mpaaRating;

    // Last database error, so the JSP can show it instead of crashing
    private String errorMessage;


    /** Required public no-argument constructor for a JavaBean. */
    public MovieBean() {
    }


    // ---------------------------------------------------------------
    // Database access
    // ---------------------------------------------------------------

    /**
     * Opens a JDBC connection using the student1 account.
     * The driver is loaded explicitly because Tomcat does not always
     * auto-register drivers found in WEB-INF/lib.
     */
    public static Connection openConnection() throws SQLException {
        try {
            Class.forName(JDBC_DRIVER);
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC driver not found. "
                    + "Place mysql-connector-j in WEB-INF/lib.", e);
        }
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
    }

    /**
     * Returns every primary key in the table, in order, mapped to its title.
     * The key becomes the dropdown value; the title is a readable label.
     * Returns an empty map (and sets errorMessage) on failure.
     */
    public Map<Integer, String> getMovieOptions() {
        Map<Integer, String> options = new LinkedHashMap<>();
        String sql = "SELECT movie_id, title FROM " + TABLE_NAME + " ORDER BY movie_id";

        try (Connection conn = openConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                options.put(rs.getInt("movie_id"), rs.getString("title"));
            }
        } catch (SQLException e) {
            errorMessage = "Could not load movie keys: " + e.getMessage();
        }
        return options;
    }

    /**
     * Loads the record with the given key into this bean's properties.
     * A PreparedStatement keeps the submitted key from injecting SQL.
     *
     * @param id the movie_id selected by the user
     * @return true if a record was found, false otherwise
     */
    public boolean loadMovie(int id) {
        String sql = "SELECT movie_id, title, director, release_year, genre, "
                   + "runtime_minutes, mpaa_rating FROM " + TABLE_NAME
                   + " WHERE movie_id = ?";

        try (Connection conn = openConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    movieId        = rs.getInt("movie_id");
                    title          = rs.getString("title");
                    director       = rs.getString("director");
                    releaseYear    = rs.getInt("release_year");
                    genre          = rs.getString("genre");
                    runtimeMinutes = rs.getInt("runtime_minutes");
                    mpaaRating     = rs.getString("mpaa_rating");
                    return true;
                }
                errorMessage = "No movie exists with key " + id + ".";
            }
        } catch (SQLException e) {
            errorMessage = "Could not load movie " + id + ": " + e.getMessage();
        }
        return false;
    }


    // ---------------------------------------------------------------
    // CREATE support (Module 7)
    // ---------------------------------------------------------------

    /** Latest release year the form accepts: next year, for announced films. */
    public static int getMaxYear() {
        return Year.now().getValue() + 1;
    }

    /**
     * Copies raw form text into this bean's properties and checks each value.
     * The movie_id is not part of the form: MySQL assigns it on insert.
     *
     * @return a list of problems; an empty list means the record is valid
     */
    public List<String> loadFromForm(String titleText, String directorText, String yearText,
                                     String genreText, String runtimeText, String ratingText) {
        List<String> problems = new ArrayList<>();

        // Text fields: trim, then require a value that fits the column
        title    = (titleText    == null) ? "" : titleText.trim();
        director = (directorText == null) ? "" : directorText.trim();
        genre    = (genreText    == null) ? "" : genreText.trim();

        checkText(problems, "Title", title, TITLE_MAX_LENGTH);
        checkText(problems, "Director", director, DIRECTOR_MAX_LENGTH);
        checkText(problems, "Genre", genre, GENRE_MAX_LENGTH);

        // Release year: whole number inside the YEAR column's range
        releaseYear = parseWholeNumber(yearText);
        if (releaseYear < MIN_YEAR || releaseYear > getMaxYear()) {
            problems.add("Release year must be a whole number from " + MIN_YEAR
                    + " to " + getMaxYear() + ".");
        }

        // Runtime: whole number of minutes
        runtimeMinutes = parseWholeNumber(runtimeText);
        if (runtimeMinutes < MIN_RUNTIME || runtimeMinutes > MAX_RUNTIME) {
            problems.add("Runtime must be a whole number of minutes from " + MIN_RUNTIME
                    + " to " + MAX_RUNTIME + ".");
        }

        // MPAA rating: must be one of the allowed choices
        mpaaRating = (ratingText == null) ? "" : ratingText.trim();
        if (!MPAA_RATINGS.contains(mpaaRating)) {
            problems.add("MPAA rating must be one of: " + String.join(", ", MPAA_RATINGS) + ".");
        }

        return problems;
    }

    /** Adds a problem if a required text value is blank or too long. */
    private static void checkText(List<String> problems, String label, String value, int maxLength) {
        if (value.isEmpty()) {
            problems.add(label + " is required.");
        } else if (value.length() > maxLength) {
            problems.add(label + " must be " + maxLength + " characters or fewer.");
        }
    }

    /** Parses a whole number; returns -1 when the text is blank or not a number. */
    private static int parseWholeNumber(String text) {
        try {
            return Integer.parseInt(text.trim());
        } catch (NumberFormatException | NullPointerException e) {
            return -1;
        }
    }

    /**
     * Inserts this bean's properties as a new row. movie_id is left out of
     * the INSERT so AUTO_INCREMENT assigns the key, which is then read back
     * into the movieId property.
     *
     * @return the new movie_id, or -1 on failure (errorMessage is set)
     */
    public int insertMovie() {
        String sql = "INSERT INTO " + TABLE_NAME + " (title, director, release_year, genre, "
                   + "runtime_minutes, mpaa_rating) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = openConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            stmt.setString(1, title);
            stmt.setString(2, director);
            stmt.setInt(3, releaseYear);
            stmt.setString(4, genre);
            stmt.setInt(5, runtimeMinutes);
            stmt.setString(6, mpaaRating);
            stmt.executeUpdate();

            // Read back the key MySQL generated for the new row
            try (ResultSet keys = stmt.getGeneratedKeys()) {
                if (keys.next()) {
                    movieId = keys.getInt(1);
                    return movieId;
                }
            }
            errorMessage = "The record was saved, but its new key could not be read.";
        } catch (SQLException e) {
            errorMessage = "Could not add the movie: " + e.getMessage();
        }
        return -1;
    }

    /**
     * Returns every record in the table, ordered by key, one bean per row.
     * Returns an empty list (and sets errorMessage) on failure.
     */
    public List<MovieBean> getAllMovies() {
        List<MovieBean> movies = new ArrayList<>();
        String sql = "SELECT movie_id, title, director, release_year, genre, "
                   + "runtime_minutes, mpaa_rating FROM " + TABLE_NAME + " ORDER BY movie_id";

        try (Connection conn = openConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                MovieBean movie = new MovieBean();
                movie.setMovieId(rs.getInt("movie_id"));
                movie.setTitle(rs.getString("title"));
                movie.setDirector(rs.getString("director"));
                movie.setReleaseYear(rs.getInt("release_year"));
                movie.setGenre(rs.getString("genre"));
                movie.setRuntimeMinutes(rs.getInt("runtime_minutes"));
                movie.setMpaaRating(rs.getString("mpaa_rating"));
                movies.add(movie);
            }
        } catch (SQLException e) {
            errorMessage = "Could not load the movie list: " + e.getMessage();
        }
        return movies;
    }

    /**
     * Returns the distinct genres already in the table, used as suggestions
     * in the add form. Returns an empty list on failure.
     */
    public List<String> getGenres() {
        List<String> genres = new ArrayList<>();
        String sql = "SELECT DISTINCT genre FROM " + TABLE_NAME + " ORDER BY genre";

        try (Connection conn = openConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                genres.add(rs.getString("genre"));
            }
        } catch (SQLException e) {
            errorMessage = "Could not load genres: " + e.getMessage();
        }
        return genres;
    }


    // ---------------------------------------------------------------
    // UPDATE support (Module 8)
    // ---------------------------------------------------------------

    /**
     * Saves this bean's properties over the existing row whose key is
     * movieId. The key itself is never changed: it is only used in WHERE.
     * Call loadFromForm() first so the values have been validated.
     *
     * @return true if the record was updated, false otherwise (errorMessage is set)
     */
    public boolean updateMovie() {
        String sql = "UPDATE " + TABLE_NAME + " SET title = ?, director = ?, release_year = ?, "
                   + "genre = ?, runtime_minutes = ?, mpaa_rating = ? WHERE movie_id = ?";

        try (Connection conn = openConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, title);
            stmt.setString(2, director);
            stmt.setInt(3, releaseYear);
            stmt.setString(4, genre);
            stmt.setInt(5, runtimeMinutes);
            stmt.setString(6, mpaaRating);
            stmt.setInt(7, movieId);

            // Connector/J reports rows matched by WHERE, so an update that
            // changes nothing still returns 1; 0 means the key does not exist
            if (stmt.executeUpdate() == 1) {
                return true;
            }
            errorMessage = "No movie exists with key " + movieId + ".";
        } catch (SQLException e) {
            errorMessage = "Could not update movie " + movieId + ": " + e.getMessage();
        }
        return false;
    }

    /**
     * Compares this bean with an earlier copy of the same record and lists
     * the fields whose values differ. Used to highlight what an update changed.
     *
     * @param before the record as it was before the update
     * @return names of changed fields (empty if nothing changed)
     */
    public List<String> describeChanges(MovieBean before) {
        List<String> changed = new ArrayList<>();
        if (!title.equals(before.getTitle()))             { changed.add("Title"); }
        if (!director.equals(before.getDirector()))       { changed.add("Director"); }
        if (releaseYear != before.getReleaseYear())       { changed.add("Release Year"); }
        if (!genre.equals(before.getGenre()))             { changed.add("Genre"); }
        if (runtimeMinutes != before.getRuntimeMinutes()) { changed.add("Runtime (min)"); }
        if (!mpaaRating.equals(before.getMpaaRating()))   { changed.add("MPAA Rating"); }
        return changed;
    }


    // ---------------------------------------------------------------
    // DELETE support (Module 9)
    // ---------------------------------------------------------------

    /**
     * Deletes the row whose key is the given id. The record is first loaded
     * into this bean, so the page can still describe what was removed.
     * A PreparedStatement keeps the submitted key from injecting SQL.
     *
     * @param id the movie_id selected by the user
     * @return true if exactly one record was deleted, false otherwise (errorMessage is set)
     */
    public boolean deleteMovie(int id) {
        // Keep a copy of the record's values for the confirmation message
        if (!loadMovie(id)) {
            return false;   // loadMovie() has already set errorMessage
        }

        String sql = "DELETE FROM " + TABLE_NAME + " WHERE movie_id = ?";

        try (Connection conn = openConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, id);

            if (stmt.executeUpdate() == 1) {
                return true;
            }
            // Another user may have deleted it between the load and the delete
            errorMessage = "Movie " + id + " was already deleted.";
        } catch (SQLException e) {
            errorMessage = "Could not delete movie " + id + ": " + e.getMessage();
        }
        return false;
    }


    // ---------------------------------------------------------------
    // Helper: makes database text safe to place inside HTML
    // ---------------------------------------------------------------
    public static String escapeHtml(String text) {
        if (text == null) {
            return "";
        }
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#39;");
    }


    // ---------------------------------------------------------------
    // Getters and setters
    // ---------------------------------------------------------------
    public int getMovieId() { return movieId; }
    public void setMovieId(int movieId) { this.movieId = movieId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDirector() { return director; }
    public void setDirector(String director) { this.director = director; }

    public int getReleaseYear() { return releaseYear; }
    public void setReleaseYear(int releaseYear) { this.releaseYear = releaseYear; }

    public String getGenre() { return genre; }
    public void setGenre(String genre) { this.genre = genre; }

    public int getRuntimeMinutes() { return runtimeMinutes; }
    public void setRuntimeMinutes(int runtimeMinutes) { this.runtimeMinutes = runtimeMinutes; }

    public String getMpaaRating() { return mpaaRating; }
    public void setMpaaRating(String mpaaRating) { this.mpaaRating = mpaaRating; }

    public String getErrorMessage() { return errorMessage; }
    public void setErrorMessage(String errorMessage) { this.errorMessage = errorMessage; }
}
