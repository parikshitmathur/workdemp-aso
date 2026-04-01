<%@ Page Title="Search Results | BakeLab" Language="C#" MasterPageFile="MasterPage.master" AutoEventWireup="true" CodeFile="search.aspx.cs" Inherits="Search" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        /* Premium Search Page Styles */
        .search-header { background: linear-gradient(135deg, rgba(255,77,109,0.05), rgba(26,35,126,0.05)); padding: 40px 20px; border-radius: 25px; margin-bottom: 30px; text-align: center; }
        .search-title { font-weight: 800; color: var(--text-main); font-size: 28px; }
        .search-term { color: var(--p-red); text-decoration: underline; text-decoration-color: rgba(255,77,109,0.3); text-decoration-thickness: 4px; }
        .section-title { font-weight: 800; margin-bottom: 20px; font-size: 20px; display: flex; align-items: center; gap: 10px; }
        
        .product-card { background: var(--bg-card); border-radius: 20px; overflow: hidden; box-shadow: 0 5px 20px rgba(0,0,0,0.04); border: 1px solid var(--border-color); transition: all 0.3s ease; height: 100%; display: flex; flex-direction: column; }
        .product-card:hover { transform: translateY(-5px); box-shadow: 0 15px 35px rgba(0,0,0,0.1); border-color: rgba(255,77,109,0.2); }
        .p-img-box { position: relative; height: 200px; width: 100%; overflow: hidden; background: #f8f9fa; }
        .p-img { width: 100%; height: 100%; object-fit: cover; transition: 0.5s; }
        .product-card:hover .p-img { transform: scale(1.08); }
        .p-veg-badge { position: absolute; top: 15px; right: 15px; background: white; padding: 4px; border-radius: 6px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); z-index: 10; }
        
        .p-info { padding: 20px; flex-grow: 1; display: flex; flex-direction: column; justify-content: space-between; }
        .p-name { font-weight: 800; font-size: 16px; margin-bottom: 5px; color: var(--text-main); }
        .p-desc { font-size: 12px; color: var(--text-muted); display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; margin-bottom: 15px; }
        .p-price { font-weight: 800; font-size: 18px; color: var(--text-main); }
        .btn-view { background: rgba(255,77,109,0.1); color: var(--p-red); border: none; border-radius: 12px; padding: 8px 15px; font-weight: 700; font-size: 13px; transition: 0.3s; width: 100%; text-align: center; display: inline-block; text-decoration: none; }
        .btn-view:hover { background: var(--p-red); color: white; text-decoration: none; }

        .bakery-card { background: var(--bg-card); border-radius: 16px; padding: 20px; display: flex; align-items: center; gap: 15px; border: 1px solid var(--border-color); transition: 0.3s; text-decoration: none !important; color: var(--text-main); }
        .bakery-card:hover { border-color: var(--p-red); background: rgba(255,77,109,0.03); transform: translateX(5px); }
        .bakery-img { width: 60px; height: 60px; border-radius: 50%; object-fit: cover; background: #f8f9fa; }

        .empty-state { text-align: center; padding: 60px 20px; }
        .empty-icon { font-size: 60px; color: #ddd; margin-bottom: 20px; }
    </style>

    <div class="container py-4">
        
        <div class="search-header">
            <h2 class="search-title">Search Results for "<span class="search-term"><asp:Literal ID="litSearchTerm" runat="server"></asp:Literal></span>"</h2>
            <p class="text-muted mt-2 mb-0">We found <asp:Literal ID="litCount" runat="server" Text="0"></asp:Literal> items matching your craving.</p>
        </div>

        <asp:Panel ID="pnlNoResults" runat="server" Visible="false" CssClass="empty-state">
            <i class="fas fa-search-minus empty-icon"></i>
            <h4 class="font-weight-bold">No Cakes or Bakeries Found!</h4>
            <p class="text-muted">Try searching for something else like "Chocolate", "Red Velvet", or a bakery name.</p>
            <a href="index.aspx" class="btn btn-dark rounded-pill px-4 mt-3 font-weight-bold" style="background:var(--p-red); border:none;">Explore Menu</a>
        </asp:Panel>

        <asp:Panel ID="pnlResults" runat="server">
            
            <asp:PlaceHolder ID="phBakeries" runat="server" Visible="false">
                <h4 class="section-title"><i class="fas fa-store text-danger"></i> Bakeries & Shops</h4>
                <div class="row mb-5">
                    <asp:Repeater ID="rptBakeries" runat="server">
                        <ItemTemplate>
                            <div class="col-lg-4 col-md-6 mb-3">
                                <a href='BakeryDetails.aspx?sid=<%# Eval("SellerID") %>' class="bakery-card">
                                    <img src='<%# FormatImage(Eval("ProfileImage"), "shop") %>' class="bakery-img" />
                                    <div>
                                        <div style="font-weight: 800; font-size: 16px;"><%# Eval("ShopName") %></div>
                                        <div style="font-size: 12px; color: var(--text-muted);"><i class="fas fa-map-marker-alt mr-1"></i> <%# Eval("City") %></div>
                                    </div>
                                    <i class="fas fa-chevron-right ml-auto text-muted"></i>
                                </a>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </asp:PlaceHolder>

            <asp:PlaceHolder ID="phProducts" runat="server" Visible="false">
                <h4 class="section-title"><i class="fas fa-cake-candles text-danger"></i> Delicious Cakes</h4>
                <div class="row">
                    <asp:Repeater ID="rptProducts" runat="server">
                        <ItemTemplate>
                            <div class="col-lg-3 col-md-4 col-sm-6 mb-4">
                                <div class="product-card">
                                    <div class="p-img-box">
                                        <div class="p-veg-badge">
                                            <img src='<%# Convert.ToBoolean(Eval("IsVeg")) ? "https://img.icons8.com/color/48/000000/vegetarian-food-symbol.png" : "https://img.icons8.com/color/48/000000/non-vegetarian-food-symbol.png" %>' style="width:16px;" />
                                        </div>
                                        <img src='<%# FormatImage(Eval("ProductImage"), "cake") %>' class="p-img" />
                                    </div>
                                    <div class="p-info">
                                        <div>
                                            <div class="p-name"><%# Eval("ProductName") %></div>
                                            <div class="p-desc" title='<%# Eval("Description") %>'><%# Eval("Description") %></div>
                                        </div>
                                        <div class="d-flex align-items-center justify-content-between mt-3">
                                            <div class="p-price">₹<%# Eval("Price", "{0:0.##}") %></div>
                                            <a href='ProductDetails.aspx?id=<%# Eval("ProductID") %>' class="btn-view" style="width: auto;">View <i class="fas fa-arrow-right ml-1" style="font-size:10px;"></i></a>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </asp:PlaceHolder>

        </asp:Panel>
    </div>
</asp:Content>