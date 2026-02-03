package com.ecommerce.controller;

import com.ecommerce.dao.UserDAO;
import com.ecommerce.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet({"/login", "/register", "/logout"})
public class AuthServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
        System.out.println("✅ AuthServlet initialized at: /login, /register, /logout");
    }

    /* =========================
       GET REQUESTS
       ========================= */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();
        System.out.println("🔍 GET Request to: " + path);

        switch (path) {
            case "/login":
                request.getRequestDispatcher("/auth/login.jsp").forward(request, response);
                break;

            case "/register":
                request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
                break;

            case "/logout":
                HttpSession session = request.getSession(false);
                if (session != null) {
                    session.invalidate();
                    System.out.println("✅ User logged out");
                }
                response.sendRedirect(request.getContextPath() + "/login");
                break;
                
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    /* =========================
       POST REQUESTS
       ========================= */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();
        System.out.println("🔍 POST Request to: " + path);

        switch (path) {
            case "/login":
                login(request, response);
                break;

            case "/register":
                register(request, response);
                break;
                
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    /* =========================
       LOGIN
       ========================= */
    private void login(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        System.out.println("🔐 Login attempt - Username: " + username);

        User user = userDAO.loginUser(username, password);

        if (user != null) {
            System.out.println("✅ Login successful for user: " + username);
            
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getUserId());
            session.setAttribute("role", user.getRole());
            session.setAttribute("username", user.getUsername());

            String redirectPath = "ADMIN".equals(user.getRole())
                    ? request.getContextPath() + "/admin/dashboard.jsp"
                    : request.getContextPath() + "/";
                    
            System.out.println("Redirecting to: " + redirectPath);
            response.sendRedirect(redirectPath);
            
        } else {
            System.out.println("❌ Login failed for user: " + username);
            request.setAttribute("error", "Invalid username or password");
            request.getRequestDispatcher("/auth/login.jsp").forward(request, response);
        }
    }

    /* =========================
       REGISTER
       ========================= */
    private void register(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirmPassword");
        
        System.out.println("📝 Registration attempt:");
        System.out.println("  Username: " + username);
        System.out.println("  Email: " + email);

        // Validation
        if (username == null || username.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
                
            request.setAttribute("error", "All fields are required");
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirm)) {
            System.out.println("❌ Passwords don't match");
            request.setAttribute("error", "Passwords do not match");
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            return;
        }

        if (userDAO.userExists(username, email)) {
            System.out.println("❌ User already exists");
            request.setAttribute("error", "Username or email already exists");
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            return;
        }

        User user = new User(username, email, password, "USER");

        if (userDAO.registerUser(user)) {
            System.out.println("✅ Registration successful for: " + username);
            request.setAttribute("success", "Registration successful! Please login.");
            request.getRequestDispatcher("/auth/login.jsp").forward(request, response);
        } else {
            System.out.println("❌ Registration failed for: " + username);
            request.setAttribute("error", "Registration failed. Please try again.");
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
        }
    }
}