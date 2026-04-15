<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.smartrent.util.DBConnection" %>
<%
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("role");
    if(user == null || !"admin".equals(role)){
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SmartRent - All Properties</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --sidebar-bg: #0f301b;
            --sidebar-active-bg: #1c4a2a;
            --sidebar-text: #8aa694;
            --sidebar-active-text: #ade8c4;
            --main-bg: #f5f8f6;
            --text-dark: #0f301b;
            --text-muted: #6b7280;
            --card-bg: #ffffff;
            --accent-green: #48bb78;
        }

        body { margin: 0; padding: 0; font-family: 'Inter', sans-serif; background-color: var(--main-bg); color: var(--text-dark); display: flex; min-height: 100vh; }

        /* ----- SIDEBAR ----- */
        .sidebar { width: 250px; background-color: var(--sidebar-bg); display: flex; flex-direction: column; padding: 1.5rem; color: white; flex-shrink: 0; position: fixed; height: 100vh; box-sizing: border-box; }
        .logo-area { display: flex; align-items: center; font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; gap: 12px; margin-bottom: 3rem; }
        .logo-area i { color: var(--sidebar-active-text); }
        .nav-item { display: flex; align-items: center; gap: 12px; padding: 12px 16px; text-decoration: none; color: var(--sidebar-text); font-weight: 500; border-radius: 8px; margin-bottom: 0.5rem; transition: all 0.2s ease; }
        .nav-item:hover, .nav-item.active { background-color: var(--sidebar-active-bg); color: var(--sidebar-active-text); }
        .switch-role { margin-top: auto; color: var(--sidebar-text); text-decoration: none; display: flex; align-items: center; gap: 12px; font-weight: 500; transition: color 0.2s; }
        .switch-role:hover { color: var(--sidebar-active-text); }

        /* ----- MAIN CONTENT ----- */
        .main-content { margin-left: 250px; flex-grow: 1; padding: 2rem 3rem; box-sizing: border-box; max-width: 1400px; }

        /* Header */
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem; }
        .header h1 { font-family: 'Playfair Display', serif; font-size: 2rem; margin: 0; }
        .user-actions { display: flex; align-items: center; gap: 1rem; }
        .role-pill { background-color: #e6f6ee; color: #276749; padding: 4px 12px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; }
        .avatar { width: 40px; height: 40px; background-color: var(--sidebar-bg); color: #fff; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; }

        /* Toolbar */
        .toolbar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem; gap: 1rem; }
        .search-bar { flex-grow: 1; position: relative; }
        .search-bar input { width: 100%; padding: 14px 16px 14px 42px; border-radius: 8px; border: 1px solid #e2e8f0; font-family: 'Inter', sans-serif; font-size: 0.95rem; color: var(--text-dark); box-sizing: border-box; box-shadow: 0 2px 4px rgba(0,0,0,0.02); }
        .search-bar input:focus { outline: none; border-color: var(--accent-green); }
        .search-bar i { position: absolute; left: 16px; top: 50%; transform: translateY(-50%); color: var(--text-muted); }
        .filter-select { padding: 14px 16px; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #fff; font-family: 'Inter', sans-serif; font-size: 0.95rem; color: var(--text-dark); min-width: 150px; cursor: pointer; box-shadow: 0 2px 4px rgba(0,0,0,0.02); }

        /* Properties Grid */
        .properties-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem; }
        .property-card { background-color: var(--card-bg); border-radius: 12px; overflow: hidden; box-shadow: 0 2px 4px rgba(0,0,0,0.02); border: 1px solid #f1f5f9; transition: transform 0.2s; }
        .property-card:hover { transform: translateY(-4px); box-shadow: 0 10px 15px rgba(0,0,0,0.05); }

        .prop-img { height: 160px; display: flex; align-items: center; justify-content: center; font-size: 3rem; color: #a7f3d0; background-color: #e6f6ee; }
        .prop-details { padding: 1.25rem; }
        
        .prop-title-row { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.5rem; }
        .prop-title { font-weight: 600; font-size: 1.05rem; margin: 0; }
        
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
        .action-btns { display: flex; gap: 1rem; color: var(--text-muted); }
        .action-btns i { cursor: pointer; transition: color 0.2s; }
        .action-btns .fa-rotate:hover { color: #3b82f6; }
        .action-btns .fa-trash-can:hover { color: #ef4444; }
    </style>
</head>
<body>

    <div class="sidebar">
        <div class="logo-area"><i class="fa-solid fa-house"></i> SmartRent</div>
        <a href="admin_dashboard.jsp" class="nav-item"><i class="fa-solid fa-border-all"></i> Overview</a>
        <a href="admin_all_properties.jsp" class="nav-item active"><i class="fa-regular fa-building"></i> All Properties</a>
        <a href="admin_users.jsp" class="nav-item"><i class="fa-solid fa-users"></i> Users</a>
        <a href="LogoutServlet" class="switch-role"><i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a>
    </div>

    <div class="main-content">
        
        <div class="header">
            <h1>All Properties</h1>
            <div class="user-actions"> 	
                <span class="role-pill">Admin</span>
                <div class="avatar"><%= user != null ? user.substring(0, 1).toUpperCase() : "A" %></div>
            </div>
        </div>

        <div class="toolbar">
            <div class="search-bar">
                <i class="fa-solid fa-search"></i>
                <input type="text" placeholder="Search properties in Surat...">
            </div>
            <select class="filter-select">
                <option value="all">All Status</option>
                <option value="available">Available</option>
                <option value="rented">Rented</option>
                <option value="pending">Pending</option>
            </select>
        </div>

        <div class="properties-grid">
            
            <% 
            // JAVA LOGIC: Connect to DB and fetch real properties
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            try {
                con = DBConnection.getConnection();
                // We order by ID descending to show newest properties first
                String sql = "SELECT * FROM property ORDER BY id DESC";
                ps = con.prepareStatement(sql);
                rs = ps.executeQuery();
                
                while(rs.next()) {
                    String title = rs.getString("title");
                    String address = rs.getString("address");
                    double price = rs.getDouble("rent_price");
                    String status = rs.getString("status");
                    
                    // Format price to drop decimals if whole number
                    String formattedPrice = String.format("%,.0f", price);
            %>
            
            <div class="property-card">
                <div class="prop-img">
                    <i class="<%= title.toLowerCase().contains("apartment") ? "fa-regular fa-building" : "fa-solid fa-house" %>"></i>
                </div>
                <div class="prop-details">
                    <div class="prop-title-row">
                        <h3 class="prop-title"><%= title %></h3>
                        <span class="status-pill pill-<%= status %>"><%= status %></span>
                    </div>
                    
                    <div class="prop-location">
                        <i class="fa-solid fa-location-dot"></i> <%= address %>
                    </div>
                    
                    <div class="prop-specs">
                        <span><i class="fa-solid fa-bed"></i> 2</span>
                        <span><i class="fa-solid fa-bath"></i> 2</span>
                        <span><i class="fa-solid fa-expand"></i> 1200 ft²</span>
                    </div>
                    
                    <div class="prop-footer">
                        <div class="prop-price">₹<%= formattedPrice %><span>/mo</span></div>
                        <div class="action-btns">
                            <i class="fa-solid fa-rotate" title="Refresh"></i>
                            <i class="fa-regular fa-trash-can" title="Delete Property"></i>
                        </div>
                    </div>
                </div>
            </div>
            
            <% 
                } // End while loop
            } catch (Exception e) {
                out.println("<p style='color:red;'>Error loading properties: " + e.getMessage() + "</p>");
                e.printStackTrace();
            } finally {
                if(rs != null) try { rs.close(); } catch(SQLException e) {}
                if(ps != null) try { ps.close(); } catch(SQLException e) {}
                if(con != null) try { con.close(); } catch(SQLException e) {}
            }
            %>

        </div>
    </div>

</body>
</html>