<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
String role = (String) session.getAttribute("role");
%>

<%
    String user = (String) session.getAttribute("user");
    if(user == null){
        response.sendRedirect("login.jsp");
        return; // Fixed: added return to prevent further execution after redirect
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SmartRent Dashboard</title>
    <!-- Include FontAwesome and Google Fonts for Next-Level UI -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #4F46E5;
            --primary-hover: #4338CA;
            --secondary: #7C3AED;
            --background: #f1f5f9;
            --sidebar-bg: #1e293b;
            --card-glass: rgba(255, 255, 255, 0.85);
            --text-dark: #1e293b;
            --text-muted: #64748b;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #e2e8f0 0%, #f1f5f9 100%);
            color: var(--text-dark);
            min-height: 100vh;
            display: flex;
            overflow-x: hidden;
        }

        /* Modern Sidebar */
        .sidebar {
            width: 260px;
            background: var(--sidebar-bg);
            color: #f8fafc;
            display: flex;
            flex-direction: column;
            box-shadow: 4px 0 15px rgba(0,0,0,0.05);
            transition: all 0.3s ease;
            z-index: 10;
        }

        .sidebar-header {
            padding: 2rem 1.5rem;
            text-align: center;
            font-size: 1.5rem;
            font-weight: 800;
            letter-spacing: 0.5px;
            background: linear-gradient(to right, #60A5FA, #C084FC);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            border-bottom: 1px solid rgba(255,255,255,0.05);
            margin-bottom: 1rem;
        }

        .sidebar a {
            display: flex;
            align-items: center;
            color: #cbd5e1;
            padding: 1rem 1.5rem;
            margin: 0.25rem 1rem;
            text-decoration: none;
            border-radius: 12px;
            font-weight: 500;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }

        .sidebar a i {
            width: 24px;
            margin-right: 12px;
            font-size: 1.1rem;
        }

        .sidebar a:hover, .sidebar a.active {
            background: rgba(255, 255, 255, 0.1);
            color: #ffffff;
            transform: translateX(6px);
            box-shadow: -4px 0 0px var(--primary) inset;
        }

        .sidebar .logout {
            margin-top: auto;
            margin-bottom: 2rem;
            color: #ef4444;
        }
        .sidebar .logout:hover {
            background: rgba(239, 68, 68, 0.1);
            color: #f87171;
            box-shadow: -4px 0 0px #ef4444 inset;
        }

        /* Main Content Wrapper */
        .main-wrapper {
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        /* Top Bar */
        .top-bar {
            height: 80px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0 3rem;
            background: var(--card-glass);
            backdrop-filter: blur(12px);
            margin: 1.5rem 2rem;
            border-radius: 16px;
            box-shadow: 0 4px 6px -1px rgba(0,0,0,0.05);
        }

        .top-bar h2 {
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--text-dark);
        }

        .user-profile {
            display: flex;
            align-items: center;
            gap: 1.5rem;
        }

        .user-profile i {
            color: var(--text-muted);
            font-size: 1.3rem;
            cursor: pointer;
            transition: color 0.2s;
        }
        .user-profile i:hover { color: var(--primary); }

        .avatar {
            width: 45px;
            height: 45px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            font-size: 1.2rem;
            box-shadow: 0 4px 10px rgba(79, 70, 229, 0.3);
        }

        /* Content Area */
        .content {
            padding: 0 2rem 2rem 2rem;
            animation: fadeIn 0.6s ease-out;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 2rem;
        }

        /* Glassmorphism Cards */
        .card {
            background: var(--card-glass);
            backdrop-filter: blur(10px);
            padding: 2rem;
            border-radius: 20px;
            box-shadow: 0 10px 15px -3px rgba(0,0,0,0.03), 0 4px 6px -2px rgba(0,0,0,0.02);
            border: 1px solid rgba(255,255,255,0.4);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .card:hover {
            transform: translateY(-8px);
            box-shadow: 0 20px 25px -5px rgba(0,0,0,0.1), 0 10px 10px -5px rgba(0,0,0,0.04);
        }

        .card h3 {
            font-size: 1.4rem;
            margin-bottom: 1rem;
            color: var(--primary);
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .card p {
            color: var(--text-muted);
            line-height: 1.8;
            font-size: 1.05rem;
            margin-bottom: 0.5rem;
            display: flex;
            justify-content: space-between;
            border-bottom: 1px solid rgba(0,0,0,0.05);
            padding-bottom: 0.5rem;
        }
        .card p:last-child {
            border-bottom: none;
        }

        .stat-value {
            font-weight: 700;
            color: var(--text-dark);
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(15px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* Responsiveness */
        @media (max-width: 768px) {
            body { flex-direction: column; }
            .sidebar { width: 100%; height: auto; box-shadow: none; padding-bottom: 1rem; }
            .sidebar a { margin: 0.2rem 1rem; }
            .top-bar { margin: 1rem; padding: 0 1.5rem; }
            .content { padding: 0 1rem; }
        }
    </style>
</head>
<body>

<!-- Sidebar -->
<div class="sidebar">
    <div class="sidebar-header">
        <i class="fa-solid fa-house-chimney"></i> SmartRent
    </div>
    
    <a href="dashboard.jsp" class="active"><i class="fa-solid fa-chart-pie"></i> Dashboard</a>
    <a href="#"><i class="fa-solid fa-building"></i> Manage Properties</a>
    
    <% if("seller".equals(role)) { %>
        <a href="addProperty.jsp"><i class="fa-solid fa-plus-circle"></i> Add Property</a>
    <% } %>
    
    <a href="#"><i class="fa-solid fa-calendar-check"></i> Manage Bookings</a>
    <a href="#"><i class="fa-solid fa-credit-card"></i> Payments</a>
    
    <a href="LogoutServlet" class="logout"><i class="fa-solid fa-sign-out-alt"></i> Logout</a>
</div>

<!-- Main Area -->
<div class="main-wrapper">
    
    <!-- Top Nav -->
    <div class="top-bar">
        <h2>🌤 Welcome Back, <%= user %>!</h2>
        <div class="user-profile">
            <i class="fa-regular fa-bell"></i>
            <div class="avatar"><%= user != null && user.length() > 0 ? user.substring(0, 1).toUpperCase() : "U" %></div>
        </div>
    </div>

    <!-- Content Cards -->
    <div class="content">
        <div class="card">
            <h3><i class="fa-solid fa-circle-info"></i> System Overview</h3>
            <p style="border:none; color: var(--text-muted); margin-top: 10px;">
                You are currently logged in to the SmartRent management panel. You can navigate through the portal using the sidebar menu to monitor active listings and track revenue streams securely.
            </p>
        </div>

        <div class="card">
            <h3><i class="fa-solid fa-chart-line"></i> Quick Stats</h3>
            <p>Total Properties <span class="stat-value">10</span></p>
            <p>Total Bookings <span class="stat-value">5</span></p>
            <p>Total Revenue <span class="stat-value" style="color: #10b981;">₹50,000</span></p>
        </div>
    </div>

</div>

</body>
</html>