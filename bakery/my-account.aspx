<%@ Page Title="My Account | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="my-account.aspx.cs" Inherits="bakery_my_account" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .account-header { background: linear-gradient(135deg, #ff4d6d, #ff758c); color: white; border-radius: 20px; padding: 30px; margin-bottom: 30px; }
        .nav-pills .nav-link.active { background: #ff4d6d; border-radius: 50px; color: #fff; }
        .order-card { border: none; border-radius: 15px; background: #fff; margin-bottom: 15px; box-shadow: 0 5px 15px rgba(0,0,0,0.05); transition: 0.3s; }
        .order-card:hover { transform: translateY(-3px); }
        .btn-custom { border-radius: 50px; font-size: 12px; font-weight: 600; padding: 8px 18px; transition: 0.3s; }
        .btn-complaint { border: 1.5px solid #dc3545; color: #dc3545; }
        .btn-complaint:hover { background: #dc3545; color: #fff; }
        .btn-review { border: 1.5px solid #ffc107; color: #856404; }
        .btn-review:hover { background: #ffc107; color: #000; }
        .submitted-text { font-size: 11px; color: #28a745; font-weight: bold; }
    </style>

    <div class="container py-4">
        <div class="account-header shadow-sm">
            <h2 class="font-weight-bold">Mere Orders 🥣</h2>
            <p class="mb-0">Total Orders: <strong><asp:Literal ID="litTotalOrders" runat="server"></asp:Literal></strong></p>
        </div>

        <ul class="nav nav-pills mb-4 justify-content-center" id="pills-tab" role="tablist">
            <li class="nav-item"><a class="nav-link active" data-toggle="pill" href="#live">Live Tracking</a></li>
            <li class="nav-item"><a class="nav-link" data-toggle="pill" href="#history">Past Orders</a></li>
        </ul>

        <div class="tab-content">
            <div class="tab-pane fade show active" id="live">
                <asp:Repeater ID="rptLiveOrders" runat="server">
                    <ItemTemplate>
                        <div class="card order-card p-3 border-0">
                            <div class="d-flex justify-content-between align-items-center flex-wrap">
                                <div>
                                    <h6 class="font-weight-bold mb-1">Order #<%# Eval("OrderID") %></h6>
                                    <span class="badge badge-warning rounded-pill px-3"><%# Eval("OrderStatus") %></span>
                                </div>
                                <a href='order-status.aspx?oid=<%# Eval("OrderID") %>' class="btn btn-danger btn-custom shadow-sm mt-2 mt-md-0">Track Status</a>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <div class="tab-pane fade" id="history">
                <asp:Repeater ID="rptHistory" runat="server">
                    <ItemTemplate>
                        <div class="card order-card p-3 border-0">
                            <div class="d-flex justify-content-between align-items-center flex-wrap">
                                <div>
                                    <h6 class="font-weight-bold mb-0">Order #<%# Eval("OrderID") %> - ₹<%# Eval("FinalGrandTotal") %></h6>
                                    <small class="text-muted"><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></small>
                                </div>
                                <div class="text-right">
                                    <asp:HyperLink ID="lnkComplaint" runat="server" 
                                        NavigateUrl='<%# "complaint.aspx?oid=" + Eval("OrderID") %>'
                                        Visible='<%# CanShowComplaint(Eval("OrderID")) %>'
                                        CssClass="btn btn-custom btn-complaint mr-1">Complaint</asp:HyperLink>

                                    <asp:HyperLink ID="lnkReview" runat="server" 
                                        NavigateUrl='<%# "review.aspx?oid=" + Eval("OrderID") %>'
                                        Visible='<%# CanShowReview(Eval("OrderID"), Eval("OrderStatus")) %>'
                                        CssClass="btn btn-custom btn-review">Review</asp:HyperLink>

                                    <div class="submitted-text mt-1">
                                        <%# (!CanShowComplaint(Eval("OrderID")) && !CanShowReview(Eval("OrderID"), Eval("OrderStatus"))) ? "Feedback Submitted ✓" : "" %>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</asp:Content>