<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.OrderDAO, com.ecommerce.model.Order, com.ecommerce.model.OrderItem" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    String orderIdStr = request.getParameter("orderId");
    if (orderIdStr == null) {
        response.sendRedirect("orders.jsp");
        return;
    }
    
    OrderDAO orderDAO = new OrderDAO();
    Order order = orderDAO.getOrderById(Integer.parseInt(orderIdStr));
    
    if (order == null) {
        response.sendRedirect("orders.jsp");
        return;
    }
    
    // Check if user owns this order
    int userId = (Integer) session.getAttribute("userId");
    if (order.getUserId() != userId && !"ADMIN".equals(session.getAttribute("role"))) {
        response.sendError(HttpServletResponse.SC_FORBIDDEN);
        return;
    }
    
    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm:ss");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Order Details - E-Shop</title>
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
                <li class="breadcrumb-item"><a href="orders.jsp">My Orders</a></li>
                <li class="breadcrumb-item active">Order #<%= order.getOrderId() %></li>
            </ol>
        </nav>
        
        <div class="card">
            <div class="card-header bg-white d-flex justify-content-between align-items-center">
                <h4 class="mb-0">Order #<%= order.getOrderId() %></h4>
                <div>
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
                    <span class="badge <%= statusClass %>" style="font-size: 1rem;"><%= statusText %></span>
                </div>
            </div>
            <div class="card-body">
                <div class="row">
                    <div class="col-md-6">
                        <h5>Order Information</h5>
                        <table class="table table-bordered">
                            <tr>
                                <th>Order ID:</th>
                                <td>#<%= order.getOrderId() %></td>
                            </tr>
                            <tr>
                                <th>Order Date:</th>
                                <td><%= sdf.format(order.getOrderDate()) %></td>
                            </tr>
                            <tr>
                                <th>Payment Method:</th>
                                <td><%= order.getPaymentMethod() %></td>
                            </tr>
                            <tr>
                                <th>Payment Status:</th>
                                <td><span class="badge <%= order.getPaymentStatus().equals("COMPLETED") ? "bg-success" : "bg-warning" %>">
                                    <%= order.getPaymentStatus() %>
                                </span></td>
                            </tr>
                        </table>
                    </div>
                    
                    <div class="col-md-6">
                        <h5>Shipping Information</h5>
                        <div class="card">
                            <div class="card-body">
                                <pre style="white-space: pre-wrap; font-family: inherit; margin: 0;"><%= order.getShippingAddress() %></pre>
                            </div>
                        </div>
                    </div>
                </div>
                
                <h5 class="mt-4">Order Items</h5>
                <div class="table-responsive">
                    <table class="table table-hover">
                        <thead>
                            <tr>
                                <th>Product</th>
                                <th>Price</th>
                                <th>Quantity</th>
                                <th>Subtotal</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (OrderItem item : order.getOrderItems()) { %>
                            <tr>
                                <td><%= item.getProductName() %></td>
                                <td>$<%= String.format("%.2f", item.getProductPrice()) %></td>
                                <td><%= item.getQuantity() %></td>
                                <td>$<%= String.format("%.2f", item.getSubtotal()) %></td>
                            </tr>
                            <% } %>
                        </tbody>
                        <tfoot>
                            <tr>
                                <th colspan="3" class="text-end">Subtotal:</th>
                                <td>$<%= String.format("%.2f", order.getTotalAmount() / 1.08) %></td>
                            </tr>
                            <tr>
                                <th colspan="3" class="text-end">Tax (8%):</th>
                                <td>$<%= String.format("%.2f", order.getTotalAmount() / 1.08 * 0.08) %></td>
                            </tr>
                            <tr>
                                <th colspan="3" class="text-end">Shipping:</th>
                                <td>$10.00</td>
                            </tr>
                            <tr>
                                <th colspan="3" class="text-end">Total:</th>
                                <td class="fw-bold text-primary">$<%= String.format("%.2f", order.getTotalAmount()) %></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
                
                <div class="mt-3">
                    <a href="orders.jsp" class="btn btn-outline-secondary">
                        <i class="fas fa-arrow-left"></i> Back to Orders
                    </a>
                </div>
            </div>
        </div>
    </div>
    
    <jsp:include page="../footer.jsp"/>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>