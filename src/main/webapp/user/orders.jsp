<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.OrderDAO, com.ecommerce.model.Order, java.util.List" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    int userId = (Integer) session.getAttribute("userId");
    OrderDAO orderDAO = new OrderDAO();
    List<Order> orders = orderDAO.getOrdersByUser(userId);
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Orders - E-Shop</title>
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
                    </div>
                    <div class="list-group list-group-flush">
                        <a href="home.jsp" class="list-group-item list-group-item-action">
                            <i class="fas fa-tachometer-alt"></i> Dashboard
                        </a>
                        <a href="orders.jsp" class="list-group-item list-group-item-action active">
                            <i class="fas fa-shopping-bag"></i> My Orders
                        </a>
                        <a href="cart.jsp" class="list-group-item list-group-item-action">
                            <i class="fas fa-shopping-cart"></i> Shopping Cart
                        </a>
                        <a href="change-password.jsp" class="list-group-item list-group-item-action">
                            <i class="fas fa-key"></i> Change Password
                        </a>
                    </div>
                </div>
            </div>
            
            <div class="col-md-9">
                <div class="card">
                    <div class="card-header bg-white d-flex justify-content-between align-items-center">
                        <h4 class="mb-0"><i class="fas fa-shopping-bag"></i> My Orders</h4>
                        <a href="products.jsp" class="btn btn-primary btn-sm">
                            <i class="fas fa-shopping-bag"></i> Continue Shopping
                        </a>
                    </div>
                    <div class="card-body">
                        <% if (orders.isEmpty()) { %>
                        <div class="text-center py-5">
                            <i class="fas fa-shopping-bag fa-4x text-muted mb-3"></i>
                            <h4 class="text-muted">No orders yet</h4>
                            <p class="text-muted mb-4">Start shopping to see your orders here</p>
                            <a href="products.jsp" class="btn btn-primary btn-lg">
                                <i class="fas fa-shopping-bag"></i> Shop Now
                            </a>
                        </div>
                        <% } else { %>
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>Order ID</th>
                                        <th>Date</th>
                                        <th>Total</th>
                                        <th>Status</th>
                                        <th>Payment</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Order order : orders) { 
                                        java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("MMM dd, yyyy");
                                    %>
                                    <tr>
                                        <td>
                                            <strong>#<%= order.getOrderId() %></strong>
                                        </td>
                                        <td>
                                            <%= sdf.format(order.getOrderDate()) %>
                                        </td>
                                        <td>
                                            <strong>$<%= String.format("%.2f", order.getTotalAmount()) %></strong>
                                        </td>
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
                                            <% 
                                                String paymentClass = order.getPaymentStatus().equals("COMPLETED") ? "bg-success" : "bg-warning";
                                            %>
                                            <span class="badge <%= paymentClass %>"><%= order.getPaymentStatus() %></span>
                                        </td>
                                        <td>
                                            <a href="../order/view?orderId=<%= order.getOrderId() %>" 
                                               class="btn btn-sm btn-outline-primary">
                                                <i class="fas fa-eye"></i> View
                                            </a>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                        
                        <div class="row mt-4">
                            <div class="col-md-3">
                                <div class="card bg-primary text-white">
                                    <div class="card-body text-center">
                                        <h6>Total Orders</h6>
                                        <h3><%= orders.size() %></h3>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-3">
                                <div class="card bg-success text-white">
                                    <div class="card-body text-center">
                                        <h6>Total Spent</h6>
                                        <h3>
                                            <%
                                                double totalSpent = 0;
                                                for (Order order : orders) {
                                                    totalSpent += order.getTotalAmount();
                                                }
                                            %>
                                            $<%= String.format("%.2f", totalSpent) %>
                                        </h3>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <jsp:include page="../footer.jsp"/>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>