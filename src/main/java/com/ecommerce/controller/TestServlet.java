package com.ecommerce.controller;

import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/test")
public class TestServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html>");
        out.println("<html>");
        out.println("<head><title>Test Servlet</title></head>");
        out.println("<body>");
        out.println("<h1>Test Servlet Working!</h1>");
        
        HttpSession session = request.getSession(false);
        out.println("<h3>Session Info:</h3>");
        out.println("<p>Session ID: " + (session != null ? session.getId() : "No session") + "</p>");
        out.println("<p>Is New Session: " + (session != null ? session.isNew() : "N/A") + "</p>");
        
        out.println("<h3>Request Info:</h3>");
        out.println("<p>Context Path: " + request.getContextPath() + "</p>");
        out.println("<p>Servlet Path: " + request.getServletPath() + "</p>");
        out.println("<p>Path Info: " + request.getPathInfo() + "</p>");
        out.println("<p>Request URI: " + request.getRequestURI() + "</p>");
        
        out.println("<h3>Test Links:</h3>");
        out.println("<ul>");
        out.println("<li><a href='" + request.getContextPath() + "/'>Home</a></li>");
        out.println("<li><a href='" + request.getContextPath() + "/login'>Login Page</a></li>");
        out.println("<li><a href='" + request.getContextPath() + "/register'>Register Page</a></li>");
        out.println("<li><a href='" + request.getContextPath() + "/user/products.jsp'>Products</a></li>");
        out.println("</ul>");
        
        out.println("</body>");
        out.println("</html>");
    }
}