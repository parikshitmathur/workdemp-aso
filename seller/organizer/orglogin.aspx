<%@ Page Language="C#" AutoEventWireup="true" CodeFile="orglogin.aspx.cs" Inherits="seller_orglogin" %>

<!DOCTYPE html>
<html>
<head id="Head1" runat="server">
    <title>Organizer Hub Login | BakeLab</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet" />
    <style>
        :root { --royal: #1a237e; --p-red: #ff4d6d; --bg: #f4f7fe; }
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: var(--bg); min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 20px; }
        .login-card { background: #fff; border-radius: 30px; width: 100%; max-width: 420px; box-shadow: 0 20px 60px rgba(26, 35, 126, 0.08); overflow: hidden; border: 1px solid rgba(0,0,0,0.03); }
        .login-header { background: linear-gradient(135deg, var(--royal), #3949ab); color: white; padding: 45px 30px; text-align: center; }
        .form-area { padding: 40px 35px; }
        .form-control { border-radius: 12px; padding: 12px 18px; border: 1.5px solid #eee; height: auto; font-size: 14px; background: #fcfcfc; transition: 0.3s; }
        .form-control:focus { border-color: var(--royal); box-shadow: 0 5px 15px rgba(26, 35, 126, 0.05); background: #fff; outline: none; }
        .btn-login { background: var(--royal); color: white; border-radius: 50px; padding: 12px; font-weight: 700; width: 100%; border: none; transition: 0.3s; margin-top: 10px; box-shadow: 0 8px 20px rgba(26, 35, 126, 0.2); cursor: pointer; }
        .btn-login:hover { transform: translateY(-2px); background: #0d1440; }
        .forgot-link { font-size: 12px; font-weight: 700; color: #888; cursor: pointer; text-transform: uppercase; }
        .modal-content { border-radius: 25px; border: none; }
        .otp-input { letter-spacing: 12px; font-size: 22px; text-align: center; font-weight: 800; color: var(--royal); }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="sm1" runat="server"></asp:ScriptManager>

        <div class="login-card">
            <div class="login-header">
                <div class="mb-2"><i class="fas fa-user-tie fa-2x"></i></div>
                <h3 class="font-weight-bold mb-1">Events Hub Login</h3>
                <p class="mb-0 small">Access your organizer dashboard</p>
            </div>

            <div class="form-area">
                <asp:Label ID="lblMsg" runat="server" CssClass="d-block text-center small font-weight-bold mb-3"></asp:Label>
                
                <div class="form-group">
                    <label class="small font-weight-bold text-muted text-uppercase">Email / Phone</label>
                    <asp:TextBox ID="txtLogin" runat="server" CssClass="form-control" placeholder="Email or Phone"></asp:TextBox>
                </div>

                <div class="form-group">
                    <div class="d-flex justify-content-between">
                        <label class="small font-weight-bold text-muted text-uppercase">Password</label>
                        <span class="forgot-link" data-toggle="modal" data-target="#forgotModal">Forgot?</span>
                    </div>
                    <asp:TextBox ID="txtPass" runat="server" CssClass="form-control" TextMode="Password" placeholder="••••••••"></asp:TextBox>
                </div>

                <asp:Button ID="btnLogin" runat="server" Text="Access Dashboard" CssClass="btn-login" OnClick="btnLogin_Click" />
            </div>
        </div>

        <div class="modal fade" id="forgotModal" tabindex="-1" role="dialog" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered" role="document">
                <div class="modal-content">
                    <div class="modal-body p-4">
                        <asp:UpdatePanel ID="upForgot" runat="server" UpdateMode="Conditional" ChildrenAsTriggers="true">
                            <ContentTemplate>
                                <div class="text-center mb-4">
                                    <h5 class="font-weight-bold text-royal mb-1">Reset Password</h5>
                                    <asp:Label ID="lblForgotMsg" runat="server" CssClass="small font-weight-bold d-block mt-2"></asp:Label>
                                </div>

                                <asp:Panel ID="pnlForgotEmail" runat="server">
                                    <p class="small text-muted text-center mb-3">OTP will be sent to your registered email.</p>
                                    <div class="form-group">
                                        <asp:TextBox ID="txtForgotEmail" runat="server" CssClass="form-control" placeholder="Enter registered email"></asp:TextBox>
                                    </div>
                                    <asp:Button ID="btnSendResetOTP" runat="server" Text="Send Reset OTP" CssClass="btn-login" OnClick="btnSendResetOTP_Click" />
                                </asp:Panel>

                                <asp:Panel ID="pnlResetFields" runat="server" Visible="false">
                                    <div class="form-group mb-3">
                                        <label class="small font-weight-bold text-muted">6-DIGIT OTP</label>
                                        <asp:TextBox ID="txtResetOTP" runat="server" CssClass="form-control otp-input" MaxLength="6" placeholder="000000"></asp:TextBox>
                                    </div>
                                    <div class="form-group mb-4">
                                        <label class="small font-weight-bold text-muted">NEW PASSWORD</label>
                                        <asp:TextBox ID="txtNewPass" runat="server" CssClass="form-control" TextMode="Password" placeholder="Min 6 characters"></asp:TextBox>
                                    </div>
                                    <asp:Button ID="btnFinalReset" runat="server" Text="Update Password" CssClass="btn-login" OnClick="btnFinalReset_Click" />
                                </asp:Panel>
                            </ContentTemplate>
                        </asp:UpdatePanel>
                        <div class="text-center mt-3">
                            <button type="button" class="btn btn-link btn-sm text-muted" data-dismiss="modal">Close</button>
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