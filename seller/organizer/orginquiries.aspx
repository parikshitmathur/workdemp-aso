<%@ Page Title="New Event Inquiries | BakeLab" Language="C#" MasterPageFile="~/seller/organizer/organizer.master" AutoEventWireup="true" CodeFile="orginquiries.aspx.cs" Inherits="seller_organizer_orginquiries" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .inquiry-card { background: #fff; border-radius: 15px; border: none; box-shadow: 0 5px 15px rgba(0,0,0,0.05); margin-bottom: 20px; transition: 0.3s; overflow: hidden; }
        .inquiry-card:hover { transform: translateY(-3px); box-shadow: 0 10px 25px rgba(0,0,0,0.1); }
        .ref-img { width: 100%; height: 180px; object-fit: cover; border-radius: 10px; }
        .status-badge { font-size: 11px; padding: 5px 12px; border-radius: 50px; font-weight: 700; }
        .btn-reply { background: #1a237e; color: white; border-radius: 50px; font-weight: 700; font-size: 13px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h3 class="font-weight-bold"><i class="fas fa-envelope-open-text mr-2 text-primary"></i> Event Inquiries</h3>
        <asp:Label ID="lblCount" runat="server" CssClass="badge badge-primary p-2"></asp:Label>
    </div>

    <div class="row">
        <asp:Repeater ID="rptInquiries" runat="server">
            <ItemTemplate>
                <div class="col-md-6 col-lg-4">
                    <div class="inquiry-card p-3">
                        <img src='<%# "../../" + Eval("ReferenceImage") %>' class="ref-img mb-3" onerror="this.src='../../assets/no-image.png';" />
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <h6 class="font-weight-bold mb-0 text-dark"><%# Eval("CustomerName") %></h6>
                            <span class="status-badge badge-warning text-dark"><%# Eval("Status") %></span>
                        </div>
                        <p class="small text-muted mb-3" style="height: 60px; overflow: hidden;">
                            <%# Eval("CustomDescription").ToString().Replace("\n", "<br/>") %>
                        </p>
                        <div class="border-top pt-3 d-flex justify-content-between align-items-center">
                            <span class="small font-weight-bold text-primary"><i class="far fa-clock"></i> <%# Eval("CreatedAt", "{0:dd MMM}") %></span>
                            <a href='<%# "OrgChat.aspx?rid=" + Eval("RequestID") %>' class="btn btn-reply px-4">Reply <i class="fas fa-paper-plane ml-1"></i></a>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="text-center p-5">
        <i class="fas fa-folder-open fa-3x text-muted mb-3"></i>
        <h5 class="text-muted">No new inquiries yet.</h5>
    </asp:Panel>
</asp:Content>