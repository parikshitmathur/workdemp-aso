<%@ Page Language="C#" AutoEventWireup="true" CodeFile="orglogin.aspx.cs" Inherits="seller_orglogin" %>

<!DOCTYPE html>
<html>
<head id="Head1" runat="server">
    <title>Organizer Hub Login | BakeLab</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet" />
    
    <style>
        /* Ultra Premium Login CSS */
        :root { 
            --royal: #4f46e5; 
            --royal-dark: #3730a3;
            --royal-glow: rgba(79, 70, 229, 0.25);
            --bg-color: #f4f7fb; 
            --text-main: #0f172a;
            --text-muted: #64748b;
        }
        
        body { 
            font-family: 'Plus Jakarta Sans', sans-serif; 
            background-color: var(--bg-color);
            background-image: radial-gradient(at 0% 0%, hsla(253,16%,7%,1) 0, transparent 50%), radial-gradient(at 50% 0%, hsla(225,39%,30%,1) 0, transparent 50%), radial-gradient(at 100% 0%, hsla(339,49%,30%,1) 0, transparent 50%);
            background-size: 100% 400px;
            background-repeat: no-repeat;
            min-height: 100vh; 
            display: flex; 
            align-items: center; 
            justify-content: center; 
            padding: 20px; 
        }

        .login-wrapper {
            background: #ffffff;
            border-radius: 32px;
            width: 100%;
            max-width: 440px;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
            border: 1px solid rgba(255, 255, 255, 0.2);
            overflow: hidden;
            position: relative;
        }

        .login-header {
            padding: 45px 40px 20px;
            text-align: center;
        }

        .icon-circle {
            width: 70px;
            height: 70px;
            background: linear-gradient(135deg, #e0e7ff 0%, #c7d2fe 100%);
            color: var(--royal);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 30px;
            margin: 0 auto 20px;
            box-shadow: 0 10px 25px var(--royal-glow);
            transform: rotate(-5deg);
        }

        .login-header h3 { font-weight: 800; color: var(--text-main); font-size: 26px; letter-spacing: -0.5px; margin-bottom: 8px; }
        .login-header p { color: var(--text-muted); font-size: 15px; font-weight: 500; }

        .form-area { padding: 10px 40px 45px; }

        .input-group-custom { position: relative; margin-bottom: 24px; }
        .input-group-custom i { position: absolute; left: 18px; top: 50%; transform: translateY(-50%); color: #94a3b8; font-size: 16px; transition: 0.3s; }
        
        .form-control { 
            border-radius: 16px; 
            padding: 14px 18px 14px 45px; 
            border: 2px solid #e2e8f0; 
            height: auto; 
            font-size: 15px; 
            font-weight: 600;
            background: #f8fafc; 
            color: var(--text-main);
            transition: all 0.3s ease; 
        }
        .form-control::placeholder { color: #94a3b8; font-weight: 500; }
        .form-control:focus { 
            border-color: var(--royal); 
            background: #ffffff; 
            box-shadow: 0 0 0 4px var(--royal-glow); 
            outline: none; 
        }
        .form-control:focus + i, .form-control:not(:placeholder-shown) + i { color: var(--royal); }

        .btn-login { 
            background: linear-gradient(135deg, var(--royal) 0%, var(--royal-dark) 100%); 
            color: white; 
            border-radius: 16px; 
            padding: 15px; 
            font-size: 16px;
            font-weight: 800; 
            width: 100%; 
            border: none; 
            transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1); 
            margin-top: 15px; 
            box-shadow: 0 10px 20px var(--royal-glow); 
            cursor: pointer; 
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .btn-login:hover { transform: translateY(-3px); box-shadow: 0 15px 25px rgba(79, 70, 229, 0.4); }

        .forgot-link { font-size: 13px; font-weight: 700; color: var(--royal); cursor: pointer; transition: 0.2s; text-decoration: none !important; }
        .forgot-link:hover { color: var(--royal-dark); text-decoration: underline !important; }

        /* Modal Premium UI */
        .modal-content { border-radius: 30px; border: none; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5); }
        .modal-body { padding: 40px; }
        .otp-input { letter-spacing: 15px; font-size: 24px; text-align: center; font-weight: 800; color: var(--royal); padding-left: 0 !important; }
        .otp-input::placeholder { letter-spacing: normal; font-size: 16px; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="sm1" runat="server"></asp:ScriptManager>

        <div class="login-wrapper">
            <div class="login-header">
                <div class="icon-circle"><i class="fas fa-calendar-check"></i></div>
                <h3>Organizer Hub</h3>
                <p>Welcome back! Please enter your details.</p>
            </div>

            <div class="form-area">
                <asp:Label ID="lblMsg" runat="server" CssClass="d-block text-center small font-weight-bold mb-3"></asp:Label>
                
                <div class="input-group-custom">
                 <asp:TextBox ID="txtLogin" runat="server" CssClass="form-control" placeholder="Email Address or Phone" AutoComplete="off"></asp:TextBox>
                    <i class="fas fa-envelope"></i>
                </div>

                <div class="input-group-custom mb-2">
           <asp:TextBox ID="txtPass" runat="server" CssClass="form-control" TextMode="Password" placeholder="Password" AutoComplete="off"></asp:TextBox>
                    <i class="fas fa-lock"></i>
                </div>

                <div class="text-right mb-4">
                    <span class="forgot-link" data-toggle="modal" data-target="#forgotModal">Forgot password?</span>
                </div>

                <asp:Button ID="btnLogin" runat="server" Text="Sign In" CssClass="btn-login" OnClick="btnLogin_Click" />
            </div>
        </div>

        <div class="modal fade" id="forgotModal" tabindex="-1" role="dialog" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered" role="document">
                <div class="modal-content">
                    <div class="modal-body p-4">
                        <asp:UpdatePanel ID="upForgot" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
                            <ContentTemplate>
                                <div class="text-center mb-4">
                                    <div class="icon-circle" style="width: 60px; height: 60px; font-size: 24px; margin-bottom: 15px; background: #fee2e2; color: #ef4444; box-shadow: 0 10px 20px rgba(239, 68, 68, 0.2);">
                                        <i class="fas fa-key"></i>
                                    </div>
                                    <h4 class="font-weight-bold" style="color: #0f172a;">Reset Password</h4>
                                    <asp:Label ID="lblForgotMsg" runat="server" CssClass="small font-weight-bold d-block mt-2"></asp:Label>
                                </div>

                                <asp:Panel ID="pnlForgotEmail" runat="server">
                                    <p class="small text-center mb-4" style="color: #64748b; font-weight: 500;">Don't worry! Enter your registered email and we'll send you an OTP to reset it.</p>
                                    <div class="input-group-custom mb-3">
                                        <asp:TextBox ID="txtForgotEmail" runat="server" CssClass="form-control" placeholder="Enter registered email"></asp:TextBox>
                                        <i class="fas fa-at"></i>
                                    </div>
                                    <asp:Button ID="btnSendResetOTP" runat="server" Text="Send Reset OTP" CssClass="btn-login" OnClick="btnSendResetOTP_Click" />
                                </asp:Panel>

                                <asp:Panel ID="pnlResetFields" runat="server" Visible="false">
                                    <div class="form-group mb-3">
                                        <label class="small font-weight-bold" style="color: #64748b;">ENTER 6-DIGIT OTP</label>
                                        <asp:TextBox ID="txtResetOTP" runat="server" CssClass="form-control otp-input" MaxLength="6" placeholder="------"></asp:TextBox>
                                    </div>
                                    <div class="input-group-custom mb-4">
                                        <asp:TextBox ID="txtNewPass" runat="server" CssClass="form-control" TextMode="Password" placeholder="Create new password"></asp:TextBox>
                                        <i class="fas fa-shield-alt"></i>
                                    </div>
                                    <asp:Button ID="btnFinalReset" runat="server" Text="Update Password" CssClass="btn-login" style="background: linear-gradient(135deg, #10b981 0%, #059669 100%); box-shadow: 0 10px 20px rgba(16, 185, 129, 0.2);" OnClick="btnFinalReset_Click" />
                                </asp:Panel>
                            </ContentTemplate>
                        </asp:UpdatePanel>
                        <div class="text-center mt-4">
                            <button type="button" class="btn btn-light btn-sm font-weight-bold" data-dismiss="modal" style="border-radius: 10px; padding: 8px 20px; color: #64748b;">Cancel</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </form>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>