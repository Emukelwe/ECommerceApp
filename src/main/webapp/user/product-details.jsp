<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.ProductDAO, com.ecommerce.model.Product" %>
<%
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
    <title><%= product.getName() %> - E-Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <jsp:include page="../header.jsp"/>
    
    <div class="container mt-5">
        <nav aria-label="breadcrumb" class="mb-4">
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="../index.jsp">Home</a></li>
                <li class="breadcrumb-item"><a href="products.jsp">Products</a></li>
                <li class="breadcrumb-item active"><%= product.getName() %></li>
            </ol>
        </nav>
        
        <div class="row">
            <div class="col-md-6">
                <!-- product.getImage() should now be a FULL image URL -->
                <img src="<%= product.getImage() %>" 
                     class="img-fluid rounded" 
                     alt="<%= product.getName() %>"
                     style="max-height: 500px; object-fit: contain;">
            </div>
            
            <div class="col-md-6">
                <div class="card">
                    <div class="card-body">
                        <h2 class="card-title"><%= product.getName() %></h2>
                        <p class="card-text text-muted"><%= product.getDescription() %></p>
                        
                        <div class="mb-3">
                            <h3 class="text-primary">$<%= String.format("%.2f", product.getPrice()) %></h3>
                        </div>
                        
                        <div class="mb-3">
                            <span class="badge bg-info"><%= product.getCategory() %></span>
                            <% if (product.getStock() > 10) { %>
                                <span class="badge bg-success">In Stock (<%= product.getStock() %> available)</span>
                            <% } else if (product.getStock() > 0) { %>
                                <span class="badge bg-warning">Low Stock (<%= product.getStock() %> left)</span>
                            <% } else { %>
                                <span class="badge bg-danger">Out of Stock</span>
                            <% } %>
                        </div>
                        
                        <% if (product.getStock() > 0) { %>
                        <form action="../cart/add" method="post" class="mb-4">
                            <input type="hidden" name="productId" value="<%= product.getProductId() %>">
                            <div class="row align-items-center">
                                <div class="col-md-4 mb-3">
                                    <label for="quantity" class="form-label">Quantity:</label>
                                    <input type="number" class="form-control" id="quantity" 
                                           name="quantity" value="1" min="1" max="<%= product.getStock() %>">
                                </div>
                                <div class="col-md-8">
                                    <button type="submit" class="btn btn-primary btn-lg w-100">
                                        <i class="fas fa-cart-plus"></i> Add to Cart
                                    </button>
                                </div>
                            </div>
                        </form>
                        <% } %>
                        
                        <div class="card">
                            <div class="card-header bg-light">
                                <h5 class="mb-0">Product Details</h5>
                            </div>
                            <div class="card-body">
                                <table class="table">
                                    <tr>
                                        <th>Category:</th>
                                        <td><%= product.getCategory() %></td>
                                    </tr>
                                    <tr>
                                        <th>Price:</th>
                                        <td>$<%= String.format("%.2f", product.getPrice()) %></td>
                                    </tr>
                                    <tr>
                                        <th>Stock:</th>
                                        <td><%= product.getStock() %> units</td>
                                    </tr>
                                </table>
                            </div>
                        </div>
                        
                        <div class="mt-3">
                            <a href="products.jsp" class="btn btn-outline-secondary">
                                <i class="fas fa-arrow-left"></i> Back to Products
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <jsp:include page="../footer.jsp"/>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>