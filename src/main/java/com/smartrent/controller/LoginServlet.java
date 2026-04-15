package com.smartrent.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.smartrent.util.DBConnection;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, 
                          HttpServletResponse response)
            throws ServletException, IOException {

        String demoLogin = request.getParameter("demoLogin");
        
        if ("true".equals(demoLogin)) {
            String role = request.getParameter("role");
            HttpSession session = request.getSession();
            session.setAttribute("user", "Demo User");
            session.setAttribute("role", role);
            
            if ("admin".equals(role)) {
                response.sendRedirect("admin_dashboard.jsp");
            } else if ("seller".equals(role)) {
                response.sendRedirect("seller_dashboard.jsp");
            } else {
                response.sendRedirect("buyer_dashboard.jsp");
            }
            return;
        }

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try {
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                    "SELECT * FROM user WHERE email=? AND password=?");
            ps.setString(1, email);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                HttpSession session = request.getSession();
                session.setAttribute("user", rs.getString("name"));
                String dbRole = rs.getString("role");
                session.setAttribute("role", dbRole);
                
                if ("admin".equals(dbRole)) {
                    response.sendRedirect("admin_dashboard.jsp");
                } else if ("seller".equals(dbRole)) {
                    response.sendRedirect("seller_dashboard.jsp");
                } else {
                    response.sendRedirect("buyer_dashboard.jsp");
                }
            } else {
                // FIXED: Redirect back to login if credentials fail
                response.sendRedirect("login.jsp?error=invalid");
            }

        } catch (Exception e) {
            e.printStackTrace();
            // FIXED: Redirect back to login if the database connection crashes
            response.sendRedirect("login.jsp?error=db_error");
        }
    }
}