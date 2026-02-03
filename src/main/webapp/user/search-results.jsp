<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.ProductDAO, com.ecommerce.model.Product, java.util.*" %>
<%
    ProductDAO productDAO = new ProductDAO();
    List<Product> allProducts = productDAO.getAllProducts();
    Set<String> categories = new HashSet<>();
    for (Product p : allProducts) {
        categories.add(p.getCategory());
    }
    
    List<Product> products = (List<Product>) request.getAttribute("products");
    if (products == null) {
        products = allProducts;
    }
    
    String searchQuery = (String) request.getAttribute("searchQuery");
    String selectedCategory = (String) request.getAttribute("selectedCategory");
    String minPrice = (String) request.getAttribute("minPrice");
    String maxPrice = (String) request.getAttribute("maxPrice");
    String sortBy = (String) request.getAttribute("sortBy");
    Integer resultCount = (Integer) request.getAttribute("resultCount");
    if (resultCount == null) {
        resultCount = products.size();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Search Results - E-Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <jsp:include page="../header.jsp"/>
    
    <div class="container mt-5">
        <div class="row">
            <div class="col-12">
                <nav aria-label="breadcrumb" class="mb-4">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="../index.jsp">Home</a></li>
                        <li class="breadcrumb-item active">
                            <% if (searchQuery != null && !searchQuery.isEmpty()) { %>
                                Search: "<%= searchQuery %>"
                            <% } else { %>
                                Products
                            <% } %>
                        </li>
                    </ol>
                </nav>
                
                <div class="row">
                    <div class="col-lg-3">
                        <div class="card mb-4">
                            <div class="card-header bg-white">
                                <h5 class="mb-0"><i class="fas fa-filter"></i> Filters</h5>
                            </div>
                            <div class="card-body">
                                <form action="../search" method="get" id="filterForm">
                                    <div class="mb-3">
                                        <label for="searchQuery" class="form-label">Search</label>
                                        <div class="input-group">
                                            <input type="text" class="form-control" id="searchQuery" 
                                                   name="q" value="<%= searchQuery != null ? searchQuery : "" %>" 
                                                   placeholder="Search products...">
                                            <button class="btn btn-primary" type="submit">
                                                <i class="fas fa-search"></i>
                                            </button>
                                        </div>
                                    </div>
                                    
                                    <div class="mb-3">
                                        <label class="form-label">Category</label>
                                        <select class="form-select" name="category" onchange="this.form.submit()">
                                            <option value="">All Categories</option>
                                            <% for (String category : categories) { %>
                                            <option value="<%= category %>" 
                                                <%= (selectedCategory != null && selectedCategory.equals(category)) ? "selected" : "" %>>
                                                <%= category %>
                                            </option>
                                            <% } %>
                                        </select>
                                    </div>
                                    
                                    <div class="mb-3">
                                        <label class="form-label">Price Range</label>
                                        <div class="row">
                                            <div class="col-6">
                                                <input type="number" class="form-control form-control-sm" 
                                                       name="minPrice" placeholder="Min" 
                                                       value="<%= minPrice != null ? minPrice : "" %>"
                                                       onchange="this.form.submit()">
                                            </div>
                                            <div class="col-6">
                                                <input type="number" class="form-control form-control-sm" 
                                                       name="maxPrice" placeholder="Max" 
                                                       value="<%= maxPrice != null ? maxPrice : "" %>"
                                                       onchange="this.form.submit()">
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <div class="mb-3">
                                        <label class="form-label">Sort By</label>
                                        <select class="form-select" name="sortBy" onchange="this.form.submit()">
                                            <option value="">Default</option>
                                            <option value="price_low" <%= "price_low".equals(sortBy) ? "selected" : "" %>>Price: Low to High</option>
                                            <option value="price_high" <%= "price_high".equals(sortBy) ? "selected" : "" %>>Price: High to Low</option>
                                            <option value="name_asc" <%= "name_asc".equals(sortBy) ? "selected" : "" %>>Name: A to Z</option>
                                            <option value="name_desc" <%= "name_desc".equals(sortBy) ? "selected" : "" %>>Name: Z to A</option>
                                        </select>
                                    </div>
                                    
                                    <button type="button" class="btn btn-outline-secondary w-100" 
                                            onclick="resetFilters()">
                                        <i class="fas fa-redo"></i> Reset Filters
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                    
                    <div class="col-lg-9">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <div>
                                <h2 class="mb-0">
                                    <% if (searchQuery != null && !searchQuery.isEmpty()) { %>
                                        Search: "<%= searchQuery %>"
                                    <% } else { %>
                                        Products
                                    <% } %>
                                </h2>
                                <p class="text-muted mb-0">Showing <%= resultCount %> results</p>
                            </div>
                        </div>
                        
                        <% if (products.isEmpty()) { %>
                        <div class="card text-center py-5">
                            <div class="card-body">
                                <i class="fas fa-search fa-4x text-muted mb-3"></i>
                                <h4 class="text-muted">No products found</h4>
                                <p class="text-muted mb-4">
                                    <% if (searchQuery != null && !searchQuery.isEmpty()) { %>
                                        No products match your search for "<%= searchQuery %>"
                                    <% } else { %>
                                        No products available in this category
                                    <% } %>
                                </p>
                                <button class="btn btn-primary" onclick="resetFilters()">
                                    <i class="fas fa-redo"></i> Reset Filters
                                </button>
                            </div>
                        </div>
                        <% } else { %>
                        <div class="row g-4">
                            <% for (Product product : products) { %>
                            <div class="col-md-4 col-sm-6">
                                <div class="card product-card h-100">
                                    <img src="../images/<%= product.getImage() %>" 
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
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <jsp:include page="../footer.jsp"/>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function resetFilters() {
            document.getElementById('filterForm').reset();
            window.location.href = '../search';
        }
    </script>
</body>
</html>