
<%
    // Simple session check without redirect loop
    if (session.getAttribute("user") == null) {
        // Store the current page to return to after login
        String currentPage = request.getRequestURI();
        if (request.getQueryString() != null) {
            currentPage += "?" + request.getQueryString();
        }
        session.setAttribute("redirectAfterLogin", currentPage);
        response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
        return;
    }
%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.CartDAO, com.ecommerce.dao.OrderDAO" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    int userId = (Integer) session.getAttribute("userId");
    CartDAO cartDAO = new CartDAO();
    int cartId = cartDAO.getOrCreateCart(userId);
    int cartItemCount = cartDAO.getCartItemCount(cartId);
    
    OrderDAO orderDAO = new OrderDAO();
    java.util.List<com.ecommerce.model.Order> orders = orderDAO.getOrdersByUser(userId);
    int orderCount = orders.size();
    
    // Calculate total spent
    double totalSpent = 0;
    for (com.ecommerce.model.Order order : orders) {
        totalSpent += order.getTotalAmount();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Dashboard - E-Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <jsp:include page="../header.jsp"/>
    
    <div class="container mt-5">
        <div class="row">
            <div class="col-md-3">
                <div class="card mb-4">
                    <div class="card-header bg-primary text-white">
                        <h5 class="mb-0"><i class="fas fa-user-circle"></i> My Account</h5>
                        <small class="text-light">Welcome, <%= session.getAttribute("username") %></small>
                    </div>
                    <div class="list-group list-group-flush">
                        <a href="home.jsp" class="list-group-item list-group-item-action active">
                            <i class="fas fa-tachometer-alt"></i> Dashboard
                        </a>
                        <a href="orders.jsp" class="list-group-item list-group-item-action">
                            <i class="fas fa-shopping-bag"></i> My Orders
                        </a>
                        <a href="cart.jsp" class="list-group-item list-group-item-action">
                            <i class="fas fa-shopping-cart"></i> Shopping Cart
                            <% if (cartItemCount > 0) { %>
                                <span class="badge bg-danger float-end"><%= cartItemCount %></span>
                            <% } %>
                        </a>
                        <a href="change-password.jsp" class="list-group-item list-group-item-action">
                            <i class="fas fa-key"></i> Change Password
                        </a>
                        <a href="../auth/logout" class="list-group-item list-group-item-action text-danger">
                            <i class="fas fa-sign-out-alt"></i> Logout
                        </a>
                    </div>
                </div>
                
                <!-- Quick Stats -->
                <div class="card">
                    <div class="card-body">
                        <h6>Account Info</h6>
                        <p class="mb-1"><strong>Member Since:</strong> 
                            <% 
                                // For demo, show current date
                                java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("MMM yyyy");
                                out.print(sdf.format(new java.util.Date()));
                            %>
                        </p>
                        <p class="mb-1"><strong>Role:</strong> 
                            <span class="badge <%= "ADMIN".equals(session.getAttribute("role")) ? "bg-danger" : "bg-info" %>">
                                <%= session.getAttribute("role") %>
                            </span>
                        </p>
                        <p class="mb-0"><strong>Email:</strong> 
                            <small class="text-muted"><%= ((com.ecommerce.model.User) session.getAttribute("user")).getEmail() %></small>
                        </p>
                    </div>
                </div>
            </div>
            
            <div class="col-md-9">
                <div class="card">
                    <div class="card-header bg-white">
                        <h4 class="mb-0">Dashboard Overview</h4>
                    </div>
                    <div class="card-body">
                        <!-- Stats Cards -->
                        <div class="row g-4 mb-4">
                            <div class="col-md-4">
                                <div class="card bg-primary text-white">
                                    <div class="card-body">
                                        <div class="d-flex justify-content-between">
                                            <div>
                                                <h6 class="card-title">Total Orders</h6>
                                                <h2 class="mb-0"><%= orderCount %></h2>
                                            </div>
                                            <i class="fas fa-shopping-bag fa-3x opacity-50"></i>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="col-md-4">
                                <div class="card bg-success text-white">
                                    <div class="card-body">
                                        <div class="d-flex justify-content-between">
                                            <div>
                                                <h6 class="card-title">Cart Items</h6>
                                                <h2 class="mb-0"><%= cartItemCount %></h2>
                                            </div>
                                            <i class="fas fa-shopping-cart fa-3x opacity-50"></i>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="col-md-4">
                                <div class="card bg-warning text-white">
                                    <div class="card-body">
                                        <div class="d-flex justify-content-between">
                                            <div>
                                                <h6 class="card-title">Total Spent</h6>
                                                <h2 class="mb-0">$<%= String.format("%.2f", totalSpent) %></h2>
                                            </div>
                                            <i class="fas fa-dollar-sign fa-3x opacity-50"></i>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <!-- Recent Orders -->
                        <div class="mb-4">
                            <h5>Recent Orders</h5>
                            <% if (orders.isEmpty()) { %>
                            <div class="alert alert-info">
                                <i class="fas fa-info-circle"></i> You haven't placed any orders yet.
                                <a href="products.jsp" class="alert-link">Start shopping now!</a>
                            </div>
                            <% } else { 
                                int displayCount = Math.min(orders.size(), 3);
                            %>
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead>
                                        <tr>
                                            <th>Order ID</th>
                                            <th>Date</th>
                                            <th>Total</th>
                                            <th>Status</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (int i = 0; i < displayCount; i++) { 
                                            com.ecommerce.model.Order order = orders.get(i);
                                            java.text.SimpleDateFormat dateFormat = new java.text.SimpleDateFormat("MMM dd, yyyy");
                                        %>
                                        <tr>
                                            <td>#<%= order.getOrderId() %></td>
                                            <td><%= dateFormat.format(order.getOrderDate()) %></td>
                                            <td>$<%= String.format("%.2f", order.getTotalAmount()) %></td>
                                            <td>
                                                <% 
                                                    String statusClass = "";
                                                    String statusText = order.getOrderStatus();
                                                    if (statusText.equals("PENDING")) {
                                                        statusClass = "bg-warning";
                                                    } else if (statusText.equals("PROCESSING")) {
                                                        statusClass = "bg-info";
                                                    } else if (statusText.equals("SHIPPED")) {
                                                        statusClass = "bg-primary";
                                                    } else if (statusText.equals("DELIVERED")) {
                                                        statusClass = "bg-success";
                                                    } else if (statusText.equals("CANCELLED")) {
                                                        statusClass = "bg-danger";
                                                    }
                                                %>
                                                <span class="badge <%= statusClass %>"><%= statusText %></span>
                                            </td>
                                            <td>
                                                <a href="order-details.jsp?orderId=<%= order.getOrderId() %>" 
                                                   class="btn btn-sm btn-outline-primary">
                                                    <i class="fas fa-eye"></i> View
                                                </a>
                                            </td>
                                        </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                            <% if (orders.size() > 3) { %>
                            <div class="text-end">
                                <a href="orders.jsp" class="btn btn-outline-primary btn-sm">
                                    View All Orders <i class="fas fa-arrow-right"></i>
                                </a>
                            </div>
                            <% } %>
                            <% } %>
                        </div>
                        
                        <!-- Quick Actions -->
                        <div class="row g-3">
                            <div class="col-md-4">
                                <div class="card text-center h-100">
                                    <div class="card-body">
                                        <i class="fas fa-shopping-bag fa-3x text-primary mb-3"></i>
                                        <h5>Shop Now</h5>
                                        <p class="text-muted">Browse our latest products</p>
                                        <a href="products.jsp" class="btn btn-primary w-100">
                                            <i class="fas fa-shopping-cart"></i> Browse Products
                                        </a>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="col-md-4">
                                <div class="card text-center h-100">
                                    <div class="card-body">
                                        <i class="fas fa-history fa-3x text-success mb-3"></i>
                                        <h5>Order History</h5>
                                        <p class="text-muted">View your past orders</p>
                                        <a href="orders.jsp" class="btn btn-success w-100">
                                            <i class="fas fa-list"></i> View Orders
                                        </a>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="col-md-4">
                                <div class="card text-center h-100">
                                    <div class="card-body">
                                        <i class="fas fa-key fa-3x text-warning mb-3"></i>
                                        <h5>Security</h5>
                                        <p class="text-muted">Update your password</p>
                                        <a href="change-password.jsp" class="btn btn-warning w-100">
                                            <i class="fas fa-lock"></i> Change Password
                                        </a>
                                    </div>
                                </div>
                            </div>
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