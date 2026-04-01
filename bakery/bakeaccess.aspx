<%@ Page Title="BakeLab Access" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="BakeAccess.aspx.cs" Inherits="BakeAccess" %>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        :root { --p-red: #ff4d6d; --p-dark: #1e293b; --p-bg: #f8fafc; }
        .auth-wrapper { display: flex; min-height: 85vh; align-items: center; justify-content: center; padding: 20px; }
        .auth-card { display: flex; width: 900px; background: #fff; border-radius: 30px; overflow: hidden; box-shadow: 0 25px 50px rgba(0,0,0,0.1); border: 1px solid #eee; }
        .auth-side { flex: 1; background: linear-gradient(135deg, #1e293b 0%, #334155 100%); padding: 40px; color: #fff; display: flex; flex-direction: column; justify-content: center; text-align: center; }
        .auth-form-area { flex: 1.2; padding: 50px; background: #fff; }
        .p-input { width: 100%; padding: 14px; margin-bottom: 12px; border-radius: 12px; border: 2px solid #f1f5f9; background: #f8fafc; outline: none; transition: 0.3s; }
        .p-input:focus { border-color: var(--p-red); background: #fff; }
        .btn-bake-auth { width: 100%; padding: 14px; border-radius: 12px; border: none; font-size: 16px; font-weight: 700; text-transform: uppercase; cursor: pointer; transition: 0.3s; margin-top: 10px; }
        .btn-red { background: var(--p-red); color: #fff; box-shadow: 0 8px 20px rgba(255, 77, 109, 0.3); }
        .btn-dark { background: var(--p-dark); color: #fff; }
        @media (max-width: 850px) { .auth-side { display: none; } .auth-card { width: 450px; } }
    </style>

    <div class="auth-wrapper">
        <div class="auth-card">
            <div class="auth-side">
                <h1 style="font-size: 40px; font-weight: 800;">Welcome Back! ✨</h1>
                <p>Log in to access your fresh bakes and orders.</p>
                <div style="margin-top: 20px; font-size: 40px;">🧁🥯🍰</div>
            </div>
            <div class="auth-form-area">
                <asp:UpdatePanel ID="upLogin" runat="server">
                    <ContentTemplate>
                        <div style="text-align: center; margin-bottom: 25px;">
                            <h2 style="font-weight: 800; color: var(--p-dark);">Login</h2>
                            <p style="color: #64748b;">Enter email to get OTP</p>
                        </div>
                        <asp:Label ID="lblLogMsg" runat="server" CssClass="d-block mb-3 text-center font-weight-bold"></asp:Label>
                        
                        <asp:Panel ID="pnlLog1" runat="server">
                            <asp:TextBox ID="txtLogEmail" runat="server" CssClass="p-input" placeholder="Registered Email"></asp:TextBox>
                            <asp:Button ID="btnLogSend" runat="server" Text="Get Login OTP" CssClass="btn-bake-auth btn-red" OnClick="btnLogSend_Click" />
                            <div style="text-align: center; margin-top: 20px;">
                                <span style="color:#64748b;">New here?</span> 
                                <a href="BakeJoin.aspx" style="color:var(--p-red); font-weight:700; text-decoration:none;">Register Now</a>
                            </div>
                        </asp:Panel>

                        <asp:Panel ID="pnlLog2" runat="server" Visible="false">
                            <asp:TextBox ID="txtLogOtp" runat="server" CssClass="p-input" placeholder="Enter OTP" style="text-align:center; letter-spacing:8px; font-size:22px; font-weight:bold;"></asp:TextBox>
                            <asp:Button ID="btnLogVerify" runat="server" Text="Verify & Login" CssClass="btn-bake-auth btn-dark" OnClick="btnLogVerify_Click" />
                        </asp:Panel>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>
    </div>
</asp:Content>