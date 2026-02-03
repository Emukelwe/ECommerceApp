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
    int itemCount = cartDAO.getCartItemCount(cartId);
    double subtotal = cartDAO.getCartTotal(cartId);
    double shipping = 10.00;
    double tax = subtotal * 0.08;
    double total = subtotal + shipping + tax;
    
    session.setAttribute("cartItemCount", itemCount);
%>
<!DOCTYPE html>
<html>
<head>
    <title>Shopping Cart - E-Shop</title>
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
                <li class="breadcrumb-item active">Shopping Cart</li>
            </ol>
        </nav>
        
        <h2 class="mb-4"><i class="fas fa-shopping-cart"></i> Shopping Cart</h2>
        
        <% if (cartItems.isEmpty()) { %>
        <div class="card text-center py-5">
            <div class="card-body">
                <i class="fas fa-shopping-cart fa-4x text-muted mb-3"></i>
                <h4 class="text-muted">Your cart is empty</h4>
                <p class="text-muted mb-4">Add some products to your cart to see them here</p>
                <a href="<%= request.getContextPath() %>/user/products.jsp" class="btn btn-primary btn-lg">
                    <i class="fas fa-shopping-bag"></i> Continue Shopping
                </a>
            </div>
        </div>
        <% } else { %>
        <div class="row">
            <div class="col-lg-8">
                <div class="card mb-4">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">Cart Items (<%= itemCount %>)</h5>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th width="120">Product</th>
                                        <th>Details</th>
                                        <th width="150">Price</th>
                                        <th width="150">Quantity</th>
                                        <th width="150">Subtotal</th>
                                        <th width="100">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (CartItem item : cartItems) { %>
                                    <tr>
                                        <td>
                                            <img src="../images/<%= item.getProduct().getImage() %>" 
                                                 alt="<%= item.getProduct().getName() %>" 
                                                 class="img-fluid rounded" 
                                                 style="width: 80px; height: 80px; object-fit: cover;">
                                        </td>
                                        <td>
                                            <h6 class="mb-1"><%= item.getProduct().getName() %></h6>
                                            <p class="text-muted small mb-0"><%= item.getProduct().getDescription() %></p>
                                            <span class="badge bg-info"><%= item.getProduct().getCategory() %></span>
                                        </td>
                                        <td>
                                            <h6 class="mb-0">$<%= String.format("%.2f", item.getProduct().getPrice()) %></h6>
                                        </td>
                                        <td>
                                            <form action="../cart/update" method="post" class="d-flex align-items-center">
                                                <input type="hidden" name="cartItemId" value="<%= item.getCartItemId() %>">
                                                <div class="input-group input-group-sm" style="width: 120px;">
                                                    <button class="btn btn-outline-secondary" type="button" 
                                                            onclick="changeQuantity(<%= item.getCartItemId() %>, -1)">-</button>
                                                    <input type="number" class="form-control text-center" 
                                                           id="quantity<%= item.getCartItemId() %>"
                                                           value="<%= item.getQuantity() %>" min="1" 
                                                           max="<%= item.getProduct().getStock() %>">
                                                    <button class="btn btn-outline-secondary" type="button" 
                                                            onclick="changeQuantity(<%= item.getCartItemId() %>, 1)">+</button>
                                                </div>
                                            </form>
                                            <small class="text-muted">Stock: <%= item.getProduct().getStock() %></small>
                                        </td>
                                        <td>
                                            <h6 class="mb-0 text-primary">$<%= String.format("%.2f", item.getSubtotal()) %></h6>
                                        </td>
                                        <td>
                                            <!-- Use context path so it works whether app is ROOT or /ECommerceApp -->
                                            <a href="<%= request.getContextPath() %>/cart/remove?cartItemId=<%= item.getCartItemId() %>" 
                                               class="btn btn-outline-danger btn-sm" 
                                               onclick="return confirm('Remove this item from cart?')">
                                                <i class="fas fa-trash"></i>
                                            </a>
                                        </td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                    <div class="card-footer bg-white">
                        <!-- Use context path so it works whether app is ROOT or /ECommerceApp -->
                        <a href="<%= request.getContextPath() %>/cart/clear" 
                           class="btn btn-outline-danger"
                           onclick="return confirm('Clear all items from cart?')">
                            <i class="fas fa-trash"></i> Clear Cart
                        </a>
                        <a href="<%= request.getContextPath() %>/user/products.jsp" 
                           class="btn btn-outline-primary float-end">
                            <i class="fas fa-shopping-bag"></i> Continue Shopping
                        </a>
                    </div>
                </div>
            </div>
            
            <div class="col-lg-4">
                <div class="card">
                    <div class="card-header bg-white">
                        <h5 class="mb-0">Order Summary</h5>
                    </div>
                    <div class="card-body">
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
                        
                        <a href="../order/checkout" 
                           class="btn btn-primary btn-lg w-100 mb-3">
                            <i class="fas fa-shopping-bag"></i> Proceed to Checkout
                        </a>
                        
                        <div class="text-center">
                            <small class="text-muted">
                                <i class="fas fa-lock"></i> Secure checkout
                            </small>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <% } %>
    </div>
    
    <jsp:include page="../footer.jsp"/>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function changeQuantity(cartItemId, change) {
            const input = document.getElementById('quantity' + cartItemId);
            let newValue = parseInt(input.value) + change;
            if (newValue < 1) newValue = 1;
            if (newValue > parseInt(input.max)) newValue = parseInt(input.max);
            input.value = newValue;
            
            // Submit form
            const form = document.createElement('form');
            form.method = 'post';
            form.action = '../cart/update';
            
            const cartItemIdInput = document.createElement('input');
            cartItemIdInput.type = 'hidden';
            cartItemIdInput.name = 'cartItemId';
            cartItemIdInput.value = cartItemId;
            
            const quantityInput = document.createElement('input');
            quantityInput.type = 'hidden';
            quantityInput.name = 'quantity';
            quantityInput.value = newValue;
            
            form.appendChild(cartItemIdInput);
            form.appendChild(quantityInput);
            document.body.appendChild(form);
            form.submit();
        }
        
        // Auto-submit when quantity input changes
        document.querySelectorAll('input[type="number"]').forEach(input => {
            input.addEventListener('change', function() {
                const cartItemId = this.id.replace('quantity', '');
                const form = document.createElement('form');
                form.method = 'post';
                form.action = '../cart/update';
                
                const cartItemIdInput = document.createElement('input');
                cartItemIdInput.type = 'hidden';
                cartItemIdInput.name = 'cartItemId';
                cartItemIdInput.value = cartItemId;
                
                const quantityInput = document.createElement('input');
                quantityInput.type = 'hidden';
                quantityInput.name = 'quantity';
                quantityInput.value = this.value;
                
                form.appendChild(cartItemIdInput);
                form.appendChild(quantityInput);
                document.body.appendChild(form);
                form.submit();
            });
        });
    </script>
</body>
</html>