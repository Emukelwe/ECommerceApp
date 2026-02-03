<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpServletRequest" %>
<!DOCTYPE html>
<html>
<head><title>Debug Info</title></head>
<body>
    <h1>Debug Information</h1>
    
    <h2>Request Information:</h2>
    <table border="1">
        <tr><td>Context Path</td><td><%= request.getContextPath() %></td></tr>
        <tr><td>Servlet Path</td><td><%= request.getServletPath() %></td></tr>
        <tr><td>Path Info</td><td><%= request.getPathInfo() %></td></tr>
        <tr><td>Request URI</td><td><%= request.getRequestURI() %></td></tr>
        <tr><td>Request URL</td><td><%= request.getRequestURL() %></td></tr>
        <tr><td>Query String</td><td><%= request.getQueryString() %></td></tr>
    </table>
    
    <h2>Session Information:</h2>
    <table border="1">
        <tr><td>Session ID</td><td><%= session.getId() %></td></tr>
        <tr><td>Is New</td><td><%= session.isNew() %></td></tr>
        <tr><td>Creation Time</td><td><%= new java.util.Date(session.getCreationTime()) %></td></tr>
        <tr><td>User Attribute</td><td><%= session.getAttribute("user") %></td></tr>
    </table>
    
    <h2>Cookies:</h2>
    <%
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            out.println("<table border='1'><tr><th>Name</th><th>Value</th></tr>");
            for (Cookie cookie : cookies) {
                out.println("<tr><td>" + cookie.getName() + "</td><td>" + cookie.getValue() + "</td></tr>");
            }
            out.println("</table>");
        }
    %>
    
    <h2>Test Redirects:</h2>
    <form action="debug.jsp" method="post">
        <input type="hidden" name="test" value="redirect">
        <button type="submit">Test POST Redirect</button>
    </form>
    
    <%
        if ("POST".equals(request.getMethod()) && "redirect".equals(request.getParameter("test"))) {
            response.sendRedirect(request.getContextPath() + "/debug.jsp?redirected=true");
            return;
        }
    %>
</body>
</html>