<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SmartRent - Login</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=Playfair+Display:wght@600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-color: #0f301b;
            --card-bg: rgba(255, 255, 255, 0.03);
            --card-border: rgba(255, 255, 255, 0.1);
            --text-main: #ffffff;
            --text-muted: #8aa694;
            
            /* Role Specific Colors */
            --theme-admin: #81e6d9;
            --theme-seller: #fbd38d;
            --theme-buyer: #90cdf4;
            
            /* Current active theme color (defaults to admin) */
            --active-theme: var(--theme-admin);
        }

        body {
            margin: 0; padding: 0;
            font-family: 'Inter', sans-serif;
            background-color: var(--bg-color);
            color: var(--text-main);
            display: flex; flex-direction: column;
            align-items: center; justify-content: center;
            min-height: 100vh;
        }

        .header { text-align: center; margin-bottom: 2rem; }
        .header .logo-icon { font-size: 2rem; color: var(--active-theme); margin-bottom: 0.5rem; transition: color 0.3s; }
        .header h1 { font-family: 'Playfair Display', serif; font-size: 3rem; margin: 0 0 0.5rem 0; letter-spacing: -0.5px; }
        
        .quote-box {
            font-style: italic; color: var(--text-muted);
            margin-bottom: 2rem; height: 20px; transition: opacity 0.3s;
        }

        .login-container {
            background-color: var(--card-bg);
            border: 1px solid var(--card-border);
            border-radius: 16px; padding: 2.5rem;
            width: 100%; max-width: 400px;
            backdrop-filter: blur(10px);
        }

        /* Role Selector Pills */
        .role-selector {
            display: flex; gap: 0.5rem; background: rgba(0,0,0,0.2);
            padding: 0.5rem; border-radius: 12px; margin-bottom: 2rem;
        }
        
        .role-btn {
            flex: 1; padding: 0.75rem 0; text-align: center;
            border-radius: 8px; cursor: pointer; font-size: 0.85rem;
            font-weight: 600; color: var(--text-muted); transition: all 0.2s;
            display: flex; align-items: center; justify-content: center; gap: 8px;
        }

        .role-btn:hover { color: #fff; }
        .role-btn.active { color: #000; }
        
        #btn-admin.active { background-color: var(--theme-admin); }
        #btn-seller.active { background-color: var(--theme-seller); }
        #btn-buyer.active { background-color: var(--theme-buyer); }

        /* Form Inputs */
        .input-group { margin-bottom: 1.5rem; text-align: left; }
        .input-group label { display: block; margin-bottom: 0.5rem; font-size: 0.85rem; color: var(--text-muted); }
        .input-group input {
            width: 100%; padding: 12px 16px; border-radius: 8px;
            background: rgba(255, 255, 255, 0.05); border: 1px solid var(--card-border);
            color: #fff; font-family: 'Inter', sans-serif; box-sizing: border-box;
            transition: border-color 0.3s;
        }
        .input-group input:focus { outline: none; border-color: var(--active-theme); background: rgba(255, 255, 255, 0.1); }

        /* Submit Button */
        .submit-btn {
            width: 100%; padding: 14px; border-radius: 8px; border: none;
            background-color: var(--active-theme); color: #000;
            font-weight: 600; font-size: 1rem; cursor: pointer;
            transition: all 0.3s; font-family: 'Inter', sans-serif;
            margin-top: 1rem;
        }
        .submit-btn:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(0,0,0,0.3); filter: brightness(1.1); }

        .hint-text { margin-top: 2rem; color: var(--text-muted); font-size: 0.8rem; opacity: 0.6; text-align: center; }
    </style>
</head>
<body>

    <div class="header">
        <div class="logo-icon" id="logoIcon"><i class="fa-solid fa-house"></i></div>
        <h1>SmartRent</h1>
        <div class="quote-box" id="quoteText">"Great architecture requires great oversight."</div>
    </div>

    <div class="login-container">
        
        <div class="role-selector">
            <div class="role-btn active" id="btn-admin" onclick="setRole('admin')">
                <i class="fa-solid fa-shield"></i> Admin
            </div>
            <div class="role-btn" id="btn-seller" onclick="setRole('seller')">
                <i class="fa-regular fa-building"></i> Seller
            </div>
            <div class="role-btn" id="btn-buyer" onclick="setRole('buyer')">
                <i class="fa-solid fa-magnifying-glass"></i> Buyer
            </div>
        </div>

        <form action="LoginServlet" method="post">
            <div class="input-group">
                <label for="email">Email Address</label>
                <input type="text" id="email" name="email" required placeholder="admin@smartrent.com">
            </div>
            
            <div class="input-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" required placeholder="••••••••">
            </div>

            <input type="hidden" name="demoLogin" value="false">
            
            <button type="submit" class="submit-btn" id="submitBtn">Log In as Admin</button>
        </form>
    </div>

	<div class="hint-text" style="margin-top: 1.5rem; opacity: 1;">
        Don't have an account? 
        <a href="signup.jsp" style="color: var(--active-theme); text-decoration: none; font-weight: 600;">Sign Up</a>
    </div>

    <script>
        // Data for the different roles
        const roleData = {
            'admin': {
                theme: 'var(--theme-admin)',
                quote: '"Great architecture requires great oversight."',
                btnText: 'Log In as Admin',
                testEmail: 'admin@smartrent.com',
                testPass: 'admin'
            },
            'seller': {
                theme: 'var(--theme-seller)',
                quote: '"Turn your properties into steady income."',
                btnText: 'Log In as Seller',
                testEmail: 'ramesh@gmail.com',
                testPass: 'ramesh'
            },
            'buyer': {
                theme: 'var(--theme-buyer)',
                quote: '"Find a place that feels like home."',
                btnText: 'Log In as Buyer',
                testEmail: 'suresh@gmail.com',
                testPass: 'suresh'
            }
        };

        function setRole(role) {
            // Update UI Tabs
            document.querySelectorAll('.role-btn').forEach(btn => btn.classList.remove('active'));
            document.getElementById('btn-' + role).classList.add('active');

            // Update Colors & Text
            const data = roleData[role];
            document.documentElement.style.setProperty('--active-theme', data.theme);
            document.getElementById('quoteText').innerText = data.quote;
            document.getElementById('submitBtn').innerText = data.btnText;

            // Auto-fill test credentials from your Database to save time!
            document.getElementById('email').value = data.testEmail;
            document.getElementById('password').value = data.testPass;
        }

        // Initialize with admin data on page load
        window.onload = () => setRole('admin');
    </script>
</body>
</html>