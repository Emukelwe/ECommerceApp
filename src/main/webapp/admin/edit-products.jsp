<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.ProductDAO, com.ecommerce.model.Product" %>
<%
    if (session.getAttribute("user") == null || !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    String productIdStr = request.getParameter("id");
    if (productIdStr == null) {
        response.sendRedirect("products.jsp");
        return;
    }
    
    ProductDAO productDAO = new ProductDAO();
    Product product = productDAO.getProductById(Integer.parseInt(productIdStr));
    
    if (product == null) {
        response.sendRedirect("products.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Product - E-Shop</title>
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
                <nav aria-label="breadcrumb" class="mb-4">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="dashboard.jsp">Dashboard</a></li>
                        <li class="breadcrumb-item"><a href="products.jsp">Products</a></li>
                        <li class="breadcrumb-item active">Edit Product</li>
                    </ol>
                </nav>
                
                <div class="card">
                    <div class="card-header bg-white">
                        <h4 class="mb-0"><i class="fas fa-edit"></i> Edit Product</h4>
                    </div>
                    <div class="card-body">
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } %>
                        
                        <form action="../products/update" method="post">
                            <input type="hidden" name="productId" value="<%= product.getProductId() %>">
                            
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label for="name" class="form-label">Product Name *</label>
                                    <input type="text" class="form-control" id="name" name="name" 
                                           value="<%= product.getName() %>" required>
                                </div>
                                
                                <div class="col-md-6 mb-3">
                                    <label for="category" class="form-label">Category *</label>
                                    <select class="form-select" id="category" name="category" required>
                                        <option value="Electronics" <%= "Electronics".equals(product.getCategory()) ? "selected" : "" %>>Electronics</option>
                                        <option value="Fashion" <%= "Fashion".equals(product.getCategory()) ? "selected" : "" %>>Fashion</option>
                                        <option value="Home" <%= "Home".equals(product.getCategory()) ? "selected" : "" %>>Home</option>
                                        <option value="Sports" <%= "Sports".equals(product.getCategory()) ? "selected" : "" %>>Sports</option>
                                        <option value="Books" <%= "Books".equals(product.getCategory()) ? "selected" : "" %>>Books</option>
                                    </select>
                                </div>
                                
                                <div class="col-12 mb-3">
                                    <label for="description" class="form-label">Description</label>
                                    <textarea class="form-control" id="description" name="description" rows="3"><%= product.getDescription() %></textarea>
                                </div>
                                
                                <div class="col-md-4 mb-3">
                                    <label for="price" class="form-label">Price *</label>
                                    <div class="input-group">
                                        <span class="input-group-text">$</span>
                                        <input type="number" class="form-control" id="price" name="price" 
                                               step="0.01" min="0" value="<%= product.getPrice() %>" required>
                                    </div>
                                </div>
                                
                                <div class="col-md-4 mb-3">
                                    <label for="stock" class="form-label">Stock Quantity *</label>
                                    <input type="number" class="form-control" id="stock" name="stock" 
                                           min="0" value="<%= product.getStock() %>" required>
                                </div>
                                
                                <div class="col-md-4 mb-3">
                                    <label for="image" class="form-label">Image Filename *</label>
                                    <input type="text" class="form-control" id="image" name="image" 
                                           value="<%= product.getImage() %>" required>
                                    <small class="form-text text-muted">e.g., product.jpg (place in WebContent/images/)</small>
                                </div>
                            </div>
                            
                            <div class="d-flex justify-content-between">
                                <a href="products.jsp" class="btn btn-outline-secondary">
                                    <i class="fas fa-arrow-left"></i> Back to Products
                                </a>
                                <div>
                                    <button type="submit" class="btn btn-primary me-2">
                                        <i class="fas fa-save"></i> Update Product
                                    </button>
                                    <a href="../products/delete?id=<%= product.getProductId() %>" 
                                       class="btn btn-danger"
                                       onclick="return confirm('Are you sure you want to delete this product?')">
                                        <i class="fas fa-trash"></i> Delete Product
                                    </a>
                                </div>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>