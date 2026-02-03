<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.ProductDAO, com.ecommerce.model.Product, java.util.List" %>
<%
    if (session.getAttribute("user") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    ProductDAO productDAO = new ProductDAO();
    List<Product> products = productDAO.getAllProducts();
%>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Products - E-Shop</title>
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
                            <a class="nav-link active" href="products.jsp">
                                <i class="fas fa-box"></i> Manage Products
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="users.jsp">
                                <i class="fas fa-users"></i> Manage Users
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link text-danger" href="../auth/logout">
                                <i class="fas fa-sign-out-alt"></i> Logout
                            </a>
                        </li>
                    </ul>
                </div>
            </div>
            
            <div class="col-md-9 col-lg-10 p-4">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h2><i class="fas fa-box"></i> Manage Products</h2>
                    <a href="add-product.jsp" class="btn btn-primary">
                        <i class="fas fa-plus"></i> Add New Product
                    </a>
                </div>
                
                <% if (request.getAttribute("error") != null) { %>
                    <div class="alert alert-danger">
                        <%= request.getAttribute("error") %>
                    </div>
                <% } %>
                
                <% if (request.getAttribute("success") != null) { %>
                    <div class="alert alert-success">
                        <%= request.getAttribute("success") %>
                    </div>
                <% } %>
                
                <div class="card">
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>ID</th>
                                        <th>Image</th>
                                        <th>Name</th>
                                        <th>Price</th>
                                        <th>Stock</th>
                                        <th>Category</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Product product : products) { %>
                                    <tr>
                                        <td><%= product.getProductId() %></td>
                                        <td>
                                            <!-- product.getImage() should now be a FULL image URL -->
                                            <img src="<%= product.getImage() %>" 
                                                 alt="<%= product.getName() %>" 
                                                 style="width: 50px; height: 50px; object-fit: cover;">
                                        </td>
                                        <td><%= product.getName() %></td>
                                        <td>$<%= String.format("%.2f", product.getPrice()) %></td>
                                        <td>
                                            <span class="badge <%= product.getStock() > 10 ? "bg-success" : "bg-warning" %>">
                                                <%= product.getStock() %>
                                            </span>
                                        </td>
                                        <td><%= product.getCategory() %></td>
                                        <td>
                                            <a href="edit-product.jsp?id=<%= product.getProductId() %>" 
                                               class="btn btn-sm btn-outline-primary me-2">
                                                <i class="fas fa-edit"></i>
                                            </a>
                                            <a href="../products/delete?id=<%= product.getProductId() %>" 
                                               class="btn btn-sm btn-outline-danger"
                                               onclick="return confirm('Are you sure you want to delete this product?')">
                                                <i class="fas fa-trash"></i>
                                            </a>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                        
                        <% if (products.isEmpty()) { %>
                        <div class="text-center py-5">
                            <i class="fas fa-box-open fa-4x text-muted mb-3"></i>
                            <h4 class="text-muted">No products found</h4>
                            <p class="text-muted">Add your first product to get started</p>
                            <a href="add-product.jsp" class="btn btn-primary">
                                <i class="fas fa-plus"></i> Add Product
                            </a>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>