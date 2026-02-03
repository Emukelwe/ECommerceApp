<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.ProductDAO, com.ecommerce.model.Product, java.util.List" %>
<%
    ProductDAO productDAO = new ProductDAO();
    List<Product> products = productDAO.getAllProducts();
%>
<!DOCTYPE html>
<html>
<head>
    <title>Products - E-Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <jsp:include page="../header.jsp"/>
    
    <div class="container mt-5">
        <div class="row">
            <div class="col-12">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <h2>All Products</h2>
                    <form class="d-flex" action="../search" method="get">
                        <input class="form-control me-2" type="search" name="q" placeholder="Search products...">
                        <button class="btn btn-outline-primary" type="submit">Search</button>
                    </form>
                </div>
                
                <div class="row g-4">
                    <% for (Product product : products) { %>
                    <div class="col-md-4 col-sm-6">
                        <div class="card product-card h-100">
                            <!-- product.getImage() should now be a FULL image URL (e.g. https://...) -->
                            <img src="<%= product.getImage() %>" 
                                 class="card-img-top" alt="<%= product.getName() %>"
                                 style="height: 200px; object-fit: cover;">
                            <div class="card-body">
                                <h5 class="card-title"><%= product.getName() %></h5>
                                <p class="card-text text-muted"><%= product.getDescription() %></p>
                                <div class="d-flex justify-content-between align-items-center">
                                    <h5 class="text-primary mb-0">$<%= String.format("%.2f", product.getPrice()) %></h5>
                                    <span class="badge bg-info"><%= product.getCategory() %></span>
                                </div>
                                <div class="mt-3">
                                    <form action="../cart/add" method="post" class="d-flex">
                                        <input type="hidden" name="productId" value="<%= product.getProductId() %>">
                                        <input type="number" name="quantity" value="1" min="1" 
                                               max="<%= product.getStock() %>" class="form-control form-control-sm me-2" 
                                               style="width: 70px;">
                                        <button type="submit" class="btn btn-primary btn-sm flex-grow-1">
                                            <i class="fas fa-cart-plus"></i> Add to Cart
                                        </button>
                                    </form>
                                </div>
                            </div>
                            <div class="card-footer bg-white">
                                <a href="../products/view?id=<%= product.getProductId() %>" 
                                   class="btn btn-outline-secondary btn-sm w-100">
                                    <i class="fas fa-eye"></i> View Details
                                </a>
                            </div>
                        </div>
                    </div>
                    <% } %>
                </div>
                
                <% if (products.isEmpty()) { %>
                <div class="text-center py-5">
                    <i class="fas fa-box-open fa-4x text-muted mb-3"></i>
                    <h4 class="text-muted">No products available</h4>
                </div>
                <% } %>
            </div>
        </div>
    </div>
    
    <jsp:include page="../footer.jsp"/>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>