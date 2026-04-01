<%@ Page Title="My Cart | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="cart.aspx.cs" Inherits="bakery_cart" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" Runat="Server">

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

<style>
    :root {
        --primary: #ff4d6d;
        --secondary: #2b2d42;
        --bg: #f8f9fa;
        --white: #ffffff;
    }

    body {
        background-color: var(--bg);
        font-family: 'Poppins', sans-serif;
    }

    .cart-wrapper {
        max-width: 1000px;
        margin: 40px auto;
        padding: 0 15px;
    }

    .cart-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 25px;
    }

    .cart-header h2 {
        font-weight: 700;
        color: var(--secondary);
        margin: 0;
    }

    .cart-card {
        background: var(--white);
        border-radius: 20px;
        box-shadow: 0 10px 30px rgba(0,0,0,0.05);
        padding: 20px;
        margin-bottom: 20px;
    }

    .cart-item {
        display: grid;
        grid-template-columns: 120px 1fr auto;
        gap: 20px;
        align-items: center;
        border-bottom: 1px solid #eee;
        padding: 20px 0;
        transition: transform 0.3s ease;
    }

    .cart-item:last-child { border-bottom: none; }

    .cart-item:hover { transform: scale(1.01); }

    .cart-item img {
        width: 120px;
        height: 120px;
        object-fit: cover;
        border-radius: 15px;
        box-shadow: 0 5px 15px rgba(0,0,0,0.1);
    }

    .cart-details h4 {
        margin: 0 0 5px 0;
        font-weight: 600;
        color: var(--secondary);
    }

    .shop-tag {
        font-size: 0.8rem;
        color: var(--primary);
        background: #fff0f3;
        padding: 2px 10px;
        border-radius: 50px;
        font-weight: 500;
    }

    .price-tag {
        font-size: 1.1rem;
        font-weight: 700;
        color: #333;
        margin-top: 10px;
    }

    .cart-actions {
        display: flex;
        flex-direction: column;
        align-items: flex-end;
        gap: 10px;
    }

    .qty-group {
        display: flex;
        align-items: center;
        background: #f1f3f5;
        border-radius: 10px;
        padding: 5px 10px;
    }

    .qty-box {
        width: 45px !important;
        border: none !important;
        background: transparent !important;
        text-align: center;
        font-weight: 700;
        font-size: 1rem;
    }

    .btn-action-group {
        display: flex;
        gap: 8px;
    }

    .btn-custom {
        padding: 8px 15px;
        border-radius: 10px;
        font-size: 0.85rem;
        font-weight: 600;
        transition: 0.3s;
        border: none;
        cursor: pointer;
    }

    .btn-update {
        background: #e9ecef;
        color: #495057;
    }

    .btn-update:hover { background: #dee2e6; color: #000; }

    .btn-remove {
        background: #ffe3e3;
        color: #fa5252;
    }

    .btn-remove:hover { background: #fa5252; color: #fff; }

    .item-total-text {
        font-weight: 700;
        color: var(--primary);
        font-size: 1.1rem;
    }

    .summary-section {
        background: var(--secondary);
        color: #fff;
        border-radius: 20px;
        padding: 30px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-top: 30px;
        box-shadow: 0 15px 35px rgba(43, 45, 66, 0.2);
    }

    .grand-total h3 { margin: 0; font-weight: 300; }
    .grand-total span { font-weight: 700; font-size: 2rem; color: var(--primary); }

    .checkout-btn {
        background: var(--primary);
        color: #fff;
        padding: 15px 40px;
        border-radius: 15px;
        border: none;
        font-weight: 700;
        font-size: 1.1rem;
        cursor: pointer;
        transition: 0.3s ease;
        text-transform: uppercase;
        letter-spacing: 1px;
    }

    .checkout-btn:hover {
        background: #ff758f;
        transform: translateY(-3px);
        box-shadow: 0 10px 20px rgba(255, 77, 109, 0.4);
    }

    /* Responsive adjustments */
    @media (max-width: 768px) {
        .cart-item {
            grid-template-columns: 1fr;
            text-align: center;
        }
        .cart-item img { margin: 0 auto; width: 100%; height: 200px; }
        .cart-actions { align-items: center; }
        .summary-section {
            flex-direction: column;
            gap: 20px;
            text-align: center;
        }
        .grand-total span { font-size: 1.5rem; }
    }
</style>

<div class="cart-wrapper">
    <div class="cart-header">
        <h2><i class="fa-solid fa-cart-shopping me-2 text-primary"></i>My Cart</h2>
        <a href="index.aspx" style="text-decoration:none; color:var(--primary); font-weight:600;">
            <i class="fa-solid fa-plus-circle me-1"></i> Add More Items
        </a>
    </div>

    <div class="cart-card">
        <asp:Repeater ID="rptCart" runat="server" OnItemCommand="rptCart_ItemCommand">
            <ItemTemplate>
                <div class="cart-item">
                    <img src='<%# ResolveUrl("~/" + Eval("ProductImage")) %>' alt="Cake" />

                    <div class="cart-details">
                        <span class="shop-tag"><i class="fa-solid fa-shop me-1"></i><%# Eval("ShopName") %></span>
                        <h4 class="mt-2"><%# Eval("ProductName") %></h4>
                        <div class="price-tag text-muted">₹ <%# Eval("Price") %> <small style="font-size:0.7rem;">/ unit</small></div>
                    </div>

                    <div class="cart-actions">
                        <div class="qty-group">
                            <small class="me-2 fw-bold text-muted">Qty:</small>
                            <asp:TextBox ID="txtQty" runat="server" CssClass="qty-box" Text='<%# Eval("Qty") %>'></asp:TextBox>
                        </div>

                        <div class="btn-action-group">
                            <asp:LinkButton ID="btnUpdate" runat="server" 
                                CommandName="update" 
                                CommandArgument='<%# Eval("CartID") %>' 
                                CssClass="btn-custom btn-update">
                                <i class="fa-solid fa-rotate me-1"></i>Update
                            </asp:LinkButton>

                            <asp:LinkButton ID="btnDelete" runat="server" 
                                CommandName="delete" 
                                CommandArgument='<%# Eval("CartID") %>' 
                                CssClass="btn-custom btn-remove">
                                <i class="fa-solid fa-trash-can me-1"></i>Remove
                            </asp:LinkButton>
                        </div>
                        
                        <div class="item-total-text mt-2">
                            ₹ <%# Eval("ItemTotal") %>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <div class="summary-section">
        <div class="grand-total">
            <h3>Total Amount to Pay</h3>
            <span>₹ <asp:Label ID="lblTotal" runat="server"></asp:Label></span>
        </div>

        <asp:LinkButton ID="btnCheckout" runat="server" CssClass="checkout-btn" OnClick="btnCheckout_Click">
            Checkout Now <i class="fa-solid fa-arrow-right ms-2"></i>
        </asp:LinkButton>
    </div>
</div>

</asp:Content>