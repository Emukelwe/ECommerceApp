package com.ecommerce.controller;

import com.ecommerce.dao.ProductDAO;
import com.ecommerce.model.Product;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/search")
public class SearchController extends HttpServlet {
    private ProductDAO productDAO;
    
    @Override
    public void init() throws ServletException {
        productDAO = new ProductDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String query = request.getParameter("q");
        String category = request.getParameter("category");
        String minPriceStr = request.getParameter("minPrice");
        String maxPriceStr = request.getParameter("maxPrice");
        String sortBy = request.getParameter("sortBy");
        
        // Parse price filters
        Double minPrice = null;
        Double maxPrice = null;
        
        if (minPriceStr != null && !minPriceStr.trim().isEmpty()) {
            try {
                minPrice = Double.parseDouble(minPriceStr);
            } catch (NumberFormatException e) {
                // Ignore invalid price
            }
        }
        
        if (maxPriceStr != null && !maxPriceStr.trim().isEmpty()) {
            try {
                maxPrice = Double.parseDouble(maxPriceStr);
            } catch (NumberFormatException e) {
                // Ignore invalid price
            }
        }
        
        // Search products
        List<Product> products = productDAO.searchProducts(query, category, minPrice, maxPrice);
        
        // Apply sorting
        if (sortBy != null && !sortBy.isEmpty()) {
            switch (sortBy) {
                case "price_low":
                    products.sort((p1, p2) -> Double.compare(p1.getPrice(), p2.getPrice()));
                    break;
                case "price_high":
                    products.sort((p1, p2) -> Double.compare(p2.getPrice(), p1.getPrice()));
                    break;
                case "name_asc":
                    products.sort((p1, p2) -> p1.getName().compareToIgnoreCase(p2.getName()));
                    break;
                case "name_desc":
                    products.sort((p1, p2) -> p2.getName().compareToIgnoreCase(p1.getName()));
                    break;
                case "newest":
                    // Assuming newer products have higher IDs
                    products.sort((p1, p2) -> Integer.compare(p2.getProductId(), p1.getProductId()));
                    break;
            }
        }
        
        // Get all categories for filter
        List<Product> allProducts = productDAO.getAllProducts();
        Set<String> categories = new HashSet<>();
        for (Product product : allProducts) {
            categories.add(product.getCategory());
        }
        
        // Set request attributes
        request.setAttribute("products", products);
        request.setAttribute("categories", new ArrayList<>(categories));
        request.setAttribute("searchQuery", query);
        request.setAttribute("selectedCategory", category);
        request.setAttribute("minPrice", minPriceStr);
        request.setAttribute("maxPrice", maxPriceStr);
        request.setAttribute("sortBy", sortBy);
        request.setAttribute("resultCount", products.size());
        
        // Forward to search results page
        request.getRequestDispatcher("/user/search-results.jsp").forward(request, response);
    }
}