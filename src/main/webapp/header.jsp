<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/">
                <i class="fas fa-shopping-cart"></i> E-Shop
            </a>
            <div class="navbar-nav ms-auto">
                <% if (session.getAttribute("user") == null) { %>
                    <!-- Go through AuthServlet mappings instead of JSP URLs -->
                    <a class="nav-link" href="${pageContext.request.contextPath}/login">Login</a>
                    <a class="nav-link" href="${pageContext.request.contextPath}/register">Register</a>
                <% } else { 
                    String username = (String) session.getAttribute("username");
                %>
                    <span class="navbar-text me-3">
                        Welcome, <%= username %>
                    </span>
                    <!-- /logout is handled by AuthServlet -->
                    <a class="nav-link" href="${pageContext.request.contextPath}/logout">Logout</a>
                <% } %>
            </div>
        </div>
    </nav>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>