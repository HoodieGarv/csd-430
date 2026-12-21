<%--
    Name: Garvin Stewart
    Date: 12/20/2026
    Assignment: CSD 430 Module 10 - Creating Custom Tags (code segments)
    Purpose: Demonstrates a Java tag handler with an attribute, a body-processing tag, and a tag file.
--%>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>

<%-- Java-based tags: the uri matches the <uri> element in WEB-INF/tlds/paperTags.tld --%>
<%@ taglib uri="/paperTags" prefix="paper" %>

<%-- Tag files: tagdir points at the folder that holds the .tag files --%>
<%@ taglib tagdir="/WEB-INF/tags" prefix="ui" %>

<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Custom Tags Demo</title>
    </head>
    <body>
        <h1>Custom Tags Demo</h1>

        <%-- 1. Simple tag with an attribute; try index.jsp?visitor=Garvin --%>
        <paper:greeting name="${empty param.visitor ? 'Guest' : param.visitor}" />

        <%-- 2. Tag that processes its own body --%>
        <p>This sentence has a <paper:highlight color="lightgreen">custom tag</paper:highlight> inside it.</p>

        <%-- 3. Tag file with a body --%>
        <ui:infoCard title="Why use a tag file?">
            Markup-heavy tags are easier to write as .tag files than as Java classes.
        </ui:infoCard>
    </body>
</html>
