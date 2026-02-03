package com.ecommerce.service;

import com.ecommerce.model.Order;
import com.ecommerce.model.User;
import java.io.FileWriter;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;

public class EmailService {
    
    // Simulate sending email by writing to a log file
    private static final String LOG_FILE = "email_logs.txt";
    
    public static void sendOrderConfirmation(User user, Order order) {
        String subject = "Order Confirmation - Order #" + order.getOrderId();
        String content = generateOrderConfirmationEmail(user, order);
        
        logEmail(user.getEmail(), subject, content);
        System.out.println("Order confirmation email sent to: " + user.getEmail());
    }
    
    public static void sendShippingNotification(User user, Order order) {
        String subject = "Your Order #" + order.getOrderId() + " Has Shipped!";
        String content = generateShippingNotificationEmail(user, order);
        
        logEmail(user.getEmail(), subject, content);
        System.out.println("Shipping notification email sent to: " + user.getEmail());
    }
    
    public static void sendDeliveryNotification(User user, Order order) {
        String subject = "Your Order #" + order.getOrderId() + " Has Been Delivered!";
        String content = generateDeliveryNotificationEmail(user, order);
        
        logEmail(user.getEmail(), subject, content);
        System.out.println("Delivery notification email sent to: " + user.getEmail());
    }
    
    public static void sendPasswordResetEmail(User user, String resetToken) {
        String subject = "Password Reset Request - E-Shop";
        String content = generatePasswordResetEmail(user, resetToken);
        
        logEmail(user.getEmail(), subject, content);
        System.out.println("Password reset email sent to: " + user.getEmail());
    }
    
    public static void sendRegistrationEmail(User user) {
        String subject = "Welcome to E-Shop!";
        String content = generateWelcomeEmail(user);
        
        logEmail(user.getEmail(), subject, content);
        System.out.println("Welcome email sent to: " + user.getEmail());
    }
    
    private static void logEmail(String to, String subject, String content) {
        try (FileWriter writer = new FileWriter(LOG_FILE, true)) {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
            String timestamp = sdf.format(new Date());
            
            writer.write("=".repeat(60) + "\n");
            writer.write("Timestamp: " + timestamp + "\n");
            writer.write("To: " + to + "\n");
            writer.write("Subject: " + subject + "\n");
            writer.write("Content:\n" + content + "\n");
            writer.write("=".repeat(60) + "\n\n");
        } catch (IOException e) {
            System.err.println("Failed to write email log: " + e.getMessage());
        }
    }
    
    private static String generateOrderConfirmationEmail(User user, Order order) {
        SimpleDateFormat sdf = new SimpleDateFormat("MMMM dd, yyyy");
        
        StringBuilder email = new StringBuilder();
        email.append("Dear ").append(user.getUsername()).append(",\n\n");
        email.append("Thank you for your order! Your order has been received and is being processed.\n\n");
        email.append("Order Details:\n");
        email.append("Order ID: ").append(order.getOrderId()).append("\n");
        email.append("Order Date: ").append(sdf.format(order.getOrderDate())).append("\n");
        email.append("Total Amount: $").append(String.format("%.2f", order.getTotalAmount())).append("\n");
        email.append("Payment Method: ").append(order.getPaymentMethod()).append("\n");
        email.append("Order Status: ").append(order.getOrderStatus()).append("\n\n");
        email.append("Shipping Address:\n");
        email.append(order.getShippingAddress()).append("\n\n");
        email.append("You can track your order from your account dashboard.\n\n");
        email.append("Thank you for shopping with us!\n");
        email.append("E-Shop Team\n");
        
        return email.toString();
    }
    
    private static String generateShippingNotificationEmail(User user, Order order) {
        SimpleDateFormat sdf = new SimpleDateFormat("MMMM dd, yyyy");
        Date estimatedDelivery = new Date(System.currentTimeMillis() + 5L * 24 * 60 * 60 * 1000);
        
        StringBuilder email = new StringBuilder();
        email.append("Dear ").append(user.getUsername()).append(",\n\n");
        email.append("Great news! Your order has been shipped.\n\n");
        email.append("Order Details:\n");
        email.append("Order ID: ").append(order.getOrderId()).append("\n");
        email.append("Shipping Date: ").append(sdf.format(new Date())).append("\n");
        email.append("Estimated Delivery: ").append(sdf.format(estimatedDelivery)).append("\n\n");
        email.append("You can track your order from your account dashboard.\n\n");
        email.append("Thank you for shopping with us!\n");
        email.append("E-Shop Team\n");
        
        return email.toString();
    }
    
    private static String generateDeliveryNotificationEmail(User user, Order order) {
        StringBuilder email = new StringBuilder();
        email.append("Dear ").append(user.getUsername()).append(",\n\n");
        email.append("Your order has been successfully delivered!\n\n");
        email.append("Order Details:\n");
        email.append("Order ID: ").append(order.getOrderId()).append("\n");
        email.append("Delivery Date: ").append(new SimpleDateFormat("MMMM dd, yyyy").format(new Date())).append("\n\n");
        email.append("We hope you enjoy your purchase!\n");
        email.append("If you have any issues, please contact our support team.\n\n");
        email.append("Thank you for shopping with us!\n");
        email.append("E-Shop Team\n");
        
        return email.toString();
    }
    
    private static String generatePasswordResetEmail(User user, String resetToken) {
        StringBuilder email = new StringBuilder();
        email.append("Dear ").append(user.getUsername()).append(",\n\n");
        email.append("You requested to reset your password. Here is your reset token:\n\n");
        email.append("Reset Token: ").append(resetToken).append("\n\n");
        email.append("To reset your password, please use this token in the password reset page.\n");
        email.append("This token will expire in 1 hour.\n\n");
        email.append("If you didn't request this, please ignore this email.\n\n");
        email.append("Best regards,\n");
        email.append("E-Shop Security Team\n");
        
        return email.toString();
    }
    
    private static String generateWelcomeEmail(User user) {
        StringBuilder email = new StringBuilder();
        email.append("Dear ").append(user.getUsername()).append(",\n\n");
        email.append("Welcome to E-Shop! We're excited to have you as our new customer.\n\n");
        email.append("Your account has been successfully created.\n");
        email.append("You can now:\n");
        email.append("- Browse our products\n");
        email.append("- Add items to your cart\n");
        email.append("- Place orders\n");
        email.append("- Track your orders\n\n");
        email.append("Start shopping now: http://localhost:8080/ECommerceApp/\n\n");
        email.append("If you have any questions, feel free to contact our support team.\n\n");
        email.append("Happy shopping!\n");
        email.append("E-Shop Team\n");
        
        return email.toString();
    }
    
    // HTML version of emails (for future enhancement)
    public static String generateOrderConfirmationHTML(User user, Order order) {
        SimpleDateFormat sdf = new SimpleDateFormat("MMMM dd, yyyy");
        
        return "<!DOCTYPE html>" +
               "<html>" +
               "<head><style>" +
               "body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }" +
               ".container { max-width: 600px; margin: 0 auto; padding: 20px; }" +
               ".header { background: #4e73df; color: white; padding: 20px; text-align: center; }" +
               ".content { padding: 20px; background: #f8f9fc; }" +
               ".footer { padding: 20px; text-align: center; color: #6c757d; }" +
               ".order-details { width: 100%; border-collapse: collapse; margin: 20px 0; }" +
               ".order-details th, .order-details td { padding: 10px; border: 1px solid #ddd; }" +
               ".order-details th { background: #e9ecef; }" +
               "</style></head>" +
               "<body>" +
               "<div class='container'>" +
               "<div class='header'><h1>Order Confirmation</h1></div>" +
               "<div class='content'>" +
               "<p>Dear " + user.getUsername() + ",</p>" +
               "<p>Thank you for your order! Your order has been received and is being processed.</p>" +
               "<h3>Order Details:</h3>" +
               "<table class='order-details'>" +
               "<tr><th>Order ID:</th><td>" + order.getOrderId() + "</td></tr>" +
               "<tr><th>Order Date:</th><td>" + sdf.format(order.getOrderDate()) + "</td></tr>" +
               "<tr><th>Total Amount:</th><td>$" + String.format("%.2f", order.getTotalAmount()) + "</td></tr>" +
               "<tr><th>Payment Method:</th><td>" + order.getPaymentMethod() + "</td></tr>" +
               "<tr><th>Order Status:</th><td>" + order.getOrderStatus() + "</td></tr>" +
               "</table>" +
               "<p><strong>Shipping Address:</strong><br>" + 
               order.getShippingAddress().replace("\n", "<br>") + "</p>" +
               "<p>You can track your order from your account dashboard.</p>" +
               "<p>Thank you for shopping with us!</p>" +
               "</div>" +
               "<div class='footer'>" +
               "<p>E-Shop Team<br>" +
               "<a href='http://localhost:8080/ECommerceApp/'>Visit our store</a></p>" +
               "</div>" +
               "</div>" +
               "</body></html>";
    }
    
    // Test method
    public static void main(String[] args) {
        System.out.println("Testing Email Service...");
        
        // Create test user and order
        User testUser = new User();
        testUser.setUsername("Test User");
        testUser.setEmail("test@example.com");
        
        Order testOrder = new Order();
        testOrder.setOrderId(12345);
        testOrder.setOrderDate(new Date());
        testOrder.setTotalAmount(129.99);
        testOrder.setPaymentMethod("Credit Card");
        testOrder.setOrderStatus("PROCESSING");
        testOrder.setShippingAddress("John Doe\n123 Main St\nNew York, NY 10001");
        
        // Test email sending
        sendOrderConfirmation(testUser, testOrder);
        sendRegistrationEmail(testUser);
        
        System.out.println("Check email_logs.txt for email content.");
    }
}