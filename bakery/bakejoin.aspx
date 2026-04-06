<%@ Page Title="Join BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="BakeJoin.aspx.cs" Inherits="BakeJoin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        :root { --p-red: #ff4d6d; --p-dark: #1e293b; --p-bg: #f8fafc; }
        .auth-wrapper { display: flex; min-height: 85vh; align-items: center; justify-content: center; padding: 20px; }
        .auth-card { display: flex; width: 900px; background: #fff; border-radius: 30px; overflow: hidden; box-shadow: 0 25px 50px rgba(0,0,0,0.1); border: 1px solid #eee; }
        .auth-side { flex: 1; background: linear-gradient(135deg, #ff4d6d 0%, #c9184a 100%); padding: 40px; color: #fff; display: flex; flex-direction: column; justify-content: center; text-align: center; }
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
                <h1 style="font-size: 40px; font-weight: 800;">BakeLab 🥐</h1>
                <p>Join our sweet community and get fresh bakes delivered.</p>
                <div style="margin-top: 20px; font-size: 40px;">🥨🍩🍪</div>
            </div>
            <div class="auth-form-area">
                <asp:UpdatePanel ID="upReg" runat="server">
                    <ContentTemplate>
                        <div style="text-align: center; margin-bottom: 25px;">
                            <h2 style="font-weight: 800; color: var(--p-dark);">Create Account</h2>
                            <p style="color: #64748b;">It only takes a minute</p>
                        </div>
                        <asp:Label ID="lblMsg" runat="server" CssClass="d-block mb-3 text-center font-weight-bold"></asp:Label>
                        
                        <asp:Panel ID="pnlReg1" runat="server">
                            <asp:TextBox ID="txtRegName" runat="server" CssClass="p-input" placeholder="Full Name"></asp:TextBox>
                            <asp:TextBox ID="txtRegPhone" runat="server" CssClass="p-input" 
    placeholder="Mobile Number" MaxLength="10" 
    onkeypress="return event.charCode >= 48 && event.charCode <= 57" 
    onpaste="return false;">
</asp:TextBox>
                            <asp:TextBox ID="txtRegEmail" runat="server" CssClass="p-input" placeholder="Email Address"></asp:TextBox>
                            <asp:Button ID="btnRegSend" runat="server" Text="Verify & Register" CssClass="btn-bake-auth btn-red" OnClick="btnRegSend_Click" />
                            <div style="text-align: center; margin-top: 20px;">
                                <span style="color:#64748b;">Already a member?</span> 
                                <a href="BakeAccess.aspx" style="color:var(--p-red); font-weight:700; text-decoration:none;">Login here</a>
                            </div>
                        </asp:Panel>

                        <asp:Panel ID="pnlReg2" runat="server" Visible="false">
                            <asp:TextBox ID="txtRegOtp" runat="server" CssClass="p-input" placeholder="Enter 6-digit OTP" style="text-align:center; letter-spacing:8px; font-size:22px; font-weight:bold;"></asp:TextBox>
                            <asp:Button ID="btnRegVerify" runat="server" Text="Complete Registration" CssClass="btn-bake-auth btn-dark" OnClick="btnRegVerify_Click" />
                        </asp:Panel>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </div>
        </div>
    </div>
</asp:Content>