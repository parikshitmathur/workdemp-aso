<%@ Page Title="BakeLab | Premium Bakery" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="index.aspx.cs" Inherits="bakery_index" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        :root { --p-red: #ff4d6d; --p-dark: #1e293b; --p-bg: #f8fafc; --rating-gold: #ffb703; }
        body { background: linear-gradient(135deg, #fff5f6 0%, #ffffff 100%); font-family: 'Plus Jakarta Sans', sans-serif; color: var(--p-dark); }

        /* Admin Dashboard Styles */
        .admin-dashboard-wrap { background: #0f172a; padding: 20px; margin: 15px 10px; border-radius: 25px; color: #fff; box-shadow: 0 10px 30px rgba(0,0,0,0.15); }
        .stat-card { background: rgba(255,255,255,0.05); border-radius: 15px; padding: 12px; border: 1px solid rgba(255,255,255,0.1); height: 100%; transition: 0.3s; }
        .stat-val { font-size: 14px; font-weight: 800; display: block; color: #f8fafc; text-overflow: ellipsis; overflow: hidden; white-space: nowrap; }
        .stat-label { font-size: 9px; color: #94a3b8; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px; }

        /* Slider */
        .hero-wrap { margin: 10px; border-radius: 25px; overflow: hidden; box-shadow: 0 10px 25px rgba(0,0,0,0.05); }
        .carousel-item img { height: 250px; object-fit: cover; width: 100%; }

        /* Categories Section */
        .cat-container { display: flex; gap: 15px; padding: 15px; overflow-x: auto; scrollbar-width: none; -ms-overflow-style: none; scroll-behavior: smooth; }
        .cat-container::-webkit-scrollbar { display: none; }
        @media (min-width: 992px) { .cat-container { gap: 30px; padding: 20px; justify-content: flex-start; } .cat-item { flex: 0 0 140px; } }
        .cat-item { text-align: center; text-decoration: none !important; color: inherit; flex: 0 0 80px; transition: 0.3s; }
        .cat-img-wrapper { width: 65px; height: 65px; border-radius: 50%; background: #fff; display: flex; align-items: center; justify-content: center; margin: 0 auto 8px; border: 2px solid #fff; box-shadow: 0 5px 15px rgba(0,0,0,0.05); transition: 0.3s; }
        .cat-item:hover .cat-img-wrapper { border-color: var(--p-red); transform: translateY(-5px); }

        /* Elite Product Card Design */
        .main-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 15px; padding: 15px; }
        @media (min-width: 1024px) { .main-grid { grid-template-columns: repeat(5, 1fr); gap: 25px; } }
        
        .bake-card { background: #fff; border-radius: 22px; overflow: hidden; transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275); border: 1px solid #f1f5f9; position: relative; display: flex; flex-direction: column; height: 100%; }
        .bake-card:hover { transform: translateY(-8px); box-shadow: 0 20px 30px rgba(0,0,0,0.08); border-color: var(--p-red); }
        .bake-img-box { position: relative; height: 170px; width: 100%; overflow: hidden; background: #fdf2f4; }
        .bake-img { width: 100%; height: 100%; object-fit: cover; transition: 0.5s; }
        .bake-card:hover .bake-img { transform: scale(1.1); }
        
        .diet-badge { position: absolute; top: 10px; left: 10px; z-index: 5; background: rgba(255, 255, 255, 0.9); backdrop-filter: blur(5px); padding: 4px 8px; border-radius: 8px; font-size: 8px; font-weight: 800; }
        .rating-badge { position: absolute; bottom: 10px; right: 10px; background: rgba(30, 41, 59, 0.8); color: #fff; padding: 3px 8px; border-radius: 20px; font-size: 10px; font-weight: 700; backdrop-filter: blur(4px); z-index: 5; }
        
        .bake-info { padding: 12px; flex-grow: 1; display: flex; flex-direction: column; }
        .bake-shop { font-size: 9px; color: #94a3b8; font-weight: 800; text-transform: uppercase; margin-bottom: 4px; }
        .bake-name { font-size: 14px; font-weight: 700; color: var(--p-dark); margin-bottom: 8px; height: 34px; overflow: hidden; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; }
        .bake-action { display: flex; justify-content: space-between; align-items: center; margin-top: auto; padding-top: 10px; border-top: 1px solid #f8fafc; }
        .bake-price { font-size: 16px; font-weight: 800; color: var(--p-dark); }
        .btn-add-pill { background: #fff; color: var(--p-red); border: 1.5px solid var(--p-red); padding: 5px 12px; border-radius: 10px; font-weight: 800; font-size: 10px; text-decoration: none !important; transition: 0.3s; }
        .btn-add-pill:hover { background: var(--p-red); color: #fff; }

        /* Horizontal Scroll for Trending */
        .h-scroll { display: flex; overflow-x: auto; gap: 15px; padding: 15px; scrollbar-width: none; }
        .h-scroll::-webkit-scrollbar { display: none; }

        /* Tabs UI */
        .tab-btn { flex:1; text-align:center; padding:10px; cursor:pointer; font-weight:800; border-radius:10px; transition: 0.3s; }

        /* --- ORGANIZER SPECIFIC STYLES --- */
        .organizer-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 20px; padding: 20px; }
        .organizer-card { 
            background: #fff; border-radius: 20px; padding: 20px; text-align: center; 
            transition: 0.3s; border: 1px solid #eee; cursor: pointer; box-shadow: 0 5px 15px rgba(0,0,0,0.02);
        }
        .organizer-card:hover { transform: translateY(-10px); box-shadow: 0 15px 30px rgba(255, 77, 109, 0.1); border-color: #ff4d6d; }
        .org-img { width: 90px; height: 90px; border-radius: 50%; object-fit: cover; margin-bottom: 15px; border: 3px solid #fdf2f4; }
        .org-name-text { font-weight: 800; color: #2b2d42; margin-bottom: 5px; font-size: 16px; }
        .org-tag { color: #ff4d6d; font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 1px; }
        
        /* Low Stock Badge Style */
.stock-alert {
    font-size: 11px;
    font-weight: 800;
    color: #ef4444; /* Bright Red */
    background: #fef2f2;
    padding: 2px 8px;
    border-radius: 5px;
    display: inline-block;
    margin-bottom: 5px;
    animation: soft-blink 2s infinite;
}

@keyframes soft-blink {
    0% { opacity: 1; }
    50% { opacity: 0.6; }
    100% { opacity: 1; }
}

/* Sold Out State */
.btn-sold-out {
    background: #e2e8f0 !important;
    color: #94a3b8 !important;
    cursor: not-allowed !important;
    pointer-events: none;
    border: none;
    border-radius: 50px;
    padding: 6px 15px;
    font-size: 13px;
    font-weight: 700;
}


        .details-panel { background: #fff; border-radius: 30px; padding: 30px; margin: 20px 15px; display: none; border: 1px solid #f1f1f1; box-shadow: 0 20px 40px rgba(0,0,0,0.05); }
        .plan-card { background: #f8fafc; border-radius: 15px; padding: 12px; margin-bottom: 10px; display: flex; align-items: center; gap: 15px; border: 1px solid #eee; }
        .plan-img { width: 50px; height: 50px; border-radius: 10px; object-fit: cover; }
        @media (max-width: 768px) { .organizer-grid { grid-template-columns: 1fr; } .details-panel .row { flex-direction: column; } }
    </style>

    <div class="container-fluid py-2">
        <asp:Panel ID="pnlAdminStats" runat="server" Visible="false" CssClass="admin-dashboard-wrap">
            <h6 class="mb-3 font-weight-bold ml-2 text-warning"><i class="fas fa-chart-line mr-2"></i> Admin Control Center</h6>
            <div class="row no-gutters text-center">
                <div class="col-3 p-1"><div class="stat-card"><span class="stat-val"><asp:Literal ID="litTopBakery" runat="server"></asp:Literal></span><span class="stat-label">Bakery King</span></div></div>
                <div class="col-3 p-1"><div class="stat-card"><span class="stat-val"><asp:Literal ID="litTopProduct" runat="server"></asp:Literal></span><span class="stat-label">Best Seller</span></div></div>
                <div class="col-3 p-1"><div class="stat-card"><span class="stat-val"><asp:Literal ID="litTotalSellers" runat="server"></asp:Literal></span><span class="stat-label">Live Shops</span></div></div>
                <div class="col-3 p-1"><div class="stat-card"><span class="stat-val"><asp:Literal ID="litTotalInquiries" runat="server"></asp:Literal></span><span class="stat-label">Inquiries</span></div></div>
            </div>
            <div class="text-right mt-2 px-2"><a href="admin_reports.aspx" class="text-white-50 small text-decoration-none">Detailed Reports <i class="fas fa-chevron-right ml-1"></i></a></div>
        </asp:Panel>

        <div class="hero-wrap">
            <div id="hero" class="carousel slide" data-ride="carousel">
                <div class="carousel-inner">
                    <asp:Repeater ID="rptBanners" runat="server">
                        <ItemTemplate>
                            <div class='<%# Container.ItemIndex == 0 ? "carousel-item active" : "carousel-item" %>'>
                                <img src='<%# Eval("BannerImage") %>' class="d-block w-100" />
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>

        <div class="cat-section">
            <div class="cat-container">
                <a href="index.aspx" class="cat-item">
                    <div class="cat-img-wrapper shadow-sm"><i class="fas fa-th text-danger"></i></div>
                    <div class="cat-name">All</div>
                </a>
                <asp:Repeater ID="rptCategories" runat="server">
                    <ItemTemplate>
                        <a href='<%# "index.aspx?catid=" + Eval("CategoryID") %>' class="cat-item">
                            <div class="cat-img-wrapper shadow-sm"><img src='<%# GetCategoryIcon(Eval("CategoryName")) %>' style="width:30px;" /></div>
                            <div class="cat-name text-truncate"><%# Eval("CategoryName") %></div>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <div class="section-header px-3 mt-4">
            <h2 class="font-weight-bold" style="border-left: 5px solid var(--p-red); padding-left: 10px; font-size: 20px;">
                <asp:Literal ID="litGridTitle" runat="server" Text="Top Rated Collections"></asp:Literal>
            </h2>
        </div>

<div class="main-grid">
    <asp:Repeater ID="rptTopGrid" runat="server" OnItemCommand="rptTopGrid_ItemCommand">
        <ItemTemplate>
            <div class="bake-card shadow-sm">
                <div class="bake-img-box">
                    <%-- Veg / Non-Veg Badge --%>
                    <div id="Div1" class="diet-badge" runat="server" visible='<%# ShouldShowDietBadge(Eval("CategoryName")) %>'>
                        <span class='<%# Convert.ToBoolean(Eval("IsVeg")) ? "text-success" : "text-danger" %>'>
                            <i class="fas fa-circle mr-1" style="font-size: 6px;"></i>
                            <%# Convert.ToBoolean(Eval("IsVeg")) ? "EGGLESS" : "EGG" %>
                        </span>
                    </div>

  <%-- 🔥 NEW DYNAMIC RATING BADGE (Top Right Fixed) --%>

<div class="rating-badge" style="position: absolute; top: 10px; right: 10px; background: rgba(255, 255, 255, 0.95); color: #333; padding: 4px 8px; border-radius: 8px; font-size: 12px; font-weight: 800; box-shadow: 0 4px 10px rgba(0,0,0,0.1); z-index: 2; display: inline-flex; align-items: center; justify-content: center; gap: 4px; width: max-content; height: max-content; line-height: 1;">
    <i class="fas fa-star text-warning" style="font-size: 11px;"></i>
    <span><%# Convert.ToDecimal(Eval("AvgRating")).ToString("0.0") %></span>
</div>
                    <a href='<%# "productdetails.aspx?id=" + Eval("ProductID") %>'>
        <img src='<%# ResolveUrl("~/" + Eval("ProductImage")) %>' class="bake-img" style="width: 100%; border-radius: 15px 15px 0 0;" />
    </a>
                </div>
                <div class="bake-info">
                    <div class="bake-shop"><%# Eval("ShopName") %></div>
                    <h3 class="bake-name"><%# Eval("ProductName") %></h3>
                    
                    <%-- 🔥 LOW STOCK ALERT BADGE (Only shows when stock is 1-5) --%>
                    <div class="stock-info">
                        <%# Convert.ToInt32(Eval("Quantity")) > 0 && Convert.ToInt32(Eval("Quantity")) <= 5 
                            ? "<div class='stock-alert'><i class='fas fa-fire-alt'></i> Only " + Eval("Quantity") + " Left!</div>" 
                            : "" %>
                    </div>

                    <div class="bake-action">
                        <span class="bake-price">₹<%# Eval("Price", "{0:N0}") %></span>

                        <%-- 🔥 ADD BUTTON OR SOLD OUT CHECK --%>
                        <asp:LinkButton ID="btnBasket" runat="server" 
                            CommandName="AddToCart" 
                            CommandArgument='<%# Eval("ProductID") %>' 
                            CssClass='<%# Convert.ToInt32(Eval("Quantity")) <= 0 ? "btn-sold-out" : "btn-add-pill" %>'
                            Enabled='<%# Convert.ToInt32(Eval("Quantity")) > 0 %>'>
                            <%# Convert.ToInt32(Eval("Quantity")) <= 0 ? "SOLD OUT" : "ADD +" %>
                        </asp:LinkButton>
                    </div>
                </div>
            </div>
        </ItemTemplate>
    </asp:Repeater>
</div>

        <div class="trending-section mt-5 bg-white py-4 border-top">
            <h4 class="px-3 mb-3 font-weight-bold">Trending Hits 🔥</h4>
            <div class="h-scroll">
                <asp:Repeater ID="rptTrendingScroll" runat="server">
                    <ItemTemplate>
                        <div style="flex: 0 0 160px; cursor: pointer;">
                            <a href='<%# "productdetails.aspx?id=" + Eval("ProductID") %>' style="text-decoration:none; color:inherit;">
                                <div class="bake-card" style="height:230px;">
                                    <div class="bake-img-box" style="height:130px;">
                                        <img src='<%# ResolveUrl("~/" + Eval("ProductImage")) %>' class="bake-img" />
                                    </div>
                                    <div class="bake-info">
                                        <h3 class="bake-name" style="font-size:11px; height:28px;"><%# Eval("ProductName") %></h3>
                                        <div class="bake-price" style="font-size:13px;">₹<%# Eval("Price", "{0:N0}") %></div>
                                    </div>
                                </div>
                            </a>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

 <asp:UpdatePanel ID="upMain" runat="server">
    <ContentTemplate>
        <asp:HiddenField ID="hfActiveTab" runat="server" Value="home" ClientIDMode="Static" />
        
        <div style="display:flex; background:#fff; margin:20px 10px; border-radius:15px; padding:5px; box-shadow: 0 5px 15px rgba(0,0,0,0.05);">
            <div class="tab-btn" style='<%# hfActiveTab.Value == "home" ? "background:#ff4d6d; color:#fff;" : "color:#666;" %>' onclick="updateAppTab('home')">Home Made</div>
            <div class="tab-btn" style='<%# hfActiveTab.Value == "bakery" ? "background:#ff4d6d; color:#fff;" : "color:#666;" %>' onclick="updateAppTab('bakery')">Bakeries</div>
            <div class="tab-btn" style='<%# hfActiveTab.Value == "organizer" ? "background:#ff4d6d; color:#fff;" : "color:#666;" %>' onclick="updateAppTab('organizer')">Organizers</div>
        </div>

        <div class="main-grid mb-5" id="divProducts" runat="server">
            <asp:Repeater ID="rptTrending" runat="server">
                <ItemTemplate>
                    <a href='<%# "productdetails.aspx?id=" + Eval("ProductID") %>' style="text-decoration:none; color:inherit;">
                        <div class="bake-card" style="height: 250px; cursor: pointer;">
                            <div class="bake-img-box" style="height:150px;">
                                <img src='<%# ResolveUrl("~/" + Eval("ProductImage")) %>' class="bake-img" />
                            </div>
                            <div class="bake-info text-center">
                                <h3 class="bake-name" style="height: auto; font-size:12px; -webkit-line-clamp: 1;"><%# Eval("ProductName") %></h3>
                                <span class="bake-price">₹<%# Eval("Price", "{0:N0}") %></span>
                                <div class="mt-2"><small class="text-danger font-weight-bold">View Details →</small></div>
                            </div>
                        </div>
                    </a>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <asp:Panel ID="pnlOrganizers" runat="server" Visible="false">
            <div class="organizer-grid">
                <asp:Repeater ID="rptOrganizers" runat="server">
                    <ItemTemplate>
                        <div class="organizer-card shadow-sm" onclick='showOrganizerDetails(<%# Eval("SellerID") %>)'>
                   <img src='<%# ResolveUrl("~/" + Eval("ProfileImage")) %>' 
     class="org-img" 
     style="width:100px; height:100px; border-radius:50%; object-fit:cover;"
     onerror="this.src='https://via.placeholder.com/100?text=Bakery'" />
                            
                            <div class="org-tag"><%# Eval("Category") %></div>
                            <div class="org-name-text"><%# Eval("ShopName") %></div>
                            <p class="small text-muted mb-0"><i class="fa fa-location-dot mr-1"></i> <%# Eval("City") %></p>
                            <div class="mt-3">
                                <span class="btn btn-sm btn-outline-danger rounded-pill px-3" style="font-size:10px; font-weight:700;">View Profile</span>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
<div id="detailsPanel" class="details-panel container animate__animated animate__fadeInUp">
    <div class="row">
        <div class="col-md-4 text-center border-right">
                       <h4 id="detName" class="font-weight-bold mt-2 text-dark"></h4>
            <div id="detExp" class="badge badge-danger px-3 py-2 rounded-pill mt-1"></div>
            
            <div class="mt-3 p-3 bg-light rounded-lg">
                <p class="mb-1 small font-weight-bold text-muted text-uppercase">Contact Details</p>
                <h5 class="text-primary font-weight-bold mb-1"><i class="fa fa-phone-alt mr-2"></i><span id="detPhone"></span></h5>
                <p class="text-muted small mb-0"><i class="fa fa-location-dot mr-2"></i><span id="detCity"></span></p>
            </div>
        </div>

        <div class="col-md-8 pl-md-5 mt-4 mt-md-0 text-left">
            <h5 class="font-weight-bold text-dark mb-3"><i class="fa-solid fa-layer-group mr-2 text-danger"></i>Organizer's Recent Plans</h5>
            <div id="plansContainer">
                </div>
            <button type="button" class="btn btn-dark mt-4 rounded-pill px-5 shadow-sm" onclick="hideDetails()">Close Window</button>
        </div>
    </div>
</div>
        </asp:Panel>
    </ContentTemplate>
</asp:UpdatePanel>
    </div><script>
              function updateAppTab(type) {
                  document.getElementById('hfActiveTab').value = type;
                  __doPostBack('<%= upMain.ClientID %>', type);
}

function showOrganizerDetails(sid) {
    var panel = document.getElementById('detailsPanel');
    panel.style.display = "block";

    window.scrollTo({
        top: panel.offsetTop - 100,
        behavior: 'smooth'
    });

    if (typeof PageMethods !== 'undefined') {
        PageMethods.GetOrgDetails(sid, onDetailsSuccess, onDetailsError);
    }
}

function onDetailsSuccess(response) {
    const data = JSON.parse(response);

    // =====================
    // BASIC DETAILS
    // =====================
    document.getElementById('detName').innerText = data.Name || "Unknown Organizer";

    if (document.getElementById('detPhone'))
        document.getElementById('detPhone').innerText = data.Phone || "N/A";

    if (document.getElementById('detCity'))
        document.getElementById('detCity').innerText = data.City || "Not Specified";

    if (document.getElementById('detExp'))
        document.getElementById('detExp').innerText = (data.Exp || "0") + " Years Exp.";

    document.getElementById('detDesc').innerText = data.Desc || "Professional Organizer service.";

    // =====================
    // 🔥 PROFILE IMAGE (FINAL FIX)
    // =====================
    var img = data.Img;

    if (!img || img === "") {
        img = "https://via.placeholder.com/100?text=No+Image";
    }

    document.getElementById('detImg').src = img;

    // =====================
    // 🔥 PLANS
    // =====================
    let plansHtml = "";

    if (data.Plans && data.Plans.length > 0) {

        data.Plans.forEach(p => {

            let planImg = p.Img;

        if (!planImg || planImg === "") {
            planImg = "https://via.placeholder.com/60?text=Plan";
        }

        plansHtml += `
        <div class="plan-card shadow-sm" style="display:flex; align-items:center; gap:15px; background:#f8fafc; padding:12px; border-radius:15px; margin-bottom:12px; border:1px solid #eee;">
                
            <img src="${planImg}" 
        style="width:55px; height:55px; border-radius:10px; object-fit:cover;" 
        onerror="this.src='https://via.placeholder.com/60?text=Plan'" />

   <div style="flex-grow:1;">
       <div style="font-weight:bold; color:#2b2d42; font-size:14px;">${p.Name || "Plan"}</div>
       <div style="color:#ff4d6d; font-weight:bold; font-size:13px;">₹${p.Price || "0"}</div>
   </div>

   <a href="productdetails.aspx?id=${p.ID}" 
                   class="btn btn-sm btn-danger rounded-pill px-3" 
                   style="font-size:10px; font-weight:700;">
                   View Plan
                </a>

            </div>`;
    });

} else {
        plansHtml = "<p class='text-muted small italic p-3'>No recent plans available.</p>";
}

document.getElementById('plansContainer').innerHTML = plansHtml;

// =====================
// CALL + WHATSAPP
// =====================
if (data.Phone && document.getElementById('contactActions')) {

    let cleanPhone = data.Phone.replace(/\D/g, '');

    document.getElementById('contactActions').innerHTML = `
        <div class="d-flex gap-2 mt-3">
            <a href="tel:${cleanPhone}" 
               class="btn btn-primary btn-sm flex-fill rounded-pill shadow-sm">
               <i class="fa fa-phone"></i> Call Now
            </a>

            <a href="https://wa.me/91${cleanPhone}" 
    target="_blank" 
               class="btn btn-success btn-sm flex-fill rounded-pill shadow-sm">
               <i class="fab fa-whatsapp"></i> WhatsApp
            </a>
        </div>`;
}
}

function onDetailsError(err) {
    console.error("AJAX Error:", err);
    alert("Data fetch nahi ho raha!\nError: " + (err.get_message ? err.get_message() : "Unknown"));
}

function hideDetails() {
    document.getElementById('detailsPanel').style.display = "none";
}
</script>

</asp:Content>