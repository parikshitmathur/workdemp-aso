<%@ Page Language="C#" AutoEventWireup="true" CodeFile="adminlogin.aspx.cs" Inherits="adminlogin" %>

<!DOCTYPE html>
<html>
<head id="Head1" runat="server">
    <title>Admin Login | Seller Hub</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #2c3e50, #3498db);
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            margin: 0;
        }
        .login-card {
            background: #fff;
            padding: 40px;
            border-radius: 12px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.2);
            width: 350px;
            text-align: center;
        }
        .login-card h2 { color: #333; margin-bottom: 25px; }
        .input-group { margin-bottom: 20px; position: relative; text-align: left; }
        .input-group i { position: absolute; left: 12px; top: 38px; color: #888; }
        .input-group input {
            width: 100%;
            padding: 12px 12px 12px 40px;
            border: 1px solid #ddd;
            border-radius: 6px;
            box-sizing: border-box;
            outline: none;
        }
        .input-group input:focus { border-color: #3498db; }
        .btn-login {
            background: #3498db;
            color: white;
            border: none;
            width: 100%;
            padding: 12px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 16px;
            font-weight: bold;
            transition: 0.3s;
        }
        .btn-login:hover { background: #2980b9; }
        .error-msg { color: #e74c3c; font-size: 14px; margin-top: 10px; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="login-card">
            <i class="fas fa-user-shield" style="font-size: 50px; color: #3498db; margin-bottom: 15px;"></i>
            <h2>Admin Login</h2>
            
            <div class="input-group">
                <label>Username</label>
                <i class="fas fa-user"></i>
                <asp:TextBox ID="txtUsername" runat="server" placeholder="Enter Username"></asp:TextBox>
            </div>

            <div class="input-group">
                <label>Password</label>
                <i class="fas fa-lock"></i>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" placeholder="Enter Password"></asp:TextBox>
            </div>

            <asp:Button ID="btnLogin" runat="server" Text="Login Now" OnClick="btnLogin_Click" CssClass="btn-login" />
            
            <asp:Label ID="lblMessage" runat="server" CssClass="error-msg"></asp:Label>
        </div>
    </form>
</body>
</html>