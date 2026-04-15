<%@ page contentType="text/html;charset=UTF-8" language="java" %>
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
    <title>SmartRent - Add Property</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --sidebar-bg: #0f301b; --sidebar-active-bg: #1c4a2a; --sidebar-text: #8aa694; --sidebar-active-text: #ade8c4;
            --main-bg: #f5f8f6; --text-dark: #0f301b; --text-muted: #6b7280; --card-bg: #ffffff;
        }
        body { margin: 0; padding: 0; font-family: 'Inter', sans-serif; background-color: var(--main-bg); color: var(--text-dark); display: flex; min-height: 100vh; }

        .sidebar { width: 250px; background-color: var(--sidebar-bg); display: flex; flex-direction: column; padding: 1.5rem; color: white; flex-shrink: 0; position: fixed; height: 100vh; box-sizing: border-box; }
        .logo-area { display: flex; align-items: center; font-family: 'Playfair Display', serif; font-size: 1.5rem; font-weight: 700; gap: 12px; margin-bottom: 3rem; }
        .logo-area i { color: var(--sidebar-active-text); }
        .nav-item { display: flex; align-items: center; gap: 12px; padding: 12px 16px; text-decoration: none; color: var(--sidebar-text); font-weight: 500; border-radius: 8px; margin-bottom: 0.5rem; transition: 0.2s; }
        .nav-item:hover, .nav-item.active { background-color: var(--sidebar-active-bg); color: var(--sidebar-active-text); }
        .switch-role { margin-top: auto; color: var(--sidebar-text); text-decoration: none; display: flex; align-items: center; gap: 12px; font-weight: 500; transition: 0.2s; }
        .switch-role:hover { color: var(--sidebar-active-text); }

        .main-content { margin-left: 250px; flex-grow: 1; padding: 2rem 3rem; box-sizing: border-box; max-width: 1000px; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 2.5rem; }
        .header h1 { font-family: 'Playfair Display', serif; font-size: 2rem; margin: 0; }
        .user-actions { display: flex; align-items: center; gap: 1rem; }
        .role-pill { background-color: #fef3c7; color: #b45309; padding: 4px 12px; border-radius: 20px; font-size: 0.85rem; font-weight: 600; }
        .avatar { width: 40px; height: 40px; background-color: var(--sidebar-bg); color: #fff; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-weight: 600; }

        /* Form Container */
        .form-container { background-color: var(--card-bg); padding: 2.5rem; border-radius: 16px; box-shadow: 0 4px 6px rgba(0,0,0,0.02); border: 1px solid #f1f5f9; }
        .form-title { font-family: 'Playfair Display', serif; font-size: 1.5rem; margin-top: 0; margin-bottom: 2rem; }
        
        /* Grid Layout matching Prototype */
        .form-grid { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 1.5rem; }
        .col-span-2 { grid-column: span 2; }
        .col-span-3 { grid-column: span 3; }

        .input-group { display: flex; flex-direction: column; gap: 8px; }
        .input-group label { font-size: 0.9rem; font-weight: 500; color: var(--text-dark); }
        .input-group input, .input-group select, .input-group textarea { 
            padding: 12px 16px; border: 1px solid #e2e8f0; border-radius: 8px; 
            font-family: 'Inter', sans-serif; font-size: 0.95rem; outline: none; transition: 0.2s;
        }
        .input-group input:focus, .input-group select:focus, .input-group textarea:focus { border-color: var(--sidebar-active-bg); }
        .input-group textarea { resize: vertical; min-height: 100px; }

        .btn-submit { 
            grid-column: span 3; background-color: var(--sidebar-bg); color: white; 
            border: none; padding: 14px; border-radius: 8px; font-size: 1rem; 
            font-weight: 600; cursor: pointer; transition: 0.2s; margin-top: 1rem;
        }
        .btn-submit:hover { background-color: var(--sidebar-active-bg); }
    </style>
</head>
<body>

    <div class="sidebar">
        <div class="logo-area"><i class="fa-solid fa-house"></i> SmartRent</div>
        <a href="seller_dashboard.jsp" class="nav-item"><i class="fa-solid fa-border-all"></i> Overview</a>
        <a href="seller_listings.jsp" class="nav-item"><i class="fa-regular fa-building"></i> My Listings</a>
        <a href="addProperty.jsp" class="nav-item active"><i class="fa-solid fa-plus-circle"></i> Add Property</a>
        <a href="LogoutServlet" class="switch-role"><i class="fa-solid fa-arrow-right-from-bracket"></i> Log Out</a>
    </div>

    <div class="main-content">
        <div class="header">
            <h1>Add Property</h1>
            <div class="user-actions">
                <span class="role-pill">Landlord</span>
                <div class="avatar"><%= user != null ? user.substring(0, 1).toUpperCase() : "L" %></div>
            </div>
        </div>

        <div class="form-container">
            <h2 class="form-title">Add New Property</h2>
            
            <form action="AddPropertyServlet" method="post" class="form-grid">
                
                <div class="input-group col-span-2">
                    <label for="title">Property Title</label>
                    <input type="text" id="title" name="title" placeholder="Cozy Downtown Apartment" required>
                </div>

                <div class="input-group">
                    <label for="type">Type</label>
                    <select id="type" name="type">
                        <option value="Apartment">Apartment</option>
                        <option value="House">House</option>
                        <option value="Villa">Villa</option>
                        <option value="Studio">Studio</option>
                    </select>
                </div>

                <div class="input-group col-span-3">
                    <label for="location">Location</label>
                    <input type="text" id="location" name="location" placeholder="123 Main St, City" required>
                </div>

                <div class="input-group">
                    <label for="price">Rent (₹/mo)</label>
                    <input type="number" id="price" name="price" placeholder="15000" required>
                </div>

                <div class="input-group">
                    <label for="bedrooms">Bedrooms</label>
                    <input type="number" id="bedrooms" name="bedrooms" placeholder="2">
                </div>

                <div class="input-group">
                    <label for="bathrooms">Bathrooms</label>
                    <input type="number" id="bathrooms" name="bathrooms" placeholder="1">
                </div>

                <div class="input-group col-span-3">
                    <label for="area">Area (ft²)</label>
                    <input type="number" id="area" name="area" placeholder="850">
                </div>

                <div class="input-group col-span-3">
                    <label for="description">Description</label>
                    <textarea id="description" name="description" placeholder="Describe your property..."></textarea>
                </div>

                <button type="submit" class="btn-submit">Publish Property</button>
            </form>
        </div>
    </div>
</body>
</html>