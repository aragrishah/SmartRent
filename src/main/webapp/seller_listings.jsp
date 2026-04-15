<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.smartrent.util.DBConnection" %>
<%
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("role");
    if(user == null || !"seller".equals(role)){
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SmartRent - My Listings</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --sidebar-bg: #0f301b; --sidebar-active-bg: #1c4a2a; --sidebar-text: #8aa694; --sidebar-active-text: #ade8c4;
            --main-bg: #f5f8f6; --text-dark: #0f301b; --text-muted: #6b7280; --card-bg: #ffffff;
        }
        body { margin: 0; padding: 0; font-family: 'Inter', sans-serif; background-color: var(--main-bg); color: var(--text-dark); display: flex; min-height: 100vh; }

        /* Sidebar & Header (Same as Dashboard) */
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
        .role-pill { background-color: #fef3c7; color: #b45309; padding: 4px 12px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; }
        .avatar { width: 40px; height: 40px; background-color: var(--sidebar-bg); color: #fff; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; }

        /* Listings Setup */
        .listing-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem; color: var(--text-muted); font-size: 0.95rem; }
        .btn-add { background-color: var(--sidebar-bg); color: white; border: none; padding: 10px 16px; border-radius: 8px; cursor: pointer; font-family: 'Inter', sans-serif; font-weight: 500; text-decoration: none; display: inline-flex; align-items: center; gap: 8px; transition: 0.2s; }
        .btn-add:hover { background-color: var(--sidebar-active-bg); }

        .properties-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem; }
        .prop-card { background: var(--card-bg); border-radius: 12px; overflow: hidden; border: 1px solid #f1f5f9; box-shadow: 0 2px 4px rgba(0,0,0,0.02); }
        .prop-img { height: 160px; background: #e6f6ee; display: flex; align-items: center; justify-content: center; font-size: 3rem; color: #a7f3d0; }
        .prop-details { padding: 1.25rem; }
        .prop-header-row { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.5rem; }
        .prop-title { font-weight: 600; font-size: 1.05rem; margin: 0; color: var(--text-dark); }
        
        .status-pill { font-size: 0.75rem; padding: 4px 10px; border-radius: 12px; font-weight: 600; }
        .pill-Available { background-color: #dcfce7; color: #15803d; }
        .pill-Pending { background-color: #e0f2fe; color: #0284c7; }
        .pill-Rented { background-color: #ffedd5; color: #c2410c; }
        
        .prop-location { color: var(--text-muted); font-size: 0.85rem; display: flex; align-items: center; gap: 6px; margin-bottom: 1rem; }
        .prop-specs { display: flex; gap: 1rem; font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1.5rem; }
        .prop-specs span { display: flex; align-items: center; gap: 4px; }
        
        .prop-footer { display: flex; justify-content: space-between; align-items: center; }
        .prop-price { font-family: 'Playfair Display', serif; font-size: 1.25rem; font-weight: 700; color: var(--text-dark); }
        .prop-price span { font-family: 'Inter', sans-serif; font-size: 0.85rem; font-weight: 400; color: var(--text-muted); }
    </style>
</head>
<body>

    <div class="sidebar">
        <div class="logo-area"><i class="fa-solid fa-house"></i> SmartRent</div>
        <a href="seller_dashboard.jsp" class="nav-item"><i class="fa-solid fa-border-all"></i> Overview</a>
        <a href="seller_listings.jsp" class="nav-item active"><i class="fa-regular fa-building"></i> My Listings</a>
        <a href="addProperty.jsp" class="nav-item"><i class="fa-solid fa-plus-circle"></i> Add Property</a>
        <a href="LogoutServlet" class="switch-role"><i class="fa-solid fa-arrow-right-from-bracket"></i> Switch Role</a>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>My Listings</h1>
            <div class="user-actions">
                <span class="role-pill">Landlord</span>
                <div class="avatar"><%= user != null ? user.substring(0, 1).toUpperCase() : "L" %></div>
            </div>
        </div>

        <div class="listing-header">
            <span>Active Portfolio</span>
            <a href="addProperty.jsp" class="btn-add"><i class="fa-solid fa-plus"></i> Add Property</a>
        </div>
        
        <div class="properties-grid">
            <%
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                try {
                    con = DBConnection.getConnection();
                    String sql = "SELECT * FROM property WHERE seller_id = (SELECT id FROM user WHERE name = ?)";
                    ps = con.prepareStatement(sql);
                    ps.setString(1, user);
                    rs = ps.executeQuery();
                    
                    while(rs.next()) {
                        String title = rs.getString("title");
                        String address = rs.getString("address");
                        String status = rs.getString("status");
                        String price = String.format("%,.0f", rs.getDouble("rent_price"));
            %>
            <div class="prop-card">
                <div class="prop-img">
                    <i class="<%= title.toLowerCase().contains("apartment") ? "fa-regular fa-building" : "fa-solid fa-house" %>"></i>
                </div>
                <div class="prop-details">
                    <div class="prop-header-row">
                        <h3 class="prop-title"><%= title %></h3>
                        <span class="status-pill pill-<%= status %>"><%= status %></span>
                    </div>
                    <div class="prop-location"><i class="fa-solid fa-location-dot"></i> <%= address %></div>
                    <div class="prop-specs">
                        <span><i class="fa-solid fa-bed"></i> 2</span>
                        <span><i class="fa-solid fa-bath"></i> 1</span>
                        <span><i class="fa-solid fa-expand"></i> 950 ft²</span>
                    </div>
                    <div class="prop-footer">
                        <div class="prop-price">₹<%= price %><span>/mo</span></div>
                        <div style="color:var(--text-muted); cursor:pointer;"><i class="fa-solid fa-rotate"></i> &nbsp; <i class="fa-regular fa-trash-can" style="color:#ef4444;"></i></div>
                    </div>
                </div>
            </div>
            <%
                    }
                } catch(Exception e) { e.printStackTrace(); } 
                finally {
                    if(rs!=null) try{rs.close();}catch(Exception e){}
                    if(ps!=null) try{ps.close();}catch(Exception e){}
                    if(con!=null) try{con.close();}catch(Exception e){}
                }
            %>
        </div>
    </div>
</body>
</html>