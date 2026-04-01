<%@ Page Title="Product Details | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="productdetails.aspx.cs" Inherits="bakery_productdetails" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        :root { --p-red: #ff4d6d; --p-dark: #2b2d42; --shadow: 0 10px 30px rgba(0,0,0,0.05); }
        body { background-color: #fcfcfd; font-family: 'Plus Jakarta Sans', sans-serif; }

        .img-zoom-container { position: relative; width: 100%; aspect-ratio: 1/1; overflow: hidden; border-radius: 30px; background: #fff; box-shadow: var(--shadow); border: 5px solid #fff; }
        .main-p-img { width: 100%; height: 100%; object-fit: cover; transition: 0.3s; transform-origin: center; }

        /* --- FIXED & PREMIUM SERVICE TABS --- */
        .service-tabs { 
            display: flex; 
            background: #f1f5f9a; 
            padding: 6px; 
            border-radius: 16px; 
            margin-bottom: 25px; 
            width: fit-content; 
            min-width: 260px; 
            border: 1px solid #e2e8f0;
            box-shadow: inset 0 2px 4px rgba(0,0,0,0.02);
        }
        .s-tab { 
            flex: 1; 
            text-align: center; 
            padding: 10px 20px; 
            cursor: pointer; 
            border-radius: 12px; 
            font-weight: 700; 
            font-size: 14px; 
            color: #64748b; 
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); 
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        .s-tab i { font-size: 16px; transition: transform 0.3s; }
        .s-tab.active { 
            background: #fff; 
            color: var(--p-red); 
            box-shadow: 0 10px 20px rgba(255, 77, 109, 0.1); 
            transform: scale(1.02);
        }
        .s-tab.active i { transform: scale(1.2); }
        .s-tab:hover:not(.active) { color: var(--p-dark); background: rgba(255,255,255,0.5); }

        .inquiry-dropdown { background: #fff; border-radius: 20px; border: 1px solid #eee; overflow: hidden; margin-bottom: 20px; }
        .inq-header { padding: 15px 20px; background: #fff0f3; cursor: pointer; display: flex; justify-content: space-between; font-weight: 700; color: var(--p-red); }
        .inq-content { padding: 20px; display: none; }
        .chat-scroll { height: 180px; overflow-y: auto; display: flex; flex-direction: column; gap: 8px; margin-bottom: 10px; }

        .portal-tabs { display: flex; background: #fff; border-radius: 100px; padding: 6px; margin-top: 40px; border: 1px solid #f1f5f9; box-shadow: 0 4px 15px rgba(0,0,0,0.03); }
        .p-tab { flex: 1; text-align: center; padding: 12px; cursor: pointer; font-weight: 700; border-radius: 100px; transition: 0.3s; color: #94a3b8; font-size: 14px; }
        .p-tab.active { background: var(--p-red); color: #fff; box-shadow: 0 8px 20px rgba(255, 77, 109, 0.2); }
        .tab-box { background: #fff; border-radius: 25px; padding: 30px; margin-top: 15px; border: 1px solid #f1f5f9; box-shadow: var(--shadow); }

        .top-prod-item { display: flex; gap: 15px; padding: 15px; background: #f8fafc; border-radius: 20px; margin-bottom: 15px; border: 1px solid #edf2f7; }
        .top-prod-img { width: 70px; height: 70px; border-radius: 12px; object-fit: cover; }
        .review-quote { font-style: italic; color: #64748b; font-size: 13px; padding-left: 10px; border-left: 2px solid var(--p-red); margin-top: 5px; }

        .feedback-section { background: #fff; border-radius: 30px; padding: 40px; margin-top: 50px; border: 1px solid #f1f5f9; box-shadow: var(--shadow); }
        .review-card-item { background: #fdf2f4; padding: 20px; border-radius: 20px; margin-bottom: 15px; }

        .suggest-wrapper { display: flex; overflow-x: auto; gap: 20px; padding: 15px 5px; scrollbar-width: none; }
        .suggest-card { min-width: 190px; background: #fff; border-radius: 25px; padding: 12px; border: 1px solid #f1f5f9; box-shadow: 0 10px 25px rgba(0,0,0,0.03); transition: 0.3s; }
        .suggest-img { width: 100%; height: 140px; border-radius: 20px; object-fit: cover; }

        @media (max-width: 768px) {
            .hero-row { flex-direction: column; }
            .mobile-fix { position: fixed; bottom: 0; left: 0; right: 0; background: #fff; padding: 15px 25px; z-index: 1000; box-shadow: 0 -10px 30px rgba(0,0,0,0.08); border-radius: 25px 25px 0 0; }
        }
    </style>

    <div class="container py-5">
        <div class="row hero-row">
            <div class="col-lg-6 mb-4">
                <div class="img-zoom-container" id="imgContainer">
                    <asp:Image ID="imgMain" runat="server" CssClass="main-p-img" />
                </div>
            </div>

            <div class="col-lg-6 px-lg-5">
                <asp:PlaceHolder ID="phDeliveryOption" runat="server">
                    <div class="service-tabs shadow-sm">
                        <div id="st1" class="s-tab active" onclick="setService('Delivery')">
                            <i class="fa fa-truck-fast"></i> Delivery
                        </div>
                        <div id="st2" class="s-tab" onclick="setService('Takeaway')">
                            <i class="fa fa-shop"></i> Takeaway
                        </div>
                    </div>
                </asp:PlaceHolder>
                <asp:PlaceHolder ID="phTakeawayOnly" runat="server" Visible="false">
                    <div class="badge badge-warning p-2 px-3 mb-3" style="border-radius:12px; font-weight:800;">
                        <i class="fa fa-store mr-1"></i> Self-Takeaway Only
                    </div>
                </asp:PlaceHolder>

                <h5 class="text-muted small"><asp:Literal ID="litShopHeader" runat="server"></asp:Literal></h5>
                <h1 class="font-weight-bold display-5 mb-2"><asp:Literal ID="litProductName" runat="server"></asp:Literal></h1>
                <h2 class="text-danger font-weight-bold mb-4">₹<asp:Literal ID="litPrice" runat="server"></asp:Literal></h2>

        <asp:HiddenField ID="hdnSellerID" runat="server" />

<div class="inquiry-dropdown shadow-sm">
    <div class="inq-header" onclick="toggleInq()">
        <span><i class="fa fa-wand-magic-sparkles mr-2"></i> Custom Design Inquiry</span>
        <i class="fa fa-chevron-down" id="inqIcon"></i>
    </div>
    <div class="inq-content" id="inqDiv">
        <asp:UpdatePanel ID="upChat" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <div class="chat-scroll" id="chatWindow">
                    <asp:Repeater ID="rptChat" runat="server">
                        <ItemTemplate>
                            <div style='<%# Eval("SenderType").ToString() == "Customer" ? "align-self:flex-end; background:var(--p-red); color:#fff; border-radius: 15px 15px 2px 15px;" : "align-self:flex-start; background:#f1f5f9; color:#333; border-radius: 15px 15px 15px 2px;" %>' 
                                 class="p-2 px-3 mb-2 small shadow-sm" style="max-width:80%;">
                                <%# Eval("MessageText") %>
                                <div style="font-size:8px; opacity:0.7; text-align:right; margin-top:2px;"><%# Eval("CreatedAt", "{0:t}") %></div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
                <div class="input-group">
                    <asp:TextBox ID="txtChatMsg" runat="server" CssClass="form-control border-0 bg-light small" placeholder="Ask about customization..." ClientIDMode="Static"></asp:TextBox>
                    <asp:LinkButton ID="btnSendChat" runat="server" OnClick="btnSendChat_Click" CssClass="btn btn-danger btn-sm px-3"><i class="fa fa-paper-plane"></i></asp:LinkButton>
                </div>
            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</div>
                <div class="d-flex gap-2 mb-4">
                    <a id="lnkPhone" runat="server" class="btn btn-outline-primary rounded-pill flex-fill font-weight-bold"><i class="fa fa-phone mr-1"></i> Call</a>
                    <a id="lnkWhatsapp" runat="server" class="btn btn-success rounded-pill flex-fill font-weight-bold"><i class="fab fa-whatsapp mr-1"></i> WhatsApp</a>
                </div>

                <div class="mobile-fix">
                    <asp:Button ID="btnAddToCart" runat="server" Text="Add to Basket 🛒" CssClass="btn btn-danger btn-block py-3 font-weight-bold rounded-pill shadow-lg" OnClick="btnAddToCart_Click" />
                </div>
            </div>
        </div>

        <div class="portal-tabs">
            <div id="t1" class="p-tab active" onclick="showTab('desc')">Information</div>
            <div id="t2" class="p-tab" onclick="showTab('shop')">Bakery Profile</div>
            <div id="t3" class="p-tab" onclick="showTab('bakery_rev')">Bakery's Best</div>
        </div>

        <div class="tab-box shadow-sm mb-5">
            <div id="sec-desc">
                <h6 class="font-weight-bold">Product Details</h6>
                <p class="text-secondary mt-2"><asp:Literal ID="litFullDesc" runat="server"></asp:Literal></p>
            </div>
            <div id="sec-shop" style="display:none;">
                <div class="row">
                    <div class="col-6"><b>Bakery:</b> <asp:Literal ID="litShopName" runat="server"></asp:Literal></div>
                    <div class="col-6"><b>Location:</b> <asp:Literal ID="litLocation" runat="server"></asp:Literal></div>
                    <div class="col-6 mt-2"><b>Exp:</b> <asp:Literal ID="litExp" runat="server"></asp:Literal></div>
                    <div class="col-6 mt-2"><b>Delivery Status:</b> <asp:Literal ID="litDeliveryStatus" runat="server"></asp:Literal></div>
                </div>
            </div>
            <div id="sec-bakery-rev" style="display:none;">
                <h6 class="font-weight-bold mb-4">Most Loved Products from this Bakery</h6>
                <asp:Repeater ID="rptBakeryTopReviews" runat="server">
                    <ItemTemplate>
                        <div class="top-prod-item">
                            <img src='<%# ResolveUrl("~/" + Eval("ProductImage")) %>' class="top-prod-img" />
                            <div class="flex-grow-1">
                                <div class="d-flex justify-content-between align-items-center">
                                    <span class="font-weight-bold text-dark"><%# Eval("ProductName") %></span>
                                    <span class="text-warning small font-weight-bold"><%# Eval("Rating") %> ★</span>
                                </div>
                                <div class="review-quote">"<%# Eval("ReviewText") %>" <br /><small class="font-weight-bold">- <%# Eval("CustomerName") %></small></div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <div class="feedback-section shadow-sm">
            <div class="row">
                <div class="col-md-7 border-right pr-md-5">
                    <h5 class="font-weight-bold mb-4"><i class="fa fa-star text-warning mr-2"></i>Product Feedback</h5>
                    <asp:Repeater ID="rptTop5Reviews" runat="server">
                        <ItemTemplate>
                            <div class="review-card-item">
                                <div class="d-flex justify-content-between"><b><%# Eval("CustomerName") %></b> <span class="text-warning font-weight-bold"><%# Eval("Rating") %>★</span></div>
                                <p class="small text-muted mb-0 mt-2">"<%# Eval("ReviewText") %>"</p>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:Literal ID="litNoReview" runat="server"></asp:Literal>
                </div>
                <div class="col-md-5 pl-md-5 mt-4 mt-md-0">
                    <h5 class="font-weight-bold mb-4">Rate this Delight</h5>
                    <asp:TextBox ID="txtReviewerName" runat="server" CssClass="form-control mb-3 bg-light border-0 py-3" placeholder="Enter Your Name"></asp:TextBox>
                    <asp:DropDownList ID="ddlRating" runat="server" CssClass="form-control mb-3 bg-light border-0">
                        <asp:ListItem Value="5">⭐⭐⭐⭐⭐ Excellent</asp:ListItem>
                        <asp:ListItem Value="4">⭐⭐⭐⭐ Good</asp:ListItem>
                        <asp:ListItem Value="3">⭐⭐⭐ Average</asp:ListItem>
                    </asp:DropDownList>
                    <asp:TextBox ID="txtReviewMsg" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control mb-3 bg-light border-0" placeholder="How was the taste?"></asp:TextBox>
                    <asp:Button ID="btnSubmitReview" runat="server" Text="Post Review" CssClass="btn btn-dark btn-block rounded-pill py-3" OnClick="btnSubmitReview_Click" />
                    <asp:Label ID="lblReviewStatus" runat="server" CssClass="small font-weight-bold mt-2 d-block text-success"></asp:Label>
                </div>
            </div>
        </div>

        <div class="mt-5 pt-4">
            <h4 class="font-weight-bold mb-4 ml-2">You May Also Like ✨</h4>
            <div class="suggest-wrapper">
                <asp:Repeater ID="rptSuggestions" runat="server">
                    <ItemTemplate>
                        <a href='<%# "productdetails.aspx?id=" + Eval("ProductID") %>' class="text-decoration-none">
                            <div class="suggest-card">
                                <img src='<%# ResolveUrl("~/" + Eval("ProductImage")) %>' class="suggest-img" />
                                <div class="px-1 mt-2">
                                    <div class="small font-weight-bold text-dark text-truncate mb-1"><%# Eval("ProductName") %></div>
                                    <div class="d-flex justify-content-between align-items-center">
                                        <span class="text-danger font-weight-bold">₹<%# Eval("Price") %></span>
                                        <span class="badge badge-light border rounded-pill" style="font-size:10px;">View</span>
                                    </div>
                                </div>
                            </div>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>

    <script>
        function setService(mode) {
            const st1 = document.getElementById('st1');
            const st2 = document.getElementById('st2');
            if (mode === 'Delivery') {
                st1.classList.add('active');
                st2.classList.remove('active');
            } else {
                st2.classList.add('active');
                st1.classList.remove('active');
            }
        }
        function toggleInq() {
            var d = document.getElementById('inqDiv'); var i = document.getElementById('inqIcon');
            if(d.style.display === "block") { d.style.display="none"; i.style.transform="rotate(0deg)"; }
            else { d.style.display="block"; i.style.transform="rotate(180deg)"; }
        }
        function showTab(t) {
            document.getElementById('sec-desc').style.display = t === 'desc' ? 'block' : 'none';
            document.getElementById('sec-shop').style.display = t === 'shop' ? 'block' : 'none';
            document.getElementById('sec-bakery-rev').style.display = t === 'bakery_rev' ? 'block' : 'none';
            document.querySelectorAll('.p-tab').forEach(x => x.classList.remove('active'));
            var map = {"desc":"t1", "shop":"t2", "bakery_rev":"t3"};
            document.getElementById(map[t]).classList.add('active');
        }
    </script>
</asp:Content>