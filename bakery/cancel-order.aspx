<%@ Page Title="Cancel Order" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="cancel-order.aspx.cs" Inherits="bakery_cancel_order" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container py-5">
        <div class="row justify-content-center">
            <div class="col-md-5">
                <div class="card shadow-lg border-0 rounded-lg p-4 text-center">
                    <h2 class="font-weight-bold text-danger">Cancel Order?</h2>
                    <p class="text-muted">Bhai, cake cancel karoge toh mithaas kaise badhegi?</p>
                    <hr />
                    <div class="text-left">
                        <label class="small font-weight-bold">REASON FOR CANCELLATION</label>
                        <asp:DropDownList ID="ddlReason" runat="server" CssClass="form-control mb-3 bg-light border-0">
                            <asp:ListItem Text="-- Select Reason --" Value=""></asp:ListItem>
                            <asp:ListItem Text="Ordered by mistake" Value="Mistake"></asp:ListItem>
                            <asp:ListItem Text="Found better price" Value="Price"></asp:ListItem>
                            <asp:ListItem Text="Delivery time too long" Value="Late"></asp:ListItem>
                        </asp:DropDownList>
                        
                        <label class="small font-weight-bold">EXTRA NOTE (OPTIONAL)</label>
                        <asp:TextBox ID="txtNote" runat="server" CssClass="form-control mb-4 bg-light border-0" placeholder="Kuch aur batana chahenge?"></asp:TextBox>
                    </div>
                    <asp:Button ID="btnConfirm" runat="server" Text="Confirm Cancellation" CssClass="btn btn-danger btn-block rounded-pill py-2" OnClick="btnConfirm_Click" />
                    <a href="order-status.aspx?oid=<%= Request.QueryString["oid"] %>" class="btn btn-link text-muted mt-2">No, Take Me Back</a>
                </div>
            </div>
        </div>
    </div>
</asp:Content>