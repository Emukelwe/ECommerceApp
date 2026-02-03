<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ecommerce.dao.CartDAO, com.ecommerce.model.CartItem, java.util.List" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("../auth/login.jsp");
        return;
    }
    
    int userId = (Integer) session.getAttribute("userId");
    CartDAO cartDAO = new CartDAO();
    int cartId = cartDAO.getOrCreateCart(userId);
    List<CartItem> cartItems = cartDAO.getCartItems(cartId);
    
    if (cartItems.isEmpty()) {
        response.sendRedirect("cart.jsp");
        return;
    }
    
    double subtotal = cartDAO.getCartTotal(cartId);
    double shipping = 10.00;
    double tax = subtotal * 0.08;
    double total = subtotal + shipping + tax;
%>
<!DOCTYPE html>
<html>
<head>
    <title>Checkout - E-Shop</title>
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
                <li class="breadcrumb-item"><a href="cart.jsp">Cart</a></li>
                <li class="breadcrumb-item active">Checkout</li>
            </ol>
        </nav>
        
        <h2 class="mb-4"><i class="fas fa-shopping-bag"></i> Checkout</h2>
        
        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <%= request.getAttribute("error") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>
        
        <form action="../order/place" method="post" id="checkoutForm">
            <div class="row">
                <div class="col-lg-8">
                    <div class="card mb-4">
                        <div class="card-header bg-white">
                            <h5 class="mb-0"><i class="fas fa-map-marker-alt"></i> Shipping Information</h5>
                        </div>
                        <div class="card-body">
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label for="fullName" class="form-label">Full Name *</label>
                                    <input type="text" class="form-control" id="fullName" 
                                           name="fullName" required>
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label for="phone" class="form-label">Phone Number *</label>
                                    <input type="tel" class="form-control" id="phone" 
                                           name="phone" required>
                                </div>
                                <div class="col-12 mb-3">
                                    <label for="address" class="form-label">Address *</label>
                                    <input type="text" class="form-control" id="address" 
                                           name="address" required>
                                </div>
                                <div class="col-md-4 mb-3">
                                    <label for="city" class="form-label">City *</label>
                                    <input type="text" class="form-control" id="city" 
                                           name="city" required>
                                </div>
                                <div class="col-md-4 mb-3">
                                    <label for="state" class="form-label">State *</label>
                                    <input type="text" class="form-control" id="state" 
                                           name="state" required>
                                </div>
                                <div class="col-md-4 mb-3">
                                    <label for="postalCode" class="form-label">Postal Code *</label>
                                    <input type="text" class="form-control" id="postalCode" 
                                           name="postalCode" required>
                                </div>
                                <div class="col-md-6 mb-3">
                                    <label for="country" class="form-label">Country *</label>
                                    <input type="text" class="form-control" id="country" 
                                           name="country" value="United States" required>
                                </div>
                            </div>
                        </div>
                    </div>
                    
                    <div class="card mb-4">
                        <div class="card-header bg-white">
                            <h5 class="mb-0"><i class="fas fa-credit-card"></i> Payment Method</h5>
                        </div>
                        <div class="card-body">
                            <div class="mb-3">
                                <div class="form-check">
                                    <input class="form-check-input" type="radio" 
                                           name="paymentMethod" id="creditCard" 
                                           value="Credit Card" checked>
                                    <label class="form-check-label" for="creditCard">
                                        <i class="fab fa-cc-visa"></i> Credit/Debit Card
                                    </label>
                                </div>
                            </div>
                            <div class="mb-3">
                                <div class="form-check">
                                    <input class="form-check-input" type="radio" 
                                           name="paymentMethod" id="paypal" 
                                           value="PayPal">
                                    <label class="form-check-label" for="paypal">
                                        <i class="fab fa-paypal"></i> PayPal
                                    </label>
                                </div>
                            </div>
                            <div class="mb-3">
                                <div class="form-check">
                                    <input class="form-check-input" type="radio" 
                                           name="paymentMethod" id="cod" 
                                           value="Cash on Delivery">
                                    <label class="form-check-label" for="cod">
                                        <i class="fas fa-money-bill-wave"></i> Cash on Delivery
                                    </label>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="col-lg-4">
                    <div class="card mb-4">
                        <div class="card-header bg-white">
                            <h5 class="mb-0"><i class="fas fa-receipt"></i> Order Summary</h5>
                        </div>
                        <div class="card-body">
                            <div class="mb-3">
                                <h6>Items (<%= cartItems.size() %>)</h6>
                                <div class="small" style="max-height: 200px; overflow-y: auto;">
                                    <% for (CartItem item : cartItems) { %>
                                    <div class="d-flex justify-content-between mb-2">
                                        <span><%= item.getProduct().getName() %> x <%= item.getQuantity() %></span>
                                        <span>$<%= String.format("%.2f", item.getSubtotal()) %></span>
                                    </div>
                                    <% } %>
                                </div>
                            </div>
                            
                            <div class="d-flex justify-content-between mb-2">
                                <span>Subtotal</span>
                                <span>$<%= String.format("%.2f", subtotal) %></span>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span>Shipping</span>
                                <span>$<%= String.format("%.2f", shipping) %></span>
                            </div>
                            <div class="d-flex justify-content-between mb-3">
                                <span>Tax (8%)</span>
                                <span>$<%= String.format("%.2f", tax) %></span>
                            </div>
                            <hr>
                            <div class="d-flex justify-content-between mb-4">
                                <h5>Total</h5>
                                <h5 class="text-primary">$<%= String.format("%.2f", total) %></h5>
                            </div>
                            
                            <div class="form-check mb-3">
                                <input class="form-check-input" type="checkbox" id="termsAgree" required>
                                <label class="form-check-label" for="termsAgree">
                                    I agree to the Terms & Conditions
                                </label>
                            </div>
                            
                            <button type="submit" class="btn btn-primary btn-lg w-100">
                                <i class="fas fa-lock"></i> Place Order
                            </button>
                            
                            <div class="text-center mt-3">
                                <small class="text-muted">
                                    <i class="fas fa-shield-alt"></i> 256-bit SSL secured checkout
                                </small>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </form>
    </div>
    
    <jsp:include page="../footer.jsp"/>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        document.getElementById('checkoutForm').addEventListener('submit', function(e) {
            const termsAgree = document.getElementById('termsAgree');
            if (!termsAgree.checked) {
                e.preventDefault();
                alert('Please agree to the Terms & Conditions');
                termsAgree.focus();
                return false;
            }
            
            // Show processing message
            const submitBtn = this.querySelector('button[type="submit"]');
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
        });
    </script>
</body>
</html>