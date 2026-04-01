<%@ Page Title="Today's Cancelled Orders | Seller" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="cancelled-orders.aspx.cs" Inherits="seller_cancelled_orders" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .cancel-card { border-left: 5px solid #dc3545; border-radius: 15px; background: #fff; transition: 0.3s; position: relative; }
        .cancel-card:hover { transform: translateY(-3px); box-shadow: 0 10px 20px rgba(0,0,0,0.1); }
        .filter-section { background: #f8f9fa; border-radius: 15px; padding: 20px; margin-bottom: 30px; border: 1px solid #eee; }
        .reason-badge { background: #fff0f0; color: #dc3545; font-weight: bold; padding: 5px 12px; border-radius: 50px; font-size: 11px; text-transform: uppercase; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container py-4">
        
        <div class="filter-section shadow-sm">
            <div class="row align-items-center">
                <div class="col-md-6">
                    <h4 class="font-weight-bold mb-1">Cancelled Orders</h4>
                    <p class="text-muted small mb-0">By default showing today's cancellations</p>
                </div>
                <div class="col-md-4">
                    <label class="small font-weight-bold">Select Date:</label>
                    <asp:TextBox ID="txtFilterDate" runat="server" TextMode="Date" CssClass="form-control rounded-pill"></asp:TextBox>
                </div>
                <div class="col-md-2 mt-4">
                    <asp:Button ID="btnFilter" runat="server" Text="Filter" CssClass="btn btn-danger btn-block rounded-pill" OnClick="btnFilter_Click" />
                </div>
            </div>
        </div>

        <div class="d-flex justify-content-between align-items-center mb-4 px-2">
            <h5 class="font-weight-bold text-dark"><asp:Literal ID="litDisplayDate" runat="server"></asp:Literal></h5>
            <span class="badge badge-danger p-2 px-3 shadow-sm">Total: <asp:Literal ID="litCount" runat="server">0</asp:Literal></span>
        </div>

        <div class="row">
            <asp:Repeater ID="rptCancelledOrders" runat="server">
                <ItemTemplate>
                    <div class="col-md-6 mb-3">
                        <div class="card cancel-card p-3 shadow-sm border-0">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <h6 class="font-weight-bold mb-1">Order #<%# Eval("OrderID") %></h6>
                                    <p class="small mb-1 text-muted"><i class="fa fa-user mr-1"></i> <%# Eval("CustomerName") %></p>
                                    <small class="text-muted"><i class="fa fa-clock mr-1"></i> <%# Eval("CreatedAt", "{0:hh:mm tt}") %></small>
                                </div>
                                <span class="reason-badge"><%# Eval("CancelReason") %></span>
                            </div>
                            <hr class="my-2" />
                            <div class="bg-light p-2 rounded">
                                <small><strong>Note:</strong> <%# string.IsNullOrEmpty(Eval("CancelNote").ToString()) ? "No details provided" : Eval("CancelNote") %></small>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <asp:Panel ID="pnlNoData" runat="server" Visible="false" CssClass="text-center py-5">
            <i class="fa fa-calendar-check fa-4x text-muted mb-3"></i>
            <h4 class="text-muted">Is tareekh ko koi cancellation nahi hai!</h4>
        </asp:Panel>
    </div>
</asp:Content>