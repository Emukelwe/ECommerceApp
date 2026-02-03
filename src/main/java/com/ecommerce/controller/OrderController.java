package com.ecommerce.controller;

import com.ecommerce.dao.CartDAO;
import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.CartItem;
import com.ecommerce.model.Order;
import com.ecommerce.model.OrderItem;
import com.ecommerce.model.User;
import com.ecommerce.service.EmailService;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/order/*")
public class OrderController extends HttpServlet {
    private OrderDAO orderDAO;
    private CartDAO cartDAO;
    
    @Override
    public void init() throws ServletException {
        orderDAO = new OrderDAO();
        cartDAO = new CartDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        String action = request.getPathInfo();
        
        if (action == null) {
            listOrders(request, response);
        } else {
            switch (action) {
                case "/list":
                    listOrders(request, response);
                    break;
                case "/checkout":
                    showCheckout(request, response);
                    break;
                case "/view":
                    viewOrder(request, response);
                    break;
                case "/confirm":
                    showConfirmation(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        String action = request.getPathInfo();
        
        if (action == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        
        switch (action) {
            case "/place":
                placeOrder(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    private void listOrders(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int userId = (Integer) request.getSession().getAttribute("userId");
        List<Order> orders = orderDAO.getOrdersByUser(userId);
        
        request.setAttribute("orders", orders);
        request.getRequestDispatcher("/user/orders.jsp").forward(request, response);
    }
    
    private void showCheckout(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int userId = (Integer) request.getSession().getAttribute("userId");
        int cartId = cartDAO.getOrCreateCart(userId);
        
        List<CartItem> cartItems = cartDAO.getCartItems(cartId);
        
        if (cartItems.isEmpty()) {
            request.setAttribute("error", "Your cart is empty!");
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }
        
        double subtotal = cartDAO.getCartTotal(cartId);
        double shipping = 10.00;
        double tax = subtotal * 0.08;
        double total = subtotal + shipping + tax;
        
        request.setAttribute("cartItems", cartItems);
        request.setAttribute("subtotal", subtotal);
        request.setAttribute("shipping", shipping);
        request.setAttribute("tax", tax);
        request.setAttribute("total", total);
        
        request.getRequestDispatcher("/user/checkout.jsp").forward(request, response);
    }
    
    private void placeOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        int userId = (Integer) session.getAttribute("userId");
        int cartId = cartDAO.getOrCreateCart(userId);
        
        List<CartItem> cartItems = cartDAO.getCartItems(cartId);
        
        if (cartItems.isEmpty()) {
            request.setAttribute("error", "Your cart is empty!");
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }
        
        try {
            // Get form data
            String fullName = request.getParameter("fullName");
            String address = request.getParameter("address");
            String city = request.getParameter("city");
            String state = request.getParameter("state");
            String postalCode = request.getParameter("postalCode");
            String country = request.getParameter("country");
            String phone = request.getParameter("phone");
            String paymentMethod = request.getParameter("paymentMethod");
            
            // Validate required fields
            if (fullName == null || fullName.trim().isEmpty() ||
                address == null || address.trim().isEmpty()) {
                request.setAttribute("error", "Please fill in all required fields");
                showCheckout(request, response);
                return;
            }
            
            // Build shipping address
            StringBuilder shippingAddress = new StringBuilder();
            shippingAddress.append(fullName).append("\n");
            shippingAddress.append(address).append("\n");
            shippingAddress.append(city).append(", ").append(state).append(" ").append(postalCode).append("\n");
            shippingAddress.append(country).append("\n");
            shippingAddress.append("Phone: ").append(phone);
            
            // Calculate totals
            double subtotal = cartDAO.getCartTotal(cartId);
            double shipping = 10.00;
            double tax = subtotal * 0.08;
            double total = subtotal + shipping + tax;
            
            // Create order
            Order order = new Order();
            order.setUserId(userId);
            order.setTotalAmount(total);
            order.setShippingAddress(shippingAddress.toString());
            order.setPaymentMethod(paymentMethod);
            order.setPaymentStatus("PENDING");
            order.setOrderStatus("PROCESSING");
            
            // Create order items from cart items
            List<OrderItem> orderItems = new ArrayList<>();
            for (CartItem cartItem : cartItems) {
                OrderItem orderItem = new OrderItem(
                    0, // Will be set later
                    cartItem.getProduct().getProductId(),
                    cartItem.getProduct().getName(),
                    cartItem.getProduct().getPrice(),
                    cartItem.getQuantity()
                );
                orderItems.add(orderItem);
            }
            order.setOrderItems(orderItems);
            
            // Save order
            int orderId = orderDAO.createOrder(order);
            
            if (orderId > 0) {
                // Send order confirmation email
                try {
                    User user = (User) session.getAttribute("user");
                    Order savedOrder = orderDAO.getOrderById(orderId);
                    EmailService.sendOrderConfirmation(user, savedOrder);
                } catch (Exception e) {
                    System.err.println("Failed to send email: " + e.getMessage());
                    // Continue even if email fails
                }
                
                // Clear cart after successful order
                cartDAO.clearCart(cartId);
                session.setAttribute("cartItemCount", 0);
                
                // Redirect to confirmation page
                response.sendRedirect(request.getContextPath() + "/order/confirm?orderId=" + orderId);
            } else {
                request.setAttribute("error", "Failed to place order. Please try again.");
                showCheckout(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "An error occurred: " + e.getMessage());
            showCheckout(request, response);
        }
    }
    
    private void viewOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            HttpSession session = request.getSession(false);
            int userId = (Integer) session.getAttribute("userId");
            String role = (String) session.getAttribute("role");
            
            Order order = orderDAO.getOrderById(orderId);
            
            if (order != null) {
                // Check if user is authorized to view this order
                if (order.getUserId() == userId || "ADMIN".equals(role)) {
                    request.setAttribute("order", order);
                    request.getRequestDispatcher("/user/order-details.jsp").forward(request, response);
                } else {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN);
                }
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void showConfirmation(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            HttpSession session = request.getSession(false);
            int userId = (Integer) session.getAttribute("userId");
            
            Order order = orderDAO.getOrderById(orderId);
            
            if (order != null && order.getUserId() == userId) {
                request.setAttribute("order", order);
                request.getRequestDispatcher("/user/order-confirmation.jsp").forward(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}