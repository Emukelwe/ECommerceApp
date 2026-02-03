package com.ecommerce.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebFilter("/*")
public class AuthFilter implements Filter {
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Initialization if needed
    }
    
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        String path = httpRequest.getServletPath();
        String contextPath = httpRequest.getContextPath();
        
        // List of paths that don't require authentication
        String[] publicPaths = {
            "/auth/login.jsp",
            "/auth/register.jsp",
            "/login",
            "/register",
            "/logout",
            "/index.jsp",
            "/",
            "/css/",
            "/js/",
            "/images/",
            "/uploads/",
            "/search",
            "/products/",
            "/products",
            "/error/"
        };
        
        // Check if the path is public
        boolean isPublicPath = false;
        for (String publicPath : publicPaths) {
            if (path.startsWith(publicPath) || path.equals(publicPath)) {
                isPublicPath = true;
                break;
            }
        }
        
        // Allow static resources (CSS, JS, images, etc.)
        if (path.contains(".")) {
            String extension = path.substring(path.lastIndexOf("."));
            if (extension.matches("\\.(css|js|jpg|jpeg|png|gif|ico|svg|woff|woff2|ttf|eot)$")) {
                isPublicPath = true;
            }
        }
        
        // If it's a public path, allow access
        if (isPublicPath) {
            chain.doFilter(request, response);
            return;
        }
        
        // Check authentication for protected paths
        HttpSession session = httpRequest.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            // Redirect to login servlet, not login.jsp directly to avoid loops
            httpResponse.sendRedirect(contextPath + "/login");
            return;
        }
        
        chain.doFilter(request, response);
    }
    
    @Override
    public void destroy() {
        // Cleanup if needed
    }
}
