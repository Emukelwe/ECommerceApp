package com.ecommerce.controller;

import com.ecommerce.dao.UserDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/make-admin")
public class AdminUserController extends HttpServlet {
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String idParam = request.getParameter("userId");
        if (idParam == null) {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp");
            return;
        }

        try {
            int userId = Integer.parseInt(idParam);
            boolean ok = userDAO.updateUserRole(userId, "ADMIN");
            // Optionally you could set a flash message via session here
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp");
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/users.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}

