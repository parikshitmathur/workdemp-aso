<%@ Page Title="Give Review | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="review.aspx.cs" Inherits="bakery_review" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .review-card { background: #fff; border-radius: 25px; padding: 40px; box-shadow: 0 15px 40px rgba(0,0,0,0.1); max-width: 450px; margin: 50px auto; text-align: center; border: 1px solid #eee; }
        .product-img-circle { width: 120px; height: 120px; border-radius: 50%; object-fit: cover; border: 4px solid #ff4d6d; padding: 3px; margin-bottom: 20px; box-shadow: 0 5px 15px rgba(0,0,0,0.1); }
        
        /* Star Rating - Guaranteed to Click */
        .star-rating { display: flex; flex-direction: row-reverse; justify-content: center; margin: 20px 0; }
        .star-rating input { display: none; }
        .star-rating label { font-size: 45px; color: #ddd; cursor: pointer; transition: 0.2s; margin: 0 5px; }
        .star-rating label:before { content: '\2605'; }
        .star-rating input:checked ~ label { color: #ffc107; }
        .star-rating label:hover, .star-rating label:hover ~ label { color: #ffc107; }

        .btn-submit { background: #ff4d6d; color: white !important; border: none; border-radius: 50px; padding: 15px; width: 100%; font-weight: 700; margin-top: 25px; cursor: pointer; border: none; }
        .btn-submit:hover { background: #e63958; transform: translateY(-2px); }
    </style>

    <div class="container">
        <div class="review-card">
            <h3 class="font-weight-bold">Kaisa laga Cake? ⭐</h3>
            <p class="text-muted small">Aapka review hamare liye makkhan jaisa hai!</p>
            
            <img src='<%= GetProductImage() %>' class="product-img-circle" onerror="this.src='https://via.placeholder.com/120?text=Bakery'" />
            <h5 class="font-weight-bold text-dark"><asp:Literal ID="litProdName" runat="server"></asp:Literal></h5>

            <div class="star-rating">
                <input type="radio" name="rating_val" id="s5" value="5" /><label for="s5"></label>
                <input type="radio" name="rating_val" id="s4" value="4" /><label for="s4"></label>
                <input type="radio" name="rating_val" id="s3" value="3" /><label for="s3"></label>
                <input type="radio" name="rating_val" id="s2" value="2" /><label for="s2"></label>
                <input type="radio" name="rating_val" id="s1" value="1" /><label for="s1"></label>
            </div>

            <div class="text-left mt-3">
                <label class="small font-weight-bold">KUCH LIKHNA CHAHTE HAIN?</label>
                <asp:TextBox ID="txtReview" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control border-0 bg-light rounded" placeholder="Taste, Quality, Delivery..."></asp:TextBox>
            </div>

            <asp:Button ID="btnSubmitReview" runat="server" Text="Submit My Review" CssClass="btn-submit shadow" OnClick="btnSubmitReview_Click" />
        </div>
    </div>
</asp:Content>