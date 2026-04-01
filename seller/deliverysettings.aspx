<%@ Page Title="Delivery Settings" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="deliverysettings.aspx.cs" Inherits="deliverysettings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container py-5">
        <div class="card shadow-sm border-0" style="border-radius:25px;">
            <div class="card-body p-5">
                <h3 class="font-weight-bold mb-4">Delivery Configuration 🚚</h3>
                <hr />
                
                <div class="row">
                    <div class="col-md-6 mb-4">
                        <label class="font-weight-bold">Delivery Service Status</label>
                        <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-control custom-select">
                            <asp:ListItem Value="1">Active (I am providing delivery)</asp:ListItem>
                            <asp:ListItem Value="0">Inactive (Takeaway Only)</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                </div>

                <div class="row">
                    <div class="col-md-6 mb-4">
                        <label class="font-weight-bold">Max Delivery Distance (in KM)</label>
                        <asp:TextBox ID="txtRadius" runat="server" TextMode="Number" CssClass="form-control" placeholder="e.g. 5"></asp:TextBox>
                        <small class="text-muted">How far can you deliver from your shop?</small>
                    </div>
                    <div class="col-md-6 mb-4">
                        <label class="font-weight-bold">Flat Delivery Charge (₹)</label>
                        <asp:TextBox ID="txtCharge" runat="server" CssClass="form-control" placeholder="e.g. 40"></asp:TextBox>
                        <small class="text-muted">This amount will be added to customer's cart.</small>
                    </div>
                </div>

                <asp:Button ID="btnSaveSettings" runat="server" Text="Save Delivery Rules 🚀" 
                    CssClass="btn btn-danger px-5 py-3 rounded-pill font-weight-bold" OnClick="btnSaveSettings_Click" />
                
                <div class="mt-3">
                    <asp:Label ID="lblMsg" runat="server" CssClass="font-weight-bold"></asp:Label>
                </div>
            </div>
        </div>
    </div>
</asp:Content>