<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.UserDAO, com.ecommerce.model.User, java.util.List" %>
<%
    if (session.getAttribute("user") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    UserDAO userDAO = new UserDAO();
    List<User> users = userDAO.getAllUsers();
%>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Users - E-Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="../stylesheet" href="../css/style.css">
    <style>
        .admin-sidebar {
            min-height: calc(100vh - 56px);
            background-color: #f8f9fc;
            border-right: 1px solid #dee2e6;
        }
        .admin-sidebar .nav-link {
            color: #6e707e;
            padding: 0.75rem 1rem;
            border-left: 3px solid transparent;
        }
        .admin-sidebar .nav-link:hover {
            color: #4e73df;
            background-color: #eaecf4;
        }
        .admin-sidebar .nav-link.active {
            color: #4e73df;
            background-color: #eaecf4;
            border-left-color: #4e73df;
        }
    </style>
</head>
<body>
    <jsp:include page="../header.jsp"/>
    
    <div class="container-fluid">
        <div class="row">
            <div class="col-md-3 col-lg-2 p-0">
                <div class="admin-sidebar">
                    <div class="sidebar-header bg-primary text-white p-3">
                        <h5><i class="fas fa-user-shield"></i> Admin Panel</h5>
                        <small>Welcome, <%= session.getAttribute("username") %></small>
                    </div>
                    <ul class="nav flex-column">
                        <li class="nav-item">
                            <a class="nav-link" href="dashboard.jsp">
                                <i class="fas fa-tachometer-alt"></i> Dashboard
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="products.jsp">
                                <i class="fas fa-box"></i> Manage Products
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link active" href="users.jsp">
                                <i class="fas fa-users"></i> Manage Users
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-danger" href="<%= request.getContextPath() %>/logout">
                                <i class="fas fa-sign-out-alt"></i> Logout
                            </a>
                        </li>
                    </ul>
                </div>
            </div>
            
            <div class="col-md-9 col-lg-10 p-4">
                <h2 class="mb-4"><i class="fas fa-users"></i> Manage Users</h2>
                
                <div class="card">
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Username</th>
                                        <th>Email</th>
                                        <th>Role</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (User user : users) { %>
                                    <tr>
                                        <td><%= user.getUserId() %></td>
                                        <td><%= user.getUsername() %></td>
                                        <td><%= user.getEmail() %></td>
                                        <td>
                                            <span class="badge <%= "ADMIN".equals(user.getRole()) ? "bg-danger" : "bg-info" %>">
                                                <%= user.getRole() %>
                                            </span>
                                        </td>
                                        <td>
                                            <% if (!"ADMIN".equals(user.getRole())) { %>
                                            <button class="btn btn-sm btn-outline-warning" 
                                                    onclick="makeAdmin(<%= user.getUserId() %>, '<%= user.getUsername() %>')">
                                                <i class="fas fa-user-shield"></i> Make Admin
                                            </button>
                                            <% } %>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function makeAdmin(userId, username) {
            if (confirm('Make ' + username + ' an administrator?')) {
                // Call AdminUserController to update role and reload page
                window.location.href = '<%= request.getContextPath() %>/admin/make-admin?userId=' + userId;
            }
        }
    </script>
</body>
</html>