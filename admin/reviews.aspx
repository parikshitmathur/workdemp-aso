<%@ Page Title="Admin | Reviews" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="Reviews.aspx.cs" Inherits="admin_Reviews" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        body { background-color: #f8f9fa; }
        .page-header { background: #fff; padding: 20px; border-radius: 15px; margin-bottom: 30px; border: 1px solid #edeef0; }
        .review-card { background: #fff; border-radius: 20px; border: 1px solid #f0f1f3; padding: 20px; margin-bottom: 20px; transition: 0.3s; height: 100%; position: relative; }
        .review-card:hover { box-shadow: 0 10px 30px rgba(0,0,0,0.05); border-color: #4f46e5; }
        
        .star-filled { color: #ffc107; font-size: 13px; }
        .star-empty { color: #e2e8f0; font-size: 13px; }
        
        .product-strip { background: #f8fafc; border-radius: 12px; padding: 12px; display: flex; align-items: center; margin-bottom: 15px; }
        .product-img { width: 50px; height: 50px; border-radius: 10px; object-fit: cover; margin-right: 12px; border: 2px solid #fff; }
        
        .cust-info { display: flex; align-items: center; margin-bottom: 15px; }
        .avatar { width: 35px; height: 35px; border-radius: 10px; background: #4f46e5; color: #fff; display: flex; align-items: center; justify-content: center; font-weight: 700; margin-right: 10px; font-size: 14px; }
        
        .bakery-tag { font-size: 10px; background: #eef2ff; color: #4f46e5; padding: 3px 8px; border-radius: 6px; font-weight: 700; text-transform: uppercase; }
        .review-text { font-size: 13px; color: #64748b; line-height: 1.6; font-style: italic; position: relative; padding-left: 15px; border-left: 3px solid #e2e8f0; }
        
        .search-input { border-radius: 12px !important; border: 1px solid #e2e8f0; padding: 10px 15px; }
        .btn-delete { color: #f43f5e; opacity: 0.6; transition: 0.3s; border:none; background:none; }
        .btn-delete:hover { opacity: 1; color: #e11d48; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid py-4">
        <div class="page-header d-flex justify-content-between align-items-center flex-wrap">
            <div>
                <h4 class="fw-bold mb-1">Customer Reviews</h4>
                <p class="text-muted small mb-0">What people are saying about your bakers.</p>
            </div>
            <div class="d-flex gap-2">
                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control search-input" placeholder="Search product or bakery..." AutoPostBack="true" OnTextChanged="BindReviews"></asp:TextBox>
                <asp:DropDownList ID="ddlRating" runat="server" CssClass="form-select border-radius-12" style="border-radius:12px;" AutoPostBack="true" OnSelectedIndexChanged="BindReviews">
                    <asp:ListItem Text="All Ratings" Value="0"></asp:ListItem>
                    <asp:ListItem Value="5">5 Stars</asp:ListItem>
                    <asp:ListItem Value="4">4 Stars</asp:ListItem>
                    <asp:ListItem Value="3">3 Stars</asp:ListItem>
                    <asp:ListItem Value="2">2 Stars</asp:ListItem>
                    <asp:ListItem Value="1">1 Star</asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>

        <div class="row">
            <asp:Repeater ID="rptReviews" runat="server">
                <ItemTemplate>
                    <div class="col-xl-4 col-md-6 mb-4">
                        <div class="review-card">
                            <div class="d-flex justify-content-between align-items-start mb-3">
                                <div class="cust-info">
                                    <div class="avatar"><%# Eval("CustomerName").ToString().Substring(0,1).ToUpper() %></div>
                                    <div>
                                        <div class="fw-bold text-dark small"><%# Eval("CustomerName") %></div>
                                        <div class="text-muted small" style="font-size:10px;"><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></div>
                                    </div>
                                </div>
                                <div><%# GetStars(Eval("Rating")) %></div>
                            </div>

                            <div class="product-strip">
                                <img src='<%# GetImageUrl(Eval("ProductImage")) %>' class="product-img" />
                                <div style="flex:1;">
                                    <div class="fw-bold text-dark" style="font-size:12px; line-height:1.2;"><%# Eval("ProductName") %></div>
                                    <span class="bakery-tag"><%# Eval("ShopName") %></span>
                                </div>
                            </div>

                            <div class="review-text mt-3">
                                "<%# Eval("ReviewText") %>"
                            </div>
                            
                            <div class="mt-3 pt-3 border-top d-flex justify-content-between align-items-center">
                                <small class="text-muted">Order ID: #<%# Eval("OrderID") %></small>
                                <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-delete" CommandName="Delete" CommandArgument='<%# Eval("ReviewID") %>' OnClientClick="return confirm('Pakka delete karna hai?');">
                                    <i class="fas fa-trash-alt"></i>
                                </asp:LinkButton>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <div id="divEmpty" runat="server" visible="false" class="text-center py-5">
            <h5 class="text-muted mt-3">No reviews found!</h5>
        </div>
    </div>
</asp:Content>