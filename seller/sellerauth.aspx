    <%@ Page Language="C#" AutoEventWireup="true" CodeFile="sellerauth.aspx.cs" Inherits="seller_sellerauth" %>

    <!DOCTYPE html>
    <html xmlns="http://www.w3.org/1999/xhtml">
    <head id="Head1" runat="server">
        <title>Seller Auth | Premium Bakery Portal</title>
        <meta name="viewport" content="width=device-width, initial-scale=1" />

        <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css" />
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" />
    
        <style>
            /* ===========================================
               SELLER AUTH - ULTRA PREMIUM MAKEOVER
               =========================================== */
            @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap');

            body.sxa-body {
                background: linear-gradient(135deg, #f0f4f8 0%, #e2e8f0 100%);
                font-family: 'Plus Jakarta Sans', sans-serif;
                color: #334155;
                margin: 0;
                padding: 0;
                min-height: 100vh;
            }

            /* Main Container Card */
            .sxa-card {
                background: #ffffff;
                border-radius: 24px;
                overflow: hidden;
                border: none;
                box-shadow: 0 20px 40px rgba(0, 0, 0, 0.08), 0 1px 3px rgba(0,0,0,0.05);
            }

            /* Left Branding Side - FIX: Added solid padding and flex control */
            .sxa-left {
                background: linear-gradient(135deg, rgba(15, 23, 42, 0.88) 0%, rgba(30, 41, 59, 0.95) 100%), 
                            url('https://images.unsplash.com/photo-1555507036-ab1f40ce88f7?q=80&w=1000&auto=format&fit=crop') center/cover no-repeat;
                color: #ffffff;
                padding: 60px 50px !important; /* Badhiya padding de di hai */
                position: relative;
            }

            .left-content-wrapper {
                max-width: 100%;
            }

            .sxa-logo {
                display: inline-flex;
                align-items: center;
                background: rgba(255, 255, 255, 0.1);
                padding: 12px 25px;
                border-radius: 50px;
                border: 1px solid rgba(255, 255, 255, 0.2);
                backdrop-filter: blur(10px);
                margin-bottom: 30px;
            }

            .sxa-logo i { color: #fbbf24; }

            .sxa-left-title {
                font-size: 32px;
                font-weight: 800;
                margin-bottom: 15px;
                line-height: 1.3;
                background: linear-gradient(to right, #ffffff, #cbd5e1);
                -webkit-background-clip: text;
                -webkit-text-fill-color: transparent;
            }

            .sxa-left-text {
                font-size: 15px;
                color: #cbd5e1;
                line-height: 1.7;
                margin-bottom: 40px;
                padding-right: 15px; /* Right side se thoda door rakha hai */
            }

            .sxa-bullets {
                display: flex;
                flex-direction: column;
                gap: 16px;
            }

            /* Glassmorphism Bullets */
            .sxa-bullet {
                display: flex;
                align-items: center;
                gap: 15px;
                font-size: 14px;
                font-weight: 600;
                background: rgba(255, 255, 255, 0.05);
                padding: 15px 20px;
                border-radius: 14px;
                border: 1px solid rgba(255, 255, 255, 0.1);
                backdrop-filter: blur(5px);
                transition: transform 0.3s ease;
            }
            .sxa-bullet:hover { transform: translateX(5px); background: rgba(255, 255, 255, 0.1); }
            .sxa-bullet i { color: #38bdf8; font-size: 1.2rem; }

            /* Right Forms Side */
            .sxa-right { padding: 40px 50px !important; }

            /* Premium iOS Style Tabs */
            .sxa-tabs {
                background: #f1f5f9;
                padding: 6px;
                border-radius: 50px;
                margin-bottom: 30px;
                position: relative;
            }

            .sxa-tab-btn {
                border: none;
                background: transparent;
                padding: 12px;
                border-radius: 50px;
                font-weight: 700;
                font-size: 14px;
                color: #64748b;
                transition: all 0.3s ease;
                outline: none !important;
            }

            .sxa-tab-btn.active {
                background: #ffffff;
                color: #0f172a;
                box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
            }

            .sxa-tab-content { display: none; animation: slideUp 0.4s cubic-bezier(0.16, 1, 0.3, 1); }
            .sxa-tab-content.active { display: block; }

            @keyframes slideUp {
                from { opacity: 0; transform: translateY(15px); }
                to { opacity: 1; transform: translateY(0); }
            }

            /* Form Inputs */
            .sxa-label {
                font-size: 12px;
                font-weight: 700;
                color: #475569;
                margin-bottom: 8px;
                text-transform: uppercase;
                letter-spacing: 0.5px;
            }

            .sxa-input {
                height: 52px;
                border-radius: 12px;
                border: 2px solid #e2e8f0;
                font-size: 15px;
                font-weight: 500;
                color: #1e293b;
                padding: 0 15px;
                transition: all 0.3s ease;
                background: #ffffff;
                box-shadow: 0 2px 4px rgba(0,0,0,0.02);
            }

            .sxa-input:focus {
                background: #ffffff;
                border-color: #3b82f6;
                box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.15) !important;
                outline: none;
            }
        
            .sxa-input::placeholder { color: #94a3b8; font-weight: 400; }

            /* Premium Buttons */
            .sxa-btn {
                height: 52px;
                border-radius: 12px;
                font-weight: 700;
                letter-spacing: 0.5px;
                font-size: 15px;
                transition: all 0.3s ease;
                border: none;
            }

            .btn-primary.sxa-btn { background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%); box-shadow: 0 8px 20px rgba(37, 99, 235, 0.25); }
            .btn-primary.sxa-btn:hover { transform: translateY(-3px); box-shadow: 0 12px 25px rgba(37, 99, 235, 0.35); }

            .btn-dark.sxa-btn { background: linear-gradient(135deg, #1e293b 0%, #0f172a 100%); box-shadow: 0 8px 20px rgba(15, 23, 42, 0.25); }
            .btn-dark.sxa-btn:hover { transform: translateY(-3px); box-shadow: 0 12px 25px rgba(15, 23, 42, 0.35); }

            .btn-success.sxa-btn { background: linear-gradient(135deg, #10b981 0%, #059669 100%); box-shadow: 0 8px 20px rgba(16, 185, 129, 0.25); }
            .btn-success.sxa-btn:hover { transform: translateY(-3px); box-shadow: 0 12px 25px rgba(16, 185, 129, 0.35); }

            .sxa-link { text-decoration: none; transition: all 0.2s ease; font-weight: 600; }
            .sxa-link:hover { text-decoration: none; color: #2563eb !important; }

            .sxa-otp-box, .resetBox {
                border: 1px solid #e2e8f0;
                background: #f8fafc !important;
                border-radius: 16px;
            }

            /* Responsive Fixes */
            @media (max-width: 991px) {
                .sxa-left { padding: 40px 30px !important; text-align: center; }
                .left-content-wrapper { align-items: center; }
                .sxa-left-text { padding-right: 0; }
                .sxa-bullet { justify-content: center; }
                .sxa-right { padding: 40px 30px !important; }
            }
        </style>
    </head>
    <body class="sxa-body">
        <form id="form1" runat="server">
            <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

            <div class="container d-flex justify-content-center align-items-center min-vh-100 py-4">
                <div class="col-xl-10 col-lg-11 col-md-12">
                    <div class="sxa-card">
                        <div class="row no-gutters">
                        
                            <div class="col-md-5 sxa-left">
                                <div class="left-content-wrapper d-flex flex-column justify-content-center h-100">
                                    <div class="sxa-logo">
                                        <i class="fa-solid fa-cake-candles fa-lg"></i>
                                        <span class="ml-2 font-weight-bold h5 mb-0">Bakery Portal</span>
                                    </div>
                                    <h2 class="sxa-left-title">Start Selling Your Bakes Online.</h2>
                                    <p class="sxa-left-text">Join the premium community of bakers. Register today and get your verified Seller ID instantly.</p>
                                
                                    <div class="sxa-bullets">
                                        <div class="sxa-bullet"><i class="fa-solid fa-shield-halved"></i> 100% Secure OTP Verification</div>
                                        <div class="sxa-bullet"><i class="fa-solid fa-id-card"></i> Unique Seller Identity</div>
                                        <div class="sxa-bullet"><i class="fa-solid fa-circle-check"></i> Verified Profile Blue Tick</div>
                                    </div>
                                </div>
                            </div>

                            <div class="col-md-7 sxa-right">
                            
                                <div class="sxa-tabs d-flex">
                                    <button type="button" class="sxa-tab-btn flex-fill active" onclick="sxaShowTab('register')">Register New</button>
                                    <button type="button" class="sxa-tab-btn flex-fill" onclick="sxaShowTab('login')">Login Existing</button>
                                </div>

                                <asp:UpdatePanel ID="upAuth" runat="server">
                                    <ContentTemplate>
                                        <asp:HiddenField ID="hfActiveTab" runat="server" ClientIDMode="Static" Value="register" />

                                        <div id="tabRegister" class="sxa-tab-content active">
                                            <h3 class="font-weight-bold text-dark mb-1">Create Account</h3>
                                            <p class="text-muted small mb-4">Enter your details. OTP will be sent to your email.</p>

                                            <div class="row">
                                                <div class="col-md-6 mb-3">
                                                    <label class="sxa-label">Full Name</label>
                                                    <asp:TextBox ID="txtRegName" runat="server" CssClass="form-control sxa-input" placeholder="e.g. Rahul Kumar"></asp:TextBox>
                                                </div>
                                                <div class="col-md-6 mb-3">
                                                    <label class="sxa-label">Phone No.</label>
                                                    <asp:TextBox ID="txtRegPhone" runat="server" CssClass="form-control sxa-input" placeholder="10-digit number"></asp:TextBox>
                                                </div>
                                                <div class="col-md-12 mb-3">
                                                    <label class="sxa-label">Email Address</label>
                                                    <asp:TextBox ID="txtRegEmail" runat="server" CssClass="form-control sxa-input" placeholder="name@example.com"></asp:TextBox>
                                                </div>
                                                <div class="col-md-6 mb-3">
                                                    <label class="sxa-label">Password</label>
                                                    <asp:TextBox ID="txtRegPassword" runat="server" CssClass="form-control sxa-input" TextMode="Password" placeholder="Strong password"></asp:TextBox>
                                                </div>
                                             <div class="col-md-6 mb-3">
    <label class="sxa-label">Category</label>
    <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control sxa-input" onchange="checkCategory(this)">
        <asp:ListItem Text="Bakery" Value="Bakery" />
        <asp:ListItem Text="Organizer" Value="Organizer" />
        <asp:ListItem Text="HomeBaker" Value="HomeBaker" />
    </asp:DropDownList>
</div>
                                                <div class="col-md-12 mt-3">
                                                    <asp:Button ID="btnRegister" runat="server" CssClass="btn btn-primary btn-block sxa-btn text-white" Text="Register & Send OTP" UseSubmitBehavior="false" OnClick="btnRegister_Click" />
                                                </div>
                                            </div>
                                        </div>

                                        <div id="otpBox" runat="server" visible="false" class="sxa-otp-box mt-4 p-4 shadow-sm">
                                            <h5 class="font-weight-bold text-dark mb-2"><i class="fas fa-envelope-open-text text-primary mr-2"></i>Verify Email</h5>
                                            <p class="small text-muted mb-3">Please enter the 6-digit OTP sent to your registered email.</p>
                                            <asp:TextBox ID="txtOTP" runat="server" CssClass="form-control sxa-input mb-3 text-center font-weight-bold" style="letter-spacing: 5px; font-size: 18px;" placeholder="• • • • • •"></asp:TextBox>
                                            <asp:Button ID="btnVerifyOTP" runat="server" CssClass="btn btn-success btn-block sxa-btn text-white" Text="Verify & Complete Setup" UseSubmitBehavior="false" OnClick="btnVerifyOTP_Click" />
                                        </div>

                                        <div id="tabLogin" class="sxa-tab-content">
                                            <h3 class="font-weight-bold text-dark mb-1">Welcome Back!</h3>
                                            <p class="text-muted small mb-4">Login using your Email, Phone, or Seller ID.</p>

                                            <label class="sxa-label">Email / Phone / Seller ID</label>
                                            <asp:TextBox ID="txtLoginInput" runat="server" CssClass="form-control sxa-input mb-3" placeholder="Enter your detail"></asp:TextBox>

                                            <label class="sxa-label">Password</label>
                                            <asp:TextBox ID="txtLoginPass" runat="server" CssClass="form-control sxa-input mb-2" TextMode="Password" placeholder="Enter password"></asp:TextBox>

                                            <div class="text-right mb-4">
                                                <a href="javascript:void(0)" class="sxa-link text-primary small" onclick="sxaShowTab('forgot')">Forgot Password?</a>
                                            </div>

                                            <asp:Button ID="btnLogin" runat="server" CssClass="btn btn-dark btn-block sxa-btn text-white" Text="Login to Dashboard" UseSubmitBehavior="false" OnClick="btnLogin_Click" />
                                        </div>

                                        <div id="tabForgot" class="sxa-tab-content">
                                            <h3 class="font-weight-bold text-dark mb-1">Reset Password</h3>
                                            <p class="text-muted small mb-4">Enter your registered email to receive a reset OTP.</p>

                                            <label class="sxa-label">Registered Email</label>
                                            <asp:TextBox ID="txtForgotEmail" runat="server" CssClass="form-control sxa-input mb-4" placeholder="name@example.com"></asp:TextBox>

                                            <asp:Button ID="btnSendResetOTP" runat="server" CssClass="btn btn-dark btn-block sxa-btn text-white" Text="Send Reset OTP" UseSubmitBehavior="false" OnClick="btnSendResetOTP_Click" />

                                            <div id="resetBox" runat="server" visible="false" class="resetBox mt-4 p-4 shadow-sm">
                                                <label class="sxa-label text-primary"><i class="fas fa-key mr-1"></i> Enter OTP & New Password</label>
                                                <asp:TextBox ID="txtResetOTP" runat="server" CssClass="form-control sxa-input mb-3" placeholder="6-digit OTP"></asp:TextBox>
                                                <asp:TextBox ID="txtNewPass" runat="server" CssClass="form-control sxa-input mb-3" TextMode="Password" placeholder="Create new password"></asp:TextBox>
                                                <asp:TextBox ID="txtConfirmPass" runat="server" CssClass="form-control sxa-input mb-4" TextMode="Password" placeholder="Confirm new password"></asp:TextBox>
                                                <asp:Button ID="btnResetPass" runat="server" CssClass="btn btn-success btn-block sxa-btn text-white" Text="Update Password" UseSubmitBehavior="false" OnClick="btnResetPass_Click" />
                                            </div>

                                            <div class="text-center mt-4">
                                                <a href="javascript:void(0)" class="sxa-link text-muted small" onclick="sxaShowTab('login')"><i class="fa-solid fa-arrow-left mr-1"></i> Back to Login</a>
                                            </div>
                                        </div>

                                        <div class="mt-4 text-center">
                                            <asp:Label ID="lblMsg" runat="server" CssClass="sxa-msg font-weight-bold"></asp:Label>
                                        </div>

                                    </ContentTemplate>
                                </asp:UpdatePanel>

                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </form>

        <script type="text/javascript">
            // 1. Organizer Redirection Logic
            function checkCategory(selectElement) {
                var selectedValue = selectElement.value;
                if (selectedValue === "Organizer") {
                    // Confirm box (Optional): if(confirm("Redirecting to Organizer Registration..."))
                    window.location.href = "organizer/organizerfrom.aspx"; 
                }
            }

            // 2. Tab Switching Logic
            function sxaShowTab(tab) {
                // Hidden field me value save karo taaki backend ko pata chale
                var hf = document.getElementById("hfActiveTab");
                if(hf) hf.value = tab;

                // Saare content panels se 'active' class hatao
                let tabs = ['register', 'login', 'forgot'];
                tabs.forEach(t => {
                    let content = document.getElementById('tab' + t.charAt(0).toUpperCase() + t.slice(1));
                if (content) {
                    content.style.display = 'none'; // Basic Hide
                    content.classList.remove('active');
                }
            });

            // Saare buttons se 'active' state hatao
            let btns = document.querySelectorAll('.sxa-tab-btn');
            btns.forEach(b => b.classList.remove('active'));

            // Selected panel dikhao
            let selectedContent = document.getElementById('tab' + tab.charAt(0).toUpperCase() + tab.slice(1));
            if (selectedContent) {
                selectedContent.style.display = 'block'; // Basic Show
                selectedContent.classList.add('active');
            }

            // Button highlight logic
            if (tab === 'register' && btns[0]) btns[0].classList.add('active');
            if (tab === 'login' && btns[1]) btns[1].classList.add('active');
            // Note: Forgot link hai button nahi, isliye uski class alag se handle hoti hai
            }

            // 3. Initialization Function
            function sxaInit() {
                var hf = document.getElementById("hfActiveTab");
                var currentTab = (hf && hf.value) ? hf.value : "register";
                sxaShowTab(currentTab);
        
                // Dropdown par event listener dobara attach karna (UpdatePanel fix)
                var ddl = document.getElementById('<%= ddlCategory.ClientID %>');
        if(ddl) {
            ddl.onchange = function() { checkCategory(this); };
        }
    }

    // 4. Page Load aur UpdatePanel Refresh handle karna
    document.addEventListener("DOMContentLoaded", sxaInit);

    // Ye part zaroori hai agar aap UpdatePanel use kar rahe hain
    if (typeof (Sys) !== "undefined") {
        var prm = Sys.WebForms.PageRequestManager.getInstance();
        prm.add_endRequest(function () {
            sxaInit(); // Postback ke baad UI reset karne ke liye
        });
    }
</script>
    </body>
    </html>