<%--
    Name: Garvin Stewart
    Date: 12/20/2026
    Assignment: CSD 430 Module 10 - Creating Custom Tags (code segments)
    Purpose: Tag file that wraps its body in a titled card; no Java class or TLD entry needed.
--%>
<%@ tag body-content="scriptless" pageEncoding="UTF-8" %>
<%@ attribute name="title" required="true" %>

<%-- The tag body is placed where jsp:doBody runs --%>
<div style="border:1px solid #999; padding:10px; margin:10px 0; width:420px;">
    <h3 style="margin-top:0;">${title}</h3>
    <jsp:doBody/>
</div>
