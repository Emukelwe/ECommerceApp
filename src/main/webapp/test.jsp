<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Test Page</title>
</head>
<body>
    <h1>Direct JSP Test</h1>
    <p>If you can see this, JSPs are working.</p>
    
    <h2>Test Links:</h2>
    <ul>
        <li><a href="<%= request.getContextPath() %>/">Home</a></li>
        <li><a href="<%= request.getContextPath() %>/auth/login.jsp">Login JSP</a></li>
        <li><a href="<%= request.getContextPath() %>/user/products.jsp">Products JSP</a></li>
        <li><a href="<%= request.getContextPath() %>/test">Test Servlet</a></li>
    </ul>
    
    <h2>Session Info:</h2>
    <p>Session ID: <%= session.getId() %></p>
    <p>Is New: <%= session.isNew() %></p>
</body>
</html>