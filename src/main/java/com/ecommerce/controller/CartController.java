package com.ecommerce.controller;

import com.ecommerce.dao.CartDAO;
import com.ecommerce.dao.ProductDAO;
import com.ecommerce.model.CartItem;
import com.ecommerce.model.Product;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/cart/*")
public class CartController extends HttpServlet {
    private CartDAO cartDAO;
    private ProductDAO productDAO;
    
    @Override
    public void init() throws ServletException {
        cartDAO = new CartDAO();
        productDAO = new ProductDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/auth/login.jsp");
            return;
        }
        
        int userId = (Integer) session.getAttribute("userId");
        String action = request.getPathInfo();
        
        if (action == null) {
            viewCart(request, response, userId);
        } else {
            switch (action) {
                case "/view":
                    viewCart(request, response, userId);
                    break;
                case "/remove":
                    removeFromCart(request, response, userId);
                    break;
                case "/clear":
                    clearCart(request, response, userId);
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
        
        int userId = (Integer) session.getAttribute("userId");
        String action = request.getPathInfo();
        
        if (action == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        
        switch (action) {
            case "/add":
                addToCart(request, response, userId);
                break;
            case "/update":
                updateCartItem(request, response, userId);
                break;
            case "/remove":
                removeFromCart(request, response, userId);
                break;
            case "/clear":
                clearCart(request, response, userId);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    private void viewCart(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws ServletException, IOException {
        
        int cartId = cartDAO.getOrCreateCart(userId);
        List<CartItem> cartItems = cartDAO.getCartItems(cartId);
        int itemCount = cartDAO.getCartItemCount(cartId);
        double subtotal = cartDAO.getCartTotal(cartId);
        double shipping = 10.00;
        double tax = subtotal * 0.08;
        double total = subtotal + shipping + tax;
        
        // Update session with cart count
        request.getSession().setAttribute("cartItemCount", itemCount);
        
        request.setAttribute("cartItems", cartItems);
        request.setAttribute("cartId", cartId);
        request.setAttribute("itemCount", itemCount);
        request.setAttribute("subtotal", subtotal);
        request.setAttribute("shipping", shipping);
        request.setAttribute("tax", tax);
        request.setAttribute("total", total);
        
        request.getRequestDispatcher("/user/cart.jsp").forward(request, response);
    }
    
    private void addToCart(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws IOException, ServletException {
        
        try {
            int productId = Integer.parseInt(request.getParameter("productId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            
            // Validate quantity
            if (quantity < 1) {
                quantity = 1;
            }
            
            // Check product stock
            Product product = productDAO.getProductById(productId);
            if (product == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            if (product.getStock() < quantity) {
                request.setAttribute("error", "Not enough stock available");
                viewCart(request, response, userId);
                return;
            }
            
            int cartId = cartDAO.getOrCreateCart(userId);
            
            if (cartDAO.addToCart(cartId, productId, quantity)) {
                // Update cart count in session
                int itemCount = cartDAO.getCartItemCount(cartId);
                request.getSession().setAttribute("cartItemCount", itemCount);
                
                response.sendRedirect(request.getContextPath() + "/cart");
            } else {
                request.setAttribute("error", "Failed to add item to cart");
                viewCart(request, response, userId);
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void updateCartItem(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws IOException, ServletException {
        
        try {
            int cartItemId = Integer.parseInt(request.getParameter("cartItemId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            
            if (quantity < 1) {
                // Remove item if quantity is 0 or less
                cartDAO.removeFromCart(cartItemId);
            } else {
                // Check stock before updating
                CartItem cartItem = getCartItemById(cartItemId);
                if (cartItem != null) {
                    Product product = cartItem.getProduct();
                    if (product.getStock() < quantity) {
                        request.setAttribute("error", "Not enough stock available");
                        viewCart(request, response, userId);
                        return;
                    }
                }
                
                cartDAO.updateCartItem(cartItemId, quantity);
            }
            
            // Update cart count in session
            int cartId = cartDAO.getOrCreateCart(userId);
            int itemCount = cartDAO.getCartItemCount(cartId);
            request.getSession().setAttribute("cartItemCount", itemCount);
            
            response.sendRedirect(request.getContextPath() + "/cart");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void removeFromCart(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws IOException, ServletException {
        
        try {
            int cartItemId = Integer.parseInt(request.getParameter("cartItemId"));
            
            if (cartDAO.removeFromCart(cartItemId)) {
                // Update cart count in session
                int cartId = cartDAO.getOrCreateCart(userId);
                int itemCount = cartDAO.getCartItemCount(cartId);
                request.getSession().setAttribute("cartItemCount", itemCount);
                
                response.sendRedirect(request.getContextPath() + "/cart");
            } else {
                request.setAttribute("error", "Failed to remove item from cart");
                viewCart(request, response, userId);
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void clearCart(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws IOException {
        
        int cartId = cartDAO.getOrCreateCart(userId);
        
        if (cartDAO.clearCart(cartId)) {
            // Update cart count in session
            request.getSession().setAttribute("cartItemCount", 0);
            
            response.sendRedirect(request.getContextPath() + "/cart");
        } else {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
    
    private CartItem getCartItemById(int cartItemId) {
        // This is a simplified version - in real app, you'd have a method in CartDAO
        return null;
    }
}