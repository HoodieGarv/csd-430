# CSD 430 Project Part 2 (Modules 5, 6 & 7) – Garvin's Movies Database

Garvin Stewart · November 29, 2026

This is the same project as Modules 5 & 6, now with CREATE added. It uses the same database (`CSD430`) and the same table (`garvin_movies_data`).

- **Read (Module 6):** `index.jsp` lists every key in a dropdown. `display.jsp` shows the selected record.
- **Create (Module 7):** `addMovie.jsp` collects the six data fields for a new movie. `MovieBean` validates them and inserts the row. MySQL assigns the `movie_id` key through `AUTO_INCREMENT` when the form is submitted. The user is then redirected to `movieList.jsp`, which shows **all** records in a table, with the new record highlighted and described.

## Database settings (unchanged)

| Setting  | Value                |
|----------|----------------------|
| Database | `CSD430`             |
| User     | `student1`           |
| Password | `pass`               |
| Table    | `garvin_movies_data` |

These values are defined once, as constants at the top of `MovieBean.java`.

## Files

```
src/main/java/csd430/module6/MovieBean.java          JavaBean: JDBC read + create (updated for Module 7)
src/main/java/csd430/module6/MovieTableManager.java  original Java create | populate | drop | reset | show
src/main/webapp/index.jsp                            home: read dropdown, Create links (updated for Module 7)
src/main/webapp/display.jsp                          single-record display (Module 6, unchanged)
src/main/webapp/addMovie.jsp                         NEW: add-record form + validation + insert
src/main/webapp/movieList.jsp                        NEW: all-records display
src/main/webapp/sql/garvincreateTable.sql            creates DB, grants student1, creates table
src/main/webapp/sql/garvinpopulateTable.sql          inserts 12 records
src/main/webapp/sql/garvindropTable.sql              drops the table
src/main/webapp/css/styles.css                       styles (form styles added)
src/main/webapp/WEB-INF/web.xml                      deployment descriptor
src/main/webapp/WEB-INF/lib/mysql-connector-j-8.4.0.jar   JDBC driver
csd430-module7.war                                   ready-to-deploy web archive
```

## Instructor setup

1. **Set up permissions and the table (as MySQL root).** An administrator grants student1 its permissions in this step, not the bean:
   ```
   mysql -u root -p < src/main/webapp/sql/garvincreateTable.sql
   mysql -u student1 -p CSD430 < src/main/webapp/sql/garvinpopulateTable.sql
   ```
2. **Or create, populate, and delete the table from Java.** This needs the database and user from step 1 to exist first:
   ```
   javac -d classes src/main/java/csd430/module6/*.java
   java -cp "classes:src/main/webapp/WEB-INF/lib/mysql-connector-j-8.4.0.jar" csd430.module6.MovieTableManager reset
   java -cp "classes:src/main/webapp/WEB-INF/lib/mysql-connector-j-8.4.0.jar" csd430.module6.MovieTableManager drop
   ```
   (On Windows, use `;` instead of `:` in the classpath.)
3. **Deploy.** Copy `csd430-module7.war` into the `webapps/` folder of Tomcat 10.1, then open
   `http://localhost:8080/csd430-module7/`.

Tested on Java 17 bytecode, Tomcat 10.1, and Connector/J 8.4.0.

Citation: Code drafted with assistance from Claude (Anthropic AI), November 2026, and reviewed and tested by Garvin Stewart.
