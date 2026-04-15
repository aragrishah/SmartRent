<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.smartrent.util.DBConnection" %>
<%
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("role");
    
    // Security check: Ensure only sellers can access this page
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
    <title>SmartRent - Landlord Dashboard</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --sidebar-bg: #0f301b; --sidebar-active-bg: #1c4a2a; --sidebar-text: #8aa694; --sidebar-active-text: #ade8c4;
            --main-bg: #f5f8f6; --text-dark: #0f301b; --text-muted: #6b7280; --card-bg: #ffffff;
            --color-avail: #10b981; --color-rented: #ef4444; --color-pending: #3b82f6; --color-orange: #f59e0b;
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
        .role-pill { background-color: #fef3c7; color: #b45309; padding: 4px 12px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; }
        .avatar { width: 40px; height: 40px; background-color: var(--sidebar-bg); color: #fff; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; }

        /* Top KPI Grid */
        .kpi-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 1.5rem; margin-bottom: 2rem; }
        .kpi-card { background: var(--card-bg); padding: 1.5rem; border-radius: 12px; box-shadow: 0 2px 4px rgba(0,0,0,0.02); border: 1px solid #f1f5f9; }
        .kpi-header { display: flex; align-items: center; gap: 10px; color: var(--text-muted); font-size: 0.9rem; margin-bottom: 1rem; font-weight: 500; }
        .icon-box { width: 32px; height: 32px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 1rem; }
        
        .ib-orange { background: #fef3c7; color: var(--color-orange); }
        .ib-green { background: #dcfce7; color: var(--color-avail); }
        .ib-blue { background: #dbeafe; color: var(--color-pending); }
        .ib-red { background: #fee2e2; color: var(--color-rented); }
        .ib-gray { background: #f1f5f9; color: #64748b; }
        
        .kpi-value { font-family: 'Playfair Display', serif; font-size: 2rem; margin: 0; color: var(--text-dark); font-weight: 700;}

        /* Split Cards */
        .split-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem; margin-bottom: 3rem; }
        .metrics-card { background: var(--card-bg); padding: 1.5rem 2rem; border-radius: 12px; box-shadow: 0 2px 4px rgba(0,0,0,0.02); border: 1px solid #f1f5f9; }
        .mc-title { font-size: 1rem; font-weight: 600; margin: 0 0 1.5rem 0; display: flex; align-items: center; gap: 8px; color: var(--text-dark); }
        .mc-title .fa-arrow-trend-up { color: var(--color-orange); }
        .mc-title .fa-chart-simple { color: var(--color-avail); }
        
        .metric-row { display: flex; justify-content: space-between; padding: 14px 0; border-bottom: 1px solid #f1f5f9; font-size: 0.95rem; }
        .metric-row:last-child { border-bottom: none; }
        .metric-row span { color: var(--text-muted); }
        .metric-row strong { color: var(--text-dark); font-weight: 600; }

        .progress-row { margin-bottom: 1.4rem; }
        .progress-label { display: flex; justify-content: space-between; font-size: 0.9rem; margin-bottom: 8px; font-weight: 500;}
        .progress-bar { height: 8px; background: #f1f5f9; border-radius: 4px; overflow: hidden; }
        .progress-fill { height: 100%; border-radius: 4px; }
        .bg-avail { background-color: var(--color-avail); }
        .bg-rented { background-color: var(--color-rented); }
        .bg-pending { background-color: var(--color-pending); }

        /* Properties Grid */
        .section-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 1.5rem; }
        .section-title { font-family: 'Playfair Display', serif; font-size: 1.5rem; margin: 0; }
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
        <a href="seller_dashboard.jsp" class="nav-item active"><i class="fa-solid fa-border-all"></i> Overview</a>
        <a href="seller_listings.jsp" class="nav-item"><i class="fa-regular fa-building"></i> My Listings</a>
        <a href="addProperty.jsp" class="nav-item"><i class="fa-solid fa-plus-circle"></i> Add Property</a>
        <a href="LogoutServlet" class="switch-role"><i class="fa-solid fa-arrow-right-from-bracket"></i> Log Out</a>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>Overview</h1>
            <div class="user-actions">
                <span class="role-pill">Landlord</span>
                <div class="avatar"><%= user != null ? user.substring(0, 1).toUpperCase() : "L" %></div>
            </div>
        </div>

        <%
            // 1. JAVA LOGIC: Calculate Metrics dynamically for this specific seller
            int totalListings = 0, available = 0, pending = 0, rented = 0;
            double monthlyIncome = 0.0, totalRentPricing = 0.0;
            
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            try {
                con = DBConnection.getConnection();
                
                // Get all properties belonging to the logged-in user
                String sql = "SELECT * FROM property WHERE seller_id = (SELECT id FROM user WHERE name = ?)";
                ps = con.prepareStatement(sql);
                ps.setString(1, user);
                rs = ps.executeQuery();
                
                while(rs.next()) {
                    totalListings++;
                    double price = rs.getDouble("rent_price");
                    String status = rs.getString("status");
                    totalRentPricing += price;
                    
                    if("Available".equalsIgnoreCase(status)) available++;
                    else if("Pending".equalsIgnoreCase(status)) pending++;
                    else if("Rented".equalsIgnoreCase(status)) {
                        rented++;
                        monthlyIncome += price; // Only count rented properties as income
                    }
                }
                
                // Calculations
                int occupancyRate = totalListings > 0 ? (int) Math.round(((double) rented / totalListings) * 100) : 0;
                int availRate = totalListings > 0 ? (int) Math.round(((double) available / totalListings) * 100) : 0;
                int pendingRate = totalListings > 0 ? (int) Math.round(((double) pending / totalListings) * 100) : 0;
                double avgRent = totalListings > 0 ? (totalRentPricing / totalListings) : 0;
                
                String fmtIncome = String.format("%,.0f", monthlyIncome);
                String fmtAvgRent = String.format("%,.0f", avgRent);
        %>

        <div class="kpi-grid">
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-orange"><i class="fa-regular fa-building"></i></div> My Listings</div>
                <div class="kpi-value"><%= totalListings %></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-green"><i class="fa-regular fa-circle-check"></i></div> Available</div>
                <div class="kpi-value"><%= available %></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-blue"><i class="fa-regular fa-clock"></i></div> Pending</div>
                <div class="kpi-value"><%= pending %></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-red"><i class="fa-solid fa-key"></i></div> Rented</div>
                <div class="kpi-value"><%= rented %></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-header"><div class="icon-box ib-gray"><i class="fa-solid fa-percent"></i></div> Occupancy</div>
                <div class="kpi-value"><%= occupancyRate %>%</div>
            </div>
        </div>

        <div class="split-grid">
            <div class="metrics-card">
                <h3 class="mc-title"><i class="fa-solid fa-arrow-trend-up"></i> Income Summary</h3>
                <div class="metric-row"><span>Monthly Income</span><strong>₹<%= fmtIncome %></strong></div>
                <div class="metric-row"><span>Average Rent Price</span><strong>₹<%= fmtAvgRent %>/mo</strong></div>
                <div class="metric-row"><span>Occupied Units</span><strong><%= rented %> of <%= totalListings %></strong></div>
                <div class="metric-row"><span>Total Bedrooms</span><strong>14</strong></div>
            </div>
            
            <div class="metrics-card">
                <h3 class="mc-title"><i class="fa-solid fa-chart-simple"></i> Portfolio Status</h3>
                <div class="progress-row">
                    <div class="progress-label"><span>Available</span><span><%= availRate %>%</span></div>
                    <div class="progress-bar"><div class="progress-fill bg-avail" style="width: <%= availRate %>%;"></div></div>
                </div>
                <div class="progress-row">
                    <div class="progress-label"><span>Rented</span><span><%= occupancyRate %>%</span></div>
                    <div class="progress-bar"><div class="progress-fill bg-rented" style="width: <%= occupancyRate %>%;"></div></div>
                </div>
                <div class="progress-row">
                    <div class="progress-label"><span>Pending</span><span><%= pendingRate %>%</span></div>
                    <div class="progress-bar"><div class="progress-fill bg-pending" style="width: <%= pendingRate %>%;"></div></div>
                </div>
            </div>
        </div>

        <div class="section-header">
            <h2 class="section-title">My Properties</h2>
            <a href="addProperty.jsp" class="btn-add"><i class="fa-solid fa-plus"></i> Add New</a>
        </div>
        
        <div class="properties-grid">
            <%
                // Reset ResultSet to draw the actual property cards
                rs = ps.executeQuery();
                int count = 0;
                while(rs.next() && count < 6) { // Show up to 6 properties
                    count++;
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
                        <span><i class="fa-solid fa-bath"></i> 2</span>
                        <span><i class="fa-solid fa-expand"></i> 1200 ft²</span>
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
                if(rs != null) try{rs.close();}catch(SQLException e){}
                if(ps != null) try{ps.close();}catch(SQLException e){}
                if(con != null) try{con.close();}catch(SQLException e){}
            }
            %>
        </div>

    </div>
</body>
</html>