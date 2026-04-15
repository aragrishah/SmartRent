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

@WebServlet("/AddPropertyServlet")
public class AddPropertyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Get the current logged-in seller
        HttpSession session = request.getSession();
        String sellerName = (String) session.getAttribute("user");
        
        // Security check
        if(sellerName == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 2. Grab all the data from the form
        String title = request.getParameter("title");
        String address = request.getParameter("location"); // Mapped to the 'Location' field
        String description = request.getParameter("description");
        
        // Convert the string price from the form into a Double for the database
        String priceStr = request.getParameter("price");
        double rentPrice = 0.0;
        if(priceStr != null && !priceStr.trim().isEmpty()) {
            try { rentPrice = Double.parseDouble(priceStr); } catch(Exception e) {}
        }

        try {
            Connection con = DBConnection.getConnection();

            // 3. Insert into the database
            // Note: We use a subquery to find the seller_id based on their session name
            String sql = "INSERT INTO property (seller_id, title, description, address, rent_price, status) " +
                         "VALUES ((SELECT id FROM user WHERE name = ?), ?, ?, ?, ?, 'Available')";
            
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, sellerName);
            ps.setString(2, title);
            ps.setString(3, description);
            ps.setString(4, address);
            ps.setDouble(5, rentPrice);

            int rowsAffected = ps.executeUpdate();

            // 4. Redirect based on success or failure
            if (rowsAffected > 0) {
                // SUCCESS! Redirect straight to the My Listings page
                response.sendRedirect("seller_listings.jsp");
            } else {
                response.sendRedirect("addProperty.jsp?error=failed");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("addProperty.jsp?error=db_error");
        }
    }
}