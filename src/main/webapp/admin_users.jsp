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
    <title>SmartRent - Users</title>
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
        .main-content { margin-left: 250px; flex-grow: 1; padding: 2rem 3rem; box-sizing: border-box; max-width: 1200px; }

        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 2.5rem; }
        .header h1 { font-family: 'Playfair Display', serif; font-size: 2rem; margin: 0; }
        .user-actions { display: flex; align-items: center; gap: 1rem; }
        .role-pill { background-color: #e6f6ee; color: #276749; padding: 4px 12px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; }
        .avatar { width: 40px; height: 40px; background-color: var(--sidebar-bg); color: #fff; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; }

        /* ----- USERS GRID ----- */
        .users-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.5rem; }
        
        .card { background: var(--card-bg); padding: 1.5rem; border-radius: 16px; border: 1px solid #f1f5f9; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.02); }
        
        /* Top KPI styling */
        .kpi-header { display: flex; align-items: center; gap: 12px; color: var(--text-muted); font-size: 0.95rem; font-weight: 500; margin-bottom: 1.5rem; }
        .icon-box { width: 40px; height: 40px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 1.1rem; }
        .ib-orange { background: #fef3c7; color: #d97706; }
        .ib-blue { background: #dbeafe; color: #2563eb; }
        .kpi-val { font-family: 'Playfair Display', serif; font-size: 2.5rem; font-weight: 700; margin: 0; color: var(--text-dark); }

        /* List styling */
        .list-header { display: flex; align-items: center; gap: 10px; font-size: 1.1rem; font-weight: 600; margin-bottom: 1.5rem; padding-bottom: 1rem; border-bottom: 1px solid #f1f5f9; }
        .list-header i.fa-building { color: #d97706; }
        .list-header i.fa-users { color: #2563eb; }
        
        .user-item { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; border-bottom: 1px solid #f8fafc; }
        .user-item:last-child { border-bottom: none; }
        
        .user-info { display: flex; align-items: center; gap: 12px; font-weight: 500; }
        .user-avatar { width: 36px; height: 36px; border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white; font-weight: 600; font-size: 0.9rem; }
        .ua-orange { background-color: #f59e0b; }
        .ua-blue { background-color: #3b82f6; }
        
        .listing-badge { background-color: #fef3c7; color: #b45309; padding: 4px 12px; border-radius: 20px; font-size: 0.75rem; font-weight: 600; }
    </style>
</head>
<body>

    <div class="sidebar">
        <div class="logo-area"><i class="fa-solid fa-house"></i> SmartRent</div>
        <a href="admin_dashboard.jsp" class="nav-item"><i class="fa-solid fa-border-all"></i> Overview</a>
        <a href="admin_all_properties.jsp" class="nav-item"><i class="fa-regular fa-building"></i> All Properties</a>
        <a href="admin_users.jsp" class="nav-item active"><i class="fa-solid fa-users"></i> Users</a>
        <a href="LogoutServlet" class="switch-role"><i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>Users</h1>
            <div class="user-actions">
                <span class="role-pill">Admin</span>
                <div class="avatar"><%= user != null ? user.substring(0, 1).toUpperCase() : "A" %></div>
            </div>
        </div>

        <%
            int activeSellers = 0;
            int activeBuyers = 0;
            Connection con = null;
            
            try {
                con = DBConnection.getConnection();
                
                // 1. Get counts for the top KPI cards
                Statement stmtCount = con.createStatement();
                ResultSet rsCount = stmtCount.executeQuery("SELECT role, COUNT(*) as count FROM user WHERE role != 'admin' GROUP BY role");
                while(rsCount.next()) {
                    if("seller".equals(rsCount.getString("role"))) activeSellers = rsCount.getInt("count");
                    if("buyer".equals(rsCount.getString("role"))) activeBuyers = rsCount.getInt("count");
                }
        %>

        <div class="users-grid" style="margin-bottom: 1.5rem;">
            <div class="card">
                <div class="kpi-header">
                    <div class="icon-box ib-orange"><i class="fa-regular fa-building"></i></div>
                    Active Sellers
                </div>
                <h2 class="kpi-val"><%= activeSellers %></h2>
            </div>
            
            <div class="card">
                <div class="kpi-header">
                    <div class="icon-box ib-blue"><i class="fa-solid fa-user-group"></i></div>
                    Active Buyers
                </div>
                <h2 class="kpi-val"><%= activeBuyers %></h2>
            </div>
        </div>

        <div class="users-grid">
            
            <div class="card">
                <div class="list-header"><i class="fa-regular fa-building"></i> Sellers</div>
                <%
                    // JOIN query: Get sellers and count how many properties belong to them
                    String sellerSql = "SELECT u.name, COUNT(p.id) as listings " +
                                       "FROM user u LEFT JOIN property p ON u.id = p.seller_id " +
                                       "WHERE u.role = 'seller' GROUP BY u.id, u.name";
                    Statement stmtSellers = con.createStatement();
                    ResultSet rsSellers = stmtSellers.executeQuery(sellerSql);
                    
                    while(rsSellers.next()) {
                        String sellerName = rsSellers.getString("name");
                        int listings = rsSellers.getInt("listings");
                        String initial = sellerName.substring(0, 1).toUpperCase();
                %>
                <div class="user-item">
                    <div class="user-info">
                        <div class="user-avatar ua-orange"><%= initial %></div>
                        <%= sellerName %>
                    </div>
                    <span class="listing-badge"><%= listings %> listings</span>
                </div>
                <% } %>
            </div>

            <div class="card">
                <div class="list-header"><i class="fa-solid fa-users"></i> Buyers</div>
                <%
                    // Simple query: Just get buyers
                    Statement stmtBuyers = con.createStatement();
                    ResultSet rsBuyers = stmtBuyers.executeQuery("SELECT name FROM user WHERE role = 'buyer'");
                    
                    while(rsBuyers.next()) {
                        String buyerName = rsBuyers.getString("name");
                        String initial = buyerName.substring(0, 1).toUpperCase();
                %>
                <div class="user-item">
                    <div class="user-info">
                        <div class="user-avatar ua-blue"><%= initial %></div>
                        <%= buyerName %>
                    </div>
                </div>
                <% } %>
            </div>

        </div>

        <%
            } catch (Exception e) {
                out.println("<p style='color:red;'>Error loading users: " + e.getMessage() + "</p>");
                e.printStackTrace();
            } finally {
                if(con != null) try { con.close(); } catch(SQLException e) {}
            }
        %>

    </div>
</body>
</html>