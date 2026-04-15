<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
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
    <title>SmartRent - Browse Properties</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --sidebar-bg: #0f301b; --sidebar-active-bg: #1c4a2a; --sidebar-text: #8aa694; --sidebar-active-text: #ade8c4;
            --main-bg: #f5f8f6; --text-dark: #0f301b; --text-muted: #6b7280; --card-bg: #ffffff;
            --color-avail: #10b981;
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

        /* Toolbar */
        .toolbar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem; gap: 1rem; }
        .search-bar { flex-grow: 1; position: relative; }
        .search-bar input { width: 100%; padding: 14px 16px 14px 42px; border-radius: 8px; border: 1px solid #e2e8f0; font-family: 'Inter', sans-serif; font-size: 0.95rem; color: var(--text-dark); box-sizing: border-box; }
        .search-bar input:focus { outline: none; border-color: var(--sidebar-bg); }
        .search-bar i { position: absolute; left: 16px; top: 50%; transform: translateY(-50%); color: var(--text-muted); }
        .filter-select { padding: 14px 16px; border-radius: 8px; border: 1px solid #e2e8f0; background-color: #fff; font-family: 'Inter', sans-serif; font-size: 0.95rem; color: var(--text-dark); min-width: 120px; cursor: pointer; }

        /* Grid */
        .properties-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem; }
        .prop-card { background: var(--card-bg); border-radius: 12px; overflow: hidden; border: 1px solid #f1f5f9; box-shadow: 0 2px 4px rgba(0,0,0,0.02); }
        .prop-img { height: 160px; background: #e6f6ee; display: flex; align-items: center; justify-content: center; font-size: 3rem; color: #a7f3d0; }
        .prop-details { padding: 1.25rem; }
        
        .prop-header-row { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 0.5rem; }
        .prop-title { font-weight: 600; font-size: 1.05rem; margin: 0; color: var(--text-dark); }
        .status-pill { font-size: 0.75rem; padding: 4px 10px; border-radius: 12px; font-weight: 600; background-color: #dcfce7; color: #15803d; }
        
        .prop-location { color: var(--text-muted); font-size: 0.85rem; display: flex; align-items: center; gap: 6px; margin-bottom: 1rem; }
        .prop-specs { display: flex; gap: 1rem; font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1.5rem; }
        .prop-specs span { display: flex; align-items: center; gap: 4px; }
        
        .prop-footer { display: flex; justify-content: space-between; align-items: center; }
        .prop-price { font-family: 'Playfair Display', serif; font-size: 1.25rem; font-weight: 700; color: var(--text-dark); }
        .prop-price span { font-family: 'Inter', sans-serif; font-size: 0.85rem; font-weight: 400; color: var(--text-muted); }
        
        .actions-right { display: flex; align-items: center; gap: 1rem; }
        .btn-rent { background-color: var(--sidebar-bg); color: white; border: none; padding: 8px 16px; border-radius: 6px; cursor: pointer; font-weight: 600; font-family: 'Inter'; transition: 0.2s; }
        .btn-rent:hover { background-color: var(--sidebar-active-bg); }
        .fa-heart { color: #cbd5e1; cursor: pointer; font-size: 1.1rem; transition: 0.2s; }
        .fa-heart:hover { color: #ef4444; }
    </style>
</head>
<body>

    <div class="sidebar">
        <div class="logo-area"><i class="fa-solid fa-house"></i> SmartRent</div>
        <a href="buyer_dashboard.jsp" class="nav-item"><i class="fa-solid fa-border-all"></i> Overview</a>
        <a href="buyer_properties.jsp" class="nav-item active"><i class="fa-solid fa-magnifying-glass"></i> Browse Properties</a>
        <a href="#" class="nav-item"><i class="fa-regular fa-heart"></i> Favorites</a>
        <a href="LogoutServlet" class="switch-role"><i class="fa-solid fa-arrow-right-from-bracket"></i> Log Out</a>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>Browse Properties</h1>
            <div class="user-actions">
                <span class="role-pill">Tenant</span>
                <div class="avatar"><%= user != null ? user.substring(0, 1).toUpperCase() : "T" %></div>
            </div>
        </div>

        <div class="toolbar">
            <div class="search-bar">
                <i class="fa-solid fa-search"></i>
                <input type="text" placeholder="Search by name or location...">
            </div>
            <select class="filter-select"><option value="all">All Types</option></select>
            <select class="filter-select"><option value="sort">Sort</option></select>
        </div>
        
        <div class="properties-grid">
            <%
                Connection con = null;
                try {
                    con = DBConnection.getConnection();
                    Statement stmt = con.createStatement();
                    // Buyers only see Available properties!
                    ResultSet rs = stmt.executeQuery("SELECT * FROM property WHERE status = 'Available'");
                    
                    while(rs.next()) {
                        String title = rs.getString("title");
                        String address = rs.getString("address");
                        String price = String.format("%,.0f", rs.getDouble("rent_price"));
                        int propId = rs.getInt("id"); 
            %>
            <div class="prop-card">
                <div class="prop-img">
                    <i class="<%= title.toLowerCase().contains("apartment") ? "fa-regular fa-building" : "fa-solid fa-house" %>"></i>
                </div>
                <div class="prop-details">
                    <div class="prop-header-row">
                        <h3 class="prop-title"><%= title %></h3>
                        <span class="status-pill">Available</span>
                    </div>
                    <div class="prop-location"><i class="fa-solid fa-location-dot"></i> <%= address %></div>
                    <div class="prop-specs">
                        <span><i class="fa-solid fa-bed"></i> 2</span>
                        <span><i class="fa-solid fa-bath"></i> 1</span>
                        <span><i class="fa-solid fa-expand"></i> 950 ft²</span>
                    </div>
                    <div class="prop-footer">
                        <div class="prop-price">₹<%= price %><span>/mo</span></div>
                        <div class="actions-right">
                            <i class="fa-regular fa-heart"></i>
                            <div class="actions-right">
							    <i class="fa-regular fa-heart"></i>
							    <form action="RentPropertyServlet" method="post" style="margin: 0;">
							        <input type="hidden" name="propertyId" value="<%= propId %>">
							        <button type="submit" class="btn-rent">Rent</button>
							    </form>
							</div>
                        </div>
                    </div>
                </div>
            </div>
            <%
                    }
                } catch(Exception e) { e.printStackTrace(); } 
                finally { if(con!=null) try{con.close();}catch(Exception e){} }
            %>
        </div>
    </div>
</body>
</html>