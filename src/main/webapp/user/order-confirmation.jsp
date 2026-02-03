<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.OrderDAO, com.ecommerce.model.Order" %>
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
    
    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("MMM dd, yyyy");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Order Confirmation - E-Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>
    <jsp:include page="../header.jsp"/>
    
    <div class="container mt-5">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <div class="card text-center">
                    <div class="card-header bg-success text-white">
                        <h3 class="mb-0"><i class="fas fa-check-circle"></i> Order Confirmed!</h3>
                    </div>
                    <div class="card-body py-5">
                        <div class="mb-4">
                            <i class="fas fa-check-circle fa-5x text-success mb-3"></i>
                            <h2>Thank You for Your Order!</h2>
                            <p class="text-muted">Your order has been successfully placed and is being processed.</p>
                        </div>
                        
                        <div class="card mb-4">
                            <div class="card-body">
                                <h5>Order Details</h5>
                                <div class="row mt-3">
                                    <div class="col-md-6">
                                        <p><strong>Order ID:</strong> #<%= order.getOrderId() %></p>
                                        <p><strong>Order Date:</strong> <%= sdf.format(order.getOrderDate()) %></p>
                                    </div>
                                    <div class="col-md-6">
                                        <p><strong>Total Amount:</strong> $<%= String.format("%.2f", order.getTotalAmount()) %></p>
                                        <p><strong>Status:</strong> <span class="badge bg-success"><%= order.getOrderStatus() %></span></p>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="alert alert-info">
                            <h5><i class="fas fa-info-circle"></i> What's Next?</h5>
                            <p class="mb-0">
                                You will receive an email confirmation shortly. 
                                You can track your order status from your account dashboard.
                            </p>
                        </div>
                        
                        <div class="mt-4">
                            <a href="orders.jsp" class="btn btn-primary me-3">
                                <i class="fas fa-shopping-bag"></i> View My Orders
                            </a>
                            <a href="products.jsp" class="btn btn-outline-primary">
                                <i class="fas fa-shopping-cart"></i> Continue Shopping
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