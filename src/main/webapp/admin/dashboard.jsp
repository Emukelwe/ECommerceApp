<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.ProductDAO, com.ecommerce.dao.UserDAO, com.ecommerce.dao.OrderDAO" %>
<%
    if (session.getAttribute("user") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    ProductDAO productDAO = new ProductDAO();
    UserDAO userDAO = new UserDAO();
    OrderDAO orderDAO = new OrderDAO();
    
    int productCount = productDAO.getAllProducts().size();
    int userCount = userDAO.getAllUsers().size();
    // For demo, we'll use these values
    int orderCount = 25;
    double revenue = 12580.00;
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - E-Shop</title>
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
                            <a class="nav-link active" href="dashboard.jsp">
                                <i class="fas fa-tachometer-alt"></i> Dashboard
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="products.jsp">
                                <i class="fas fa-box"></i> Manage Products
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="users.jsp">
                                <i class="fas fa-users"></i> Manage Users
                            </a>
                        </li>
                        <li class="nav-item">
                            <!-- Use AuthServlet mapping for logout -->
                            <a class="nav-link text-danger" href="<%= request.getContextPath() %>/logout">
                                <i class="fas fa-sign-out-alt"></i> Logout
                            </a>
                        </li>
                    </ul>
                </div>
            </div>
            
            <div class="col-md-9 col-lg-10 p-4">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h2><i class="fas fa-tachometer-alt"></i> Admin Dashboard</h2>
                    <div class="text-muted">
                        <i class="fas fa-calendar-alt"></i> <%= new java.text.SimpleDateFormat("MMM dd, yyyy").format(new java.util.Date()) %>
                    </div>
                </div>
                
                <div class="row g-4 mb-4">
                    <div class="col-md-3">
                        <div class="card bg-primary text-white">
                            <div class="card-body">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <h6 class="card-title">Total Products</h6>
                                        <h2 class="mb-0"><%= productCount %></h2>
                                    </div>
                                    <i class="fas fa-box fa-3x opacity-50"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-success text-white">
                            <div class="card-body">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <h6 class="card-title">Total Users</h6>
                                        <h2 class="mb-0"><%= userCount %></h2>
                                    </div>
                                    <i class="fas fa-users fa-3x opacity-50"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-info text-white">
                            <div class="card-body">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <h6 class="card-title">Total Orders</h6>
                                        <h2 class="mb-0"><%= orderCount %></h2>
                                    </div>
                                    <i class="fas fa-shopping-cart fa-3x opacity-50"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="card bg-warning text-white">
                            <div class="card-body">
                                <div class="d-flex justify-content-between">
                                    <div>
                                        <h6 class="card-title">Revenue</h6>
                                        <h2 class="mb-0">$<%= String.format("%.2f", revenue) %></h2>
                                    </div>
                                    <i class="fas fa-dollar-sign fa-3x opacity-50"></i>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="row">
                    <div class="col-md-8">
                        <div class="card">
                            <div class="card-header bg-white">
                                <h5 class="mb-0"><i class="fas fa-boxes"></i> Recent Products</h5>
                            </div>
                            <div class="card-body">
                                <div class="table-responsive">
                                    <table class="table table-hover">
                                        <thead>
                                            <tr>
                                                <th>ID</th>
                                                <th>Name</th>
                                                <th>Price</th>
                                                <th>Stock</th>
                                                <th>Category</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <% 
                                                java.util.List<com.ecommerce.model.Product> products = productDAO.getAllProducts();
                                                int count = 0;
                                                for (com.ecommerce.model.Product product : products) {
                                                    if (count >= 5) break;
                                            %>
                                            <tr>
                                                <td><%= product.getProductId() %></td>
                                                <td><%= product.getName() %></td>
                                                <td>$<%= String.format("%.2f", product.getPrice()) %></td>
                                                <td>
                                                    <span class="badge <%= product.getStock() > 10 ? "bg-success" : "bg-warning" %>">
                                                        <%= product.getStock() %>
                                                    </span>
                                                </td>
                                                <td><%= product.getCategory() %></td>
                                            </tr>
                                            <% 
                                                    count++;
                                                } 
                                            %>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="col-md-4">
                        <div class="card">
                            <div class="card-header bg-white">
                                <h5 class="mb-0"><i class="fas fa-chart-pie"></i> Quick Actions</h5>
                            </div>
                            <div class="card-body">
                                <div class="d-grid gap-2">
                                    <a href="add-product.jsp" class="btn btn-primary">
                                        <i class="fas fa-plus-circle"></i> Add New Product
                                    </a>
                                    <a href="products.jsp" class="btn btn-success">
                                        <i class="fas fa-box"></i> View All Products
                                    </a>
                                    <a href="users.jsp" class="btn btn-info">
                                        <i class="fas fa-users"></i> Manage Users
                                    </a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>