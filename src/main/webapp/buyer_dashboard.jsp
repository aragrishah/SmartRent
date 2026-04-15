<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.smartrent.util.DBConnection" %>
<%
            // JAVA LOGIC: Calculate Market Insights AND Personal Data
            int availableCount = 0, myRentalsCount = 0;
            double avgRent = 0, minRent = 0, maxRent = 0;
            
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            try {
                con = DBConnection.getConnection();
                
                // 1. Get GLOBAL Market Insights (All available properties in Surat)
                String sql = "SELECT COUNT(*) as count, AVG(rent_price) as avg_price, MIN(rent_price) as min_price, MAX(rent_price) as max_price FROM property WHERE status = 'Available'";
                ps = con.prepareStatement(sql);
                rs = ps.executeQuery();
                
                if(rs.next()) {
                    availableCount = rs.getInt("count");
                    avgRent = rs.getDouble("avg_price");
                    minRent = rs.getDouble("min_price");
                    maxRent = rs.getDouble("max_price");
                }
                
                // 2. Get PERSONAL Data (Only bookings belonging to this specific user)
                String personalSql = "SELECT COUNT(*) FROM booking WHERE tenant_id = (SELECT id FROM user WHERE name = ?)";
                PreparedStatement psPersonal = con.prepareStatement(personalSql);
                psPersonal.setString(1, user);
                ResultSet rsPersonal = psPersonal.executeQuery();
                
                if(rsPersonal.next()) {
                    myRentalsCount = rsPersonal.getInt(1);
                }
                
                String fmtAvg = String.format("%,.0f", avgRent);
                String fmtMin = String.format("%,.0f", minRent);
                String fmtMax = String.format("%,.0f", maxRent);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SmartRent - Tenant Dashboard</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --sidebar-bg: #0f301b; --sidebar-active-bg: #1c4a2a; --sidebar-text: #8aa694; --sidebar-active-text: #ade8c4;
            --main-bg: #f5f8f6; --text-dark: #0f301b; --text-muted: #6b7280; --card-bg: #ffffff;
            --color-avail: #10b981; --color-fav: #ef4444; --color-rent: #3b82f6; --color-orange: #f59e0b;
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

        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 2.5rem; }
        .header h1 { font-family: 'Playfair Display', serif; font-size: 2rem; margin: 0; }
        .user-actions { display: flex; align-items: center; gap: 1rem; }
        .role-pill { background-color: #e0f2fe; color: #0369a1; padding: 4px 12px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; }
        .avatar { width: 40px; height: 40px; background-color: var(--sidebar-bg); color: #fff; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; }

        /* Top KPI Grid */
        .kpi-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 1.5rem; margin-bottom: 2rem; }
        .kpi-card { background: var(--card-bg); padding: 1.5rem; border-radius: 12px; box-shadow: 0 2px 4px rgba(0,0,0,0.02); border: 1px solid #f1f5f9; }
        .kpi-header { display: flex; align-items: center; gap: 10px; color: var(--text-muted); font-size: 0.9rem; margin-bottom: 1rem; font-weight: 500; }
        .icon-box { width: 32px; height: 32px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 1rem; }
        
        .ib-green { background: #dcfce7; color: var(--color-avail); }
        .ib-red { background: #fee2e2; color: var(--color-fav); }
        .ib-blue { background: #dbeafe; color: var(--color-rent); }
        .ib-orange { background: #fef3c7; color: var(--color-orange); }
        .ib-gray { background: #f1f5f9; color: #64748b; }
        
        .kpi-value { font-family: 'Playfair Display', serif; font-size: 1.8rem; margin: 0; color: var(--text-dark); font-weight: 700;}
        .kpi-range { font-size: 1.4rem; }

        /* Split Dashboards */
        .split-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem; margin-bottom: 3rem; }
        .metrics-card { background: var(--card-bg); padding: 1.5rem 2rem; border-radius: 12px; box-shadow: 0 2px 4px rgba(0,0,0,0.02); border: 1px solid #f1f5f9; }
        .mc-title { font-size: 1rem; font-weight: 600; margin: 0 0 1.5rem 0; display: flex; align-items: center; gap: 8px; color: var(--text-dark); }
        .mc-title .fa-magnifying-glass { color: var(--color-avail); }
        .mc-title .fa-heart { color: var(--color-fav); }
        
        .metric-row { display: flex; justify-content: space-between; padding: 14px 0; border-bottom: 1px solid #f1f5f9; font-size: 0.95rem; }
        .metric-row:last-child { border-bottom: none; }
        .metric-row span { color: var(--text-muted); }
        .metric-row strong { color: var(--text-dark); font-weight: 600; }
        .sub-text { font-size: 0.8rem; color: var(--text-muted); margin-top: 4px; display: block; }

        /* Properties Grid */
        .section-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem; }
        .section-title { font-family: 'Playfair Display', serif; font-size: 1.5rem; margin: 0; }
        .btn-add { background-color: var(--color-avail); color: white; border: none; padding: 10px 16px; border-radius: 8px; cursor: pointer; font-family: 'Inter', sans-serif; font-weight: 500; text-decoration: none; display: inline-flex; align-items: center; gap: 8px; transition: 0.2s; }
        .btn-add:hover { background-color: #059669; }

        .properties-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem; }
        .prop-card { background: var(--card-bg); border-radius: 12px; overflow: hidden; border: 1px solid #f1f5f9; box-shadow: 0 2px 4px rgba(0,0,0,0.02); }
        .prop-img { height: 160px; background: #e6f6ee; display: flex; align-items: center; justify-content: center; font-size: 3rem; color: #a7f3d0; }
        .prop-details { padding: 1.25rem; }
        .prop-title { font-weight: 600; font-size: 1.05rem; margin: 0 0 0.5rem 0; color: var(--text-dark); }
        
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
	    <a href="buyer_dashboard.jsp" class="nav-item"><i class="fa-solid fa-border-all"></i> Overview</a>
	    <a href="buyer_properties.jsp" class="nav-item"><i class="fa-solid fa-magnifying-glass"></i> Browse Properties</a>
	    <a href="buyer_rentals.jsp" class="nav-item"><i class="fa-solid fa-key"></i> My Rentals</a>
	    <a href="LogoutServlet" class="switch-role"><i class="fa-solid fa-arrow-right-from-bracket"></i> Log Out</a>
	</div>

    <div class="main-content">
        <div class="header">
            <h1>Overview</h1>
            <div class="user-actions">
                <span class="role-pill">Tenant</span>
                <div class="avatar"><%= user != null ? user.substring(0, 1).toUpperCase() : "T" %></div>
            </div>
        </div>

        <%
            // JAVA LOGIC: Calculate Market Insights for Surat properties dynamically
            int availableCount = 0;
            double avgRent = 0, minRent = 0, maxRent = 0;
            
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            try {
                con = DBConnection.getConnection();
                
                // Get aggregate data for Available properties
                String sql = "SELECT COUNT(*) as count, AVG(rent_price) as avg_price, MIN(rent_price) as min_price, MAX(rent_price) as max_price FROM property WHERE status = 'Available'";
                ps = con.prepareStatement(sql);
                rs = ps.executeQuery();
                
                if(rs.next()) {
                    availableCount = rs.getInt("count");
                    avgRent = rs.getDouble("avg_price");
                    minRent = rs.getDouble("min_price");
                    maxRent = rs.getDouble("max_price");
                }
                
                String fmtAvg = String.format("%,.0f", avgRent);
                String fmtMin = String.format("%,.0f", minRent);
                String fmtMax = String.format("%,.0f", maxRent);
        %>

        <div class="kpi-grid">
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-blue"><i class="fa-solid fa-key"></i></div> My Rentals</div>
                <div class="kpi-value"><%= myRentalsCount %></div> 
            </div>
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-red"><i class="fa-regular fa-heart"></i></div> Favorites</div>
                <div class="kpi-value">2</div> </div>
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-blue"><i class="fa-solid fa-key"></i></div> My Rentals</div>
                <div class="kpi-value">2</div> </div>
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-orange"><i class="fa-solid fa-dollar-sign"></i></div> Avg. Rent</div>
                <div class="kpi-value">₹<%= fmtAvg %></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-gray"><i class="fa-solid fa-percent"></i></div> Price Range</div>
                <div class="kpi-value kpi-range">₹<%= fmtMin %> -<br>₹<%= fmtMax %></div>
            </div>
        </div>

        <div class="split-grid">
            <div class="metrics-card">
                <h3 class="mc-title"><i class="fa-solid fa-magnifying-glass"></i> Market Insights</h3>
                <div class="metric-row"><span>Average Rent</span><strong>₹<%= fmtAvg %>/mo</strong></div>
                <div class="metric-row"><span>Lowest Rent</span><strong>₹<%= fmtMin %>/mo</strong></div>
                <div class="metric-row"><span>Highest Rent</span><strong>₹<%= fmtMax %>/mo</strong></div>
                <div class="metric-row"><span>Avg Bedrooms</span><strong>2</strong></div>
            </div>
            
            <div class="metrics-card">
                <h3 class="mc-title"><i class="fa-regular fa-heart"></i> Rental Status</h3>
                <div class="metric-row" style="flex-direction: column;">
                    <div style="display:flex; justify-content: space-between;"><span>Saved Properties</span><strong>2</strong></div>
                    <span class="sub-text">You've saved 2 properties for later</span>
                </div>
                <div class="metric-row" style="flex-direction: column; border-bottom: none;">
                    <div style="display:flex; justify-content: space-between;"><span>Currently Renting</span><strong>2</strong></div>
                    <span class="sub-text">Active rentals</span>
                </div>
            </div>
        </div>

        <div class="section-header">
            <h2 class="section-title">Available Properties</h2>
            <a href="buyer_properties.jsp" class="btn-add"><i class="fa-solid fa-magnifying-glass"></i> Browse All</a>
        </div>
        
        <div class="properties-grid">
            <%
                // Fetch up to 3 Available Properties
                String propSql = "SELECT * FROM property WHERE status = 'Available' LIMIT 3";
                PreparedStatement psProps = con.prepareStatement(propSql);
                ResultSet rsProps = psProps.executeQuery();
                
                while(rsProps.next()) { 
                    String title = rsProps.getString("title");
                    String address = rsProps.getString("address");
                    String price = String.format("%,.0f", rsProps.getDouble("rent_price"));
            %>
            <div class="prop-card">
                <div class="prop-img">
                    <i class="<%= title.toLowerCase().contains("apartment") ? "fa-regular fa-building" : "fa-solid fa-house" %>"></i>
                </div>
                <div class="prop-details">
                    <h3 class="prop-title"><%= title %></h3>
                    <div class="prop-location"><i class="fa-solid fa-location-dot"></i> <%= address %></div>
                    <div class="prop-specs">
                        <span><i class="fa-solid fa-bed"></i> 2</span>
                        <span><i class="fa-solid fa-bath"></i> 2</span>
                        <span><i class="fa-solid fa-expand"></i> 1200 ft²</span>
                    </div>
                    <div class="prop-footer">
                        <div class="prop-price">₹<%= price %><span>/mo</span></div>
                    </div>
                </div>
            </div>
            <%
                }
            } catch(Exception e) { e.printStackTrace(); } 
            finally {
                if(rs != null) try{rs.close();}catch(SQLException e){}
                if(ps != null) try{ps.close();}catch(SQLException e){}
                if(con != null) try{con.close();}catch(SQLException e){}
            }
            %>
        </div>

    </div>
</body>
</html>