# CSD 430 Project Part 4 (Modules 5–9) – Garvin's Movies Database

Garvin Stewart · December 13, 2026

This is the same project as Modules 5–8, now with DELETE added, completing all four CRUD operations. It uses the same database (`CSD430`) and the same table (`garvin_movies_data`).

- **Read (Module 6):** `index.jsp` lists every key in a dropdown. `display.jsp` shows the selected record.
- **Create (Module 7):** `addMovie.jsp` collects the six data fields for a new movie. `MovieBean` validates them and inserts the row. MySQL assigns the `movie_id` key through `AUTO_INCREMENT` when the form is submitted. The user is then redirected to `movieList.jsp`, which shows **all** records in a table, with the new record highlighted and described.
- **Update (Module 8):** `selectUpdate.jsp` lists every key in a dropdown. `updateMovie.jsp` shows the chosen record with each field in an input, except the key, which is read-only. `MovieBean` validates the edits and saves them with a prepared `UPDATE` statement. `updateResult.jsp` then re-reads the record and shows it in a table. The table header has a row of field names and a row of SQL types, and changed values are highlighted.
- **Delete (Module 9):** `deleteMovie.jsp` shows every record in a table above a dropdown of all keys. Deleting a key removes that record through `MovieBean` with a prepared `DELETE` statement. The page then reloads with the remaining records and keys, so another record can be deleted. Once every record is gone, the table still shows its header row.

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
src/main/java/csd430/module6/MovieBean.java          JavaBean: JDBC read + create + update + delete (updated for Module 9)
src/main/java/csd430/module6/MovieTableManager.java  original Java create | populate | drop | reset | show
src/main/webapp/index.jsp                            home: read dropdown, Create/Update/Delete links (updated for Module 9)
src/main/webapp/display.jsp                          single-record display (Module 6, unchanged)
src/main/webapp/addMovie.jsp                         add-record form (Module 7) + validation + insert
src/main/webapp/movieList.jsp                        all-records display (Module 7)
src/main/webapp/selectUpdate.jsp                     dropdown of keys to update (Module 8)
src/main/webapp/updateMovie.jsp                      edit form (key read-only) + validation + update (Module 8)
src/main/webapp/updateResult.jsp                     updated record with field names and types (Module 8)
src/main/webapp/deleteMovie.jsp                      NEW: all records + key dropdown; delete and redisplay
src/main/webapp/sql/garvincreateTable.sql            creates DB, grants student1, creates table
src/main/webapp/sql/garvinpopulateTable.sql          inserts 12 records
src/main/webapp/sql/garvindropTable.sql              drops the table
src/main/webapp/css/styles.css                       styles (form, update, and delete styles added)
src/main/webapp/WEB-INF/web.xml                      deployment descriptor
src/main/webapp/WEB-INF/lib/mysql-connector-j-8.4.0.jar   JDBC driver
csd430-module9.war                                   ready-to-deploy web archive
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
3. **Deploy.** Copy `csd430-module9.war` into the `webapps/` folder of Tomcat 10.1, then open
   `http://localhost:8080/csd430-module9/`.

Tested on Java 17 bytecode, Tomcat 10.1, and Connector/J 8.4.0.

Citation: Code drafted with assistance from Claude (Anthropic AI), November–December 2026, and reviewed and tested by Garvin Stewart.
