<%@ Page Title="Customer Reviews" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="seereviews.aspx.cs" Inherits="seller_seereviews" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        :root { --archi-pink: #d63384; --archi-bg: #f8f9fa; }
        .summary-card {
            background: #fff; padding: 30px; border-radius: 25px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.05); margin-bottom: 30px;
            display: flex; align-items: center; gap: 30px;
            border: 1px solid rgba(214, 51, 132, 0.1);
        }
        .avg-circle {
            width: 90px; height: 90px; border-radius: 50%;
            background: linear-gradient(135deg, var(--archi-pink), #b91d73); 
            color: #fff; display: flex; flex-direction: column; 
            justify-content: center; align-items: center; font-weight: 800;
            box-shadow: 0 10px 20px rgba(214, 51, 132, 0.3);
        }
        .review-card {
            background: #fff; padding: 25px; border-radius: 20px; 
            margin-bottom: 20px; border-left: 6px solid var(--archi-pink);
            transition: 0.3s; box-shadow: 0 5px 15px rgba(0,0,0,0.02);
        }
        .review-card:hover { transform: translateY(-5px); box-shadow: 0 12px 25px rgba(0,0,0,0.06); }
        .star-active { color: #ffc107; font-size: 14px; }
        .star-inactive { color: #e4e5e9; font-size: 14px; }
        .product-tag { 
            background: #fff0f6; color: var(--archi-pink); 
            padding: 5px 15px; border-radius: 50px; font-size: 12px; font-weight: 700;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid py-4">
        <div class="summary-card animate__animated animate__fadeInDown">
            <div class="avg-circle">
                <h2 class="mb-0"><asp:Label ID="lblAvgRating" runat="server">0.0</asp:Label></h2>
                <small style="font-size:10px; letter-spacing:1px;">STARS</small>
            </div>
            <div>
                <h4 class="font-weight-bold mb-1">Customer Love Meter</h4>
                <p class="text-muted mb-0">You have received <span class="text-dark font-weight-bold"><asp:Label ID="lblTotalReviews" runat="server">0</asp:Label></span> reviews so far.</p>
            </div>
        </div>

        <h5 class="font-weight-bold mb-4 text-dark"><i class="fas fa-comments mr-2 text-pink"></i> Recent Feedback</h5>

        <div class="row">
            <asp:Repeater ID="rptReviews" runat="server">
                <ItemTemplate>
                    <div class="col-12">
                        <div class="review-card">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <div class="d-flex align-items-center">
                                    <img src='<%# "https://ui-avatars.com/api/?name=" + Eval("CustomerName") + "&background=random&bold=true" %>' 
                                         class="rounded-circle shadow-sm mr-3" width="50">
                                    <div>
                                        <h6 class="font-weight-bold mb-0 text-dark"><%# Eval("CustomerName") %></h6>
                                        <small class="text-muted"><i class="far fa-clock mr-1"></i><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></small>
                                    </div>
                                </div>
                                <span class="product-tag shadow-sm"><i class="fas fa-birthday-cake mr-1"></i><%# Eval("ProductName") %></span>
                            </div>
                            <div class="mb-3">
                                <%# GetStars(Eval("Rating")) %>
                            </div>
                            <p class="text-secondary mb-0" style="font-size: 15px; line-height: 1.7; font-style: italic;">
                                "<%# Eval("ReviewText") %>"
                            </p>
                        </div>
                    </div>
                </ItemTemplate>
                <FooterTemplate>
                    <asp:Panel ID="pnlNoData" runat="server" Visible='<%# rptReviews.Items.Count == 0 %>' CssClass="text-center py-5">
                        <i class="fas fa-comment-slash fa-3x text-light mb-3"></i>
                        <h4 class="text-muted">Abhi tak koi review nahi aaya bhai!</h4>
                        <p class="small text-muted">Aache cakes banao, reviews khud chalke aayenge.</p>
                    </asp:Panel>
                </FooterTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>