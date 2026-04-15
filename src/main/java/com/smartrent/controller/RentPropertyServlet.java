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

@WebServlet("/RentPropertyServlet")
public class RentPropertyServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String tenantName = (String) session.getAttribute("user");
        String propertyIdStr = request.getParameter("propertyId");

        // Security check
        if (tenantName == null || propertyIdStr == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int propertyId = Integer.parseInt(propertyIdStr);

        try {
            Connection con = DBConnection.getConnection();

            // 1. Insert a new record into the booking table
            // We use a subquery to find the tenant_id based on the session username
            String insertBooking = "INSERT INTO booking (property_id, tenant_id, booking_date) " +
                                   "VALUES (?, (SELECT id FROM user WHERE name = ?), CURRENT_DATE)";
            PreparedStatement ps1 = con.prepareStatement(insertBooking);
            ps1.setInt(1, propertyId);
            ps1.setString(2, tenantName);
            ps1.executeUpdate();

            // 2. Update the property status so it is no longer 'Available'
            String updateProperty = "UPDATE property SET status = 'Pending' WHERE id = ?";
            PreparedStatement ps2 = con.prepareStatement(updateProperty);
            ps2.setInt(1, propertyId);
            ps2.executeUpdate();

            // Redirect back to the dashboard so they can see the updated Market Insights
            response.sendRedirect("buyer_dashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error processing your booking.");
        }
    }
}