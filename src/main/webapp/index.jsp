<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>E-Shop - Home</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        .hero {
            background: linear-gradient(135deg, #1a0026 0%, #2d003d 50%, #400054 100%);
            color: white;
            padding: 80px 0;
        }
        .feature-icon {
            font-size: 3rem;
            margin-bottom: 20px;
        }
        .product-card {
            transition: transform 0.3s;
        }
        .product-card:hover {
            transform: translateY(-5px);
        }
    </style>
</head>
<body>
    <!-- Navigation -->
    <nav class="navbar navbar-expand-lg navbar-dark" style="background: rgba(0, 0, 0, 0.6) !important; backdrop-filter: blur(10px); border-bottom: 1px solid rgba(255, 255, 255, 0.1);">
        <div class="container">
            <a class="navbar-brand" href="<%= request.getContextPath() %>/">
                <i class="fas fa-shopping-cart"></i> E-Shop
            </a>
            <div class="collapse navbar-collapse">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link active" href="<%= request.getContextPath() %>/">Home</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/user/products.jsp">Products</a>
                    </li>
                </ul>
                <ul class="navbar-nav">
                    <% if (session.getAttribute("user") == null) { %>
                        <li class="nav-item">
                            <a class="nav-link" href="<%= request.getContextPath() %>/login">Login</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="<%= request.getContextPath() %>/register">Register</a>
                        </li>
                    <% } else { %>
                        <li class="nav-item">
                            <a class="nav-link" href="<%= request.getContextPath() %>/user/home.jsp">
                                Welcome, <%= session.getAttribute("username") %>
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="<%= request.getContextPath() %>/logout">Logout</a>
                        </li>
                    <% } %>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-md-6">
                    <h1 class="display-4 fw-bold">Welcome to E-Shop</h1>
                    <p class="lead">Your one-stop destination for all shopping needs. Quality products at unbeatable prices.</p>
                    <a href="<%= request.getContextPath() %>/user/products.jsp" class="btn btn-light btn-lg me-3">
                        <i class="fas fa-shopping-bag"></i> Shop Now
                    </a>
                    <% if (session.getAttribute("user") == null) { %>
                        <a href="<%= request.getContextPath() %>/register" class="btn btn-outline-light btn-lg">
                            <i class="fas fa-user-plus"></i> Join Now
                        </a>
                    <% } %>
                </div>
                <div class="col-md-6">
                    <img src="https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80" 
                         class="img-fluid rounded shadow" alt="Shopping">
                </div>
            </div>
        </div>
    </section>

    <!-- Features -->
    <section class="py-5">
        <div class="container">
            <div class="row text-center">
                <div class="col-md-4 mb-4">
                    <i class="fas fa-shipping-fast feature-icon text-primary"></i>
                    <h3>Free Shipping</h3>
                    <p>Free delivery on orders over $50</p>
                </div>
                <div class="col-md-4 mb-4">
                    <i class="fas fa-shield-alt feature-icon text-success"></i>
                    <h3>Secure Payment</h3>
                    <p>100% secure payment</p>
                </div>
                <div class="col-md-4 mb-4">
                    <i class="fas fa-headset feature-icon text-warning"></i>
                    <h3>24/7 Support</h3>
                    <p>Round-the-clock support</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Categories -->
    <section class="py-5" style="background: rgba(0, 0, 0, 0.2) !important;">
        <div class="container">
            <h2 class="text-center mb-5">Shop by Category</h2>
            <div class="row">
                <div class="col-md-3 mb-4">
                    <div class="card text-center h-100">
                        <div class="card-body">
                            <i class="fas fa-laptop fa-3x text-primary mb-3"></i>
                            <h5>Electronics</h5>
                        </div>
                    </div>
                </div>
                <div class="col-md-3 mb-4">
                    <div class="card text-center h-100">
                        <div class="card-body">
                            <i class="fas fa-tshirt fa-3x text-primary mb-3"></i>
                            <h5>Fashion</h5>
                        </div>
                    </div>
                </div>
                <div class="col-md-3 mb-4">
                    <div class="card text-center h-100">
                        <div class="card-body">
                            <i class="fas fa-home fa-3x text-primary mb-3"></i>
                            <h5>Home & Living</h5>
                        </div>
                    </div>
                </div>
                <div class="col-md-3 mb-4">
                    <div class="card text-center h-100">
                        <div class="card-body">
                            <i class="fas fa-book fa-3x text-primary mb-3"></i>
                            <h5>Books</h5>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="text-white py-4" style="background: rgba(0, 0, 0, 0.6) !important; backdrop-filter: blur(10px); border-top: 1px solid rgba(255, 255, 255, 0.1);">
        <div class="container">
            <div class="row">
                <div class="col-md-6">
                    <h5>E-Shop</h5>
                    <p>Quality products at affordable prices</p>
                </div>
                <div class="col-md-6 text-end">
                    <p>&copy; 2026 E-Shop. All rights reserved.</p>
                </div>
            </div>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>