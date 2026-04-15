package com.smartrent.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.smartrent.util.DBConnection;

// Make sure this annotation exactly matches the form action in signup.jsp
@WebServlet("/SignupServlet")
public class SignupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role"); 

        try {
            Connection con = DBConnection.getConnection();

            String sql = "INSERT INTO user (name, email, password, role) VALUES (?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);
            ps.setString(4, role);

            int rowsAffected = ps.executeUpdate();

            if (rowsAffected > 0) {
                // SUCCESS! Automatically log the user in by creating a session
                HttpSession session = request.getSession();
                session.setAttribute("user", name);
                session.setAttribute("role", role);
                
                // Redirect straight to their specific dashboard
                if ("admin".equals(role)) {
                    response.sendRedirect("admin_dashboard.jsp");
                } else if ("seller".equals(role)) {
                    response.sendRedirect("seller_dashboard.jsp");
                } else {
                    response.sendRedirect("buyer_dashboard.jsp");
                }
            } else {
                response.sendRedirect("signup.jsp?error=failed");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("signup.jsp?error=db_error");
        }
    }
}