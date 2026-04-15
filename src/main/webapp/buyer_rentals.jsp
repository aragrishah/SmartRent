<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.smartrent.util.DBConnection" %>
<%
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("role");
    if(user == null || !"buyer".equals(role)){
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SmartRent - My Rentals</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --sidebar-bg: #0f301b; --sidebar-active-bg: #1c4a2a; --sidebar-text: #8aa694; --sidebar-active-text: #ade8c4;
            --main-bg: #f5f8f6; --text-dark: #0f301b; --text-muted: #6b7280; --card-bg: #ffffff;
            --color-avail: #10b981; --color-pending: #3b82f6; --color-confirmed: #f59e0b;
        }
        body { margin: 0; padding: 0; font-family: 'Inter', sans-serif; background-color: var(--main-bg); color: var(--text-dark); display: flex; min-height: 100vh; }

        .sidebar { width: 250px; background-color: var(--sidebar-bg); display: flex; flex-direction: column; padding: 1.5rem; color: white; flex-shrink: 0; position: fixed; height: 100vh; box-sizing: border-box; }
        .logo-area { display: flex; align-items: center; font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; gap: 12px; margin-bottom: 3rem; }
        .logo-area i { color: var(--sidebar-active-text); }
        .nav-item { display: flex; align-items: center; gap: 12px; padding: 12px 16px; text-decoration: none; color: var(--sidebar-text); font-weight: 500; border-radius: 8px; margin-bottom: 0.5rem; transition: 0.2s; }
        .nav-item:hover, .nav-item.active { background-color: var(--sidebar-active-bg); color: var(--sidebar-active-text); }
        .switch-role { margin-top: auto; color: var(--sidebar-text); text-decoration: none; display: flex; align-items: center; gap: 12px; font-weight: 500; transition: 0.2s; }
        .switch-role:hover { color: var(--sidebar-active-text); }

        .main-content { margin-left: 250px; flex-grow: 1; padding: 2rem 3rem; box-sizing: border-box; max-width: 1400px; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 2.5rem; }
        .header h1 { font-family: 'Playfair Display', serif; font-size: 2rem; margin: 0; }
        .user-actions { display: flex; align-items: center; gap: 1rem; }
        .role-pill { background-color: #e0f2fe; color: #0369a1; padding: 4px 12px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; }
        .avatar { width: 40px; height: 40px; background-color: var(--sidebar-bg); color: #fff; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; }

        .page-desc { color: var(--text-muted); margin-bottom: 2rem; font-size: 1.05rem; }

        /* Grid */
        .properties-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem; }
        .prop-card { background: var(--card-bg); border-radius: 12px; overflow: hidden; border: 1px solid #f1f5f9; box-shadow: 0 2px 4px rgba(0,0,0,0.02); }
        .prop-img { height: 160px; background: #e0f2fe; display: flex; align-items: center; justify-content: center; font-size: 3rem; color: #7dd3fc; }
        .prop-details { padding: 1.25rem; }
        
        .prop-header-row { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.5rem; }
        .prop-title { font-weight: 600; font-size: 1.05rem; margin: 0; color: var(--text-dark); }
        
        .status-pill { font-size: 0.75rem; padding: 4px 10px; border-radius: 12px; font-weight: 600; }
        .pill-Pending { background-color: #e0f2fe; color: #0284c7; }
        .pill-Confirmed { background-color: #fef3c7; color: #d97706; }
        
        .prop-location { color: var(--text-muted); font-size: 0.85rem; display: flex; align-items: center; gap: 6px; margin-bottom: 1rem; }
        .prop-specs { display: flex; flex-direction: column; gap: 8px; font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1.5rem; padding-top: 1rem; border-top: 1px dashed #e2e8f0; }
        .prop-specs strong { color: var(--text-dark); }
        
        .prop-footer { display: flex; justify-content: space-between; align-items: center; background: #f8fafc; padding: 1rem -1.25rem; margin: 0 -1.25rem -1.25rem -1.25rem; padding: 1rem 1.25rem; border-top: 1px solid #f1f5f9;}
        .prop-price { font-family: 'Playfair Display', serif; font-size: 1.25rem; font-weight: 700; color: var(--text-dark); }
        .prop-price span { font-family: 'Inter', sans-serif; font-size: 0.85rem; font-weight: 400; color: var(--text-muted); }
        
        .btn-view { background-color: #fff; color: var(--text-dark); border: 1px solid #e2e8f0; padding: 6px 12px; border-radius: 6px; cursor: pointer; font-weight: 600; font-family: 'Inter'; font-size: 0.85rem; transition: 0.2s; }
        .btn-view:hover { border-color: var(--sidebar-bg); color: var(--sidebar-bg); }
    </style>
</head>
<body>

    <div class="sidebar">
        <div class="logo-area"><i class="fa-solid fa-house"></i> SmartRent</div>
        <a href="buyer_dashboard.jsp" class="nav-item"><i class="fa-solid fa-border-all"></i> Overview</a>
        <a href="buyer_properties.jsp" class="nav-item"><i class="fa-solid fa-magnifying-glass"></i> Browse Properties</a>
        <a href="buyer_rentals.jsp" class="nav-item active"><i class="fa-solid fa-key"></i> My Rentals</a>
        <a href="LogoutServlet" class="switch-role"><i class="fa-solid fa-arrow-right-from-bracket"></i> Switch Role</a>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>My Rentals</h1>
            <div class="user-actions">
                <span class="role-pill">Tenant</span>
                <div class="avatar"><%= user != null ? user.substring(0, 1).toUpperCase() : "T" %></div>
            </div>
        </div>
        
        <p class="page-desc">Track the status of your current bookings and active leases in Surat.</p>

        <div class="properties-grid">
            <%
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                try {
                    con = DBConnection.getConnection();
                    
                    // The MAGIC SQL JOIN! We pull data from booking (b), property (p), and user (u)
                    String sql = "SELECT p.title, p.address, p.rent_price, b.booking_date, b.status as booking_status, b.id as bk_id " +
                                 "FROM booking b " +
                                 "JOIN property p ON b.property_id = p.id " +
                                 "JOIN user u ON b.tenant_id = u.id " +
                                 "WHERE u.name = ? " +
                                 "ORDER BY b.booking_date DESC";
                                 
                    ps = con.prepareStatement(sql);
                    ps.setString(1, user);
                    rs = ps.executeQuery();
                    
                    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
                    
                    while(rs.next()) {
                        String title = rs.getString("title");
                        String address = rs.getString("address");
                        String status = rs.getString("booking_status");
                        String price = String.format("%,.0f", rs.getDouble("rent_price"));
                        String bookingDate = rs.getTimestamp("booking_date") != null ? sdf.format(rs.getTimestamp("booking_date")) : "N/A";
                        int bookingId = rs.getInt("bk_id");
            %>
            <div class="prop-card">
                <div class="prop-img">
                    <i class="fa-solid fa-key"></i>
                </div>
                <div class="prop-details">
                    <div class="prop-header-row">
                        <h3 class="prop-title"><%= title %></h3>
                        <span class="status-pill pill-<%= status %>"><%= status %></span>
                    </div>
                    <div class="prop-location"><i class="fa-solid fa-location-dot"></i> <%= address %></div>
                    
                    <div class="prop-specs">
                        <span><strong>Booking ID:</strong> #BKG-<%= String.format("%04d", bookingId) %></span>
                        <span><strong>Date Booked:</strong> <%= bookingDate %></span>
                    </div>
                    
                    <div class="prop-footer">
                        <div class="prop-price">₹<%= price %><span>/mo</span></div>
                        <button class="btn-view">View Lease</button>
                    </div>
                </div>
            </div>
            <%
                    }
                } catch(Exception e) { 
                    out.println("<p style='color:red'>Error loading rentals: " + e.getMessage() + "</p>");
                    e.printStackTrace(); 
                } finally { 
                    if(rs!=null) try{rs.close();}catch(Exception e){}
                    if(ps!=null) try{ps.close();}catch(Exception e){}
                    if(con!=null) try{con.close();}catch(Exception e){} 
                }
            %>
        </div>
    </div>
</body>
</html>