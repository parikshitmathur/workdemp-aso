<%@ Page Title="Seller Dashboard" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="sellerdashboard.aspx.cs" Inherits="seller_sellerdashboard" %>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>
    /* ============================
       ULTRA PREMIUM DASHBOARD CSS
    ============================ */
    :root {
        --slr-primary: #4f46e5;
        --slr-primary-light: #e0e7ff;
        --slr-primary-glow: rgba(79, 70, 229, 0.15);
        --slr-success: #10b981;
        --slr-success-light: #d1fae5;
        --slr-success-glow: rgba(16, 185, 129, 0.15);
        --slr-warning: #f59e0b;
        --slr-warning-light: #fef3c7;
        --slr-warning-glow: rgba(245, 158, 11, 0.15);
        --slr-danger: #ef4444;
        --slr-danger-light: #fee2e2;
        --slr-danger-glow: rgba(239, 68, 68, 0.15);
        --slr-dark: #334155;
        --slr-dark-light: #f1f5f9;
        --slr-bg: #f4f7fb;
        --slr-card: #ffffff;
        --slr-text: #0f172a;
        --slr-text-muted: #64748b;
        --slr-border: #e2e8f0;
        --slr-shadow-soft: 0 4px 20px -2px rgba(0,0,0,0.03);
        --slr-shadow-hover: 0 20px 30px -5px rgba(0,0,0,0.08);
    }

    * { box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
    
    body { background-color: var(--slr-bg); }
    .slr-dashboard-wrap { padding: 30px 24px; max-width: 1450px; margin: 0 auto; min-height: 100vh; }

    /* Animations */
    @keyframes slideUpFade {
        0% { opacity: 0; transform: translateY(30px); }
        100% { opacity: 1; transform: translateY(0); }
    }
    .anim-1 { animation: slideUpFade 0.6s cubic-bezier(0.16, 1, 0.3, 1) forwards; }
    .anim-2 { animation: slideUpFade 0.6s cubic-bezier(0.16, 1, 0.3, 1) 0.1s forwards; opacity: 0; }
    .anim-3 { animation: slideUpFade 0.6s cubic-bezier(0.16, 1, 0.3, 1) 0.2s forwards; opacity: 0; }
    .anim-4 { animation: slideUpFade 0.6s cubic-bezier(0.16, 1, 0.3, 1) 0.3s forwards; opacity: 0; }

    /* Header */
    .slr-header-block { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; flex-wrap: wrap; gap: 15px; }
    .slr-header-title { font-size: 32px; font-weight: 800; color: var(--slr-text); margin: 0; letter-spacing: -0.5px; background: linear-gradient(135deg, #0f172a 0%, #334155 100%); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
    .slr-header-subtitle { color: var(--slr-text-muted); font-size: 15px; margin-top: 6px; font-weight: 500; }
    
    .slr-sync-badge { display: inline-flex; align-items: center; gap: 10px; background: white; color: var(--slr-primary); padding: 12px 24px; border-radius: 50px; font-weight: 700; font-size: 14px; box-shadow: var(--slr-shadow-soft); border: 1px solid var(--slr-border); transition: all 0.3s; }
    .slr-sync-badge:hover { box-shadow: 0 10px 25px var(--slr-primary-glow); transform: translateY(-2px); }
    .slr-sync-icon { animation: slr-spin 3s linear infinite; }
    @keyframes slr-spin { 100% { transform: rotate(360deg); } }

    /* Floating Filter Panel */
    .slr-filter-bar { background: rgba(255, 255, 255, 0.9); backdrop-filter: blur(10px); border-radius: 20px; box-shadow: var(--slr-shadow-soft); border: 1px solid rgba(255,255,255,0.5); padding: 18px 25px; margin-bottom: 35px; display: flex; flex-wrap: wrap; gap: 20px; align-items: center; justify-content: space-between; }
    .slr-filter-left { display: flex; align-items: center; gap: 15px; flex-wrap: wrap; }
    
    .slr-form-control { padding: 10px 18px; border-radius: 12px; border: 1px solid var(--slr-border); outline: none; font-family: inherit; font-size: 14px; font-weight: 600; color: var(--slr-dark); background: #f8fafc; transition: 0.3s; cursor: pointer; }
    .slr-form-control:focus, .slr-form-control:hover { border-color: var(--slr-primary); background: white; box-shadow: 0 0 0 4px var(--slr-primary-light); }
    .slr-btn-primary { padding: 10px 24px; background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%); color: white; border: none; border-radius: 12px; cursor: pointer; font-weight: 700; font-size: 14px; transition: 0.3s; box-shadow: 0 4px 15px var(--slr-primary-glow); }
    .slr-btn-primary:hover { transform: translateY(-2px); box-shadow: 0 8px 20px var(--slr-primary-glow); }

    /* Stats Grid */
    .slr-stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 24px; margin-bottom: 35px; }
    .slr-stat-tile { background: var(--slr-card); border-radius: 24px; padding: 25px; box-shadow: var(--slr-shadow-soft); transition: all 0.4s cubic-bezier(0.16, 1, 0.3, 1); cursor: pointer; border: 1px solid var(--slr-border); position: relative; overflow: hidden; z-index: 1; }
    
    /* Hover Glow Effects */
    .slr-stat-tile.danger:hover { box-shadow: 0 20px 40px var(--slr-danger-glow); transform: translateY(-8px); border-color: rgba(239, 68, 68, 0.3); }
    .slr-stat-tile.warning:hover { box-shadow: 0 20px 40px var(--slr-warning-glow); transform: translateY(-8px); border-color: rgba(245, 158, 11, 0.3); }
    .slr-stat-tile.success:hover { box-shadow: 0 20px 40px var(--slr-success-glow); transform: translateY(-8px); border-color: rgba(16, 185, 129, 0.3); }
    .slr-stat-tile.dark:hover { box-shadow: 0 20px 40px rgba(100, 116, 139, 0.15); transform: translateY(-8px); border-color: rgba(100, 116, 139, 0.3); }
    .slr-stat-tile.primary:hover { box-shadow: 0 20px 40px var(--slr-primary-glow); transform: translateY(-8px); border-color: rgba(79, 70, 229, 0.3); }

    /* Decorative Circle */
    .slr-stat-tile::after { content: ''; position: absolute; top: -30px; right: -30px; width: 120px; height: 120px; border-radius: 50%; opacity: 0.05; z-index: -1; transition: 0.4s; }
    .slr-stat-tile.danger::after { background: var(--slr-danger); }
    .slr-stat-tile.warning::after { background: var(--slr-warning); }
    .slr-stat-tile.success::after { background: var(--slr-success); }
    .slr-stat-tile.dark::after { background: var(--slr-dark); }
    .slr-stat-tile.primary::after { background: var(--slr-primary); }
    .slr-stat-tile:hover::after { transform: scale(1.5); opacity: 0.1; }

    .slr-stat-icon-wrap { width: 56px; height: 56px; border-radius: 18px; display: flex; align-items: center; justify-content: center; font-size: 24px; margin-bottom: 20px; transition: 0.3s; }
    .slr-stat-tile:hover .slr-stat-icon-wrap { transform: scale(1.1); }
    
    .icon-danger { background: linear-gradient(135deg, #fca5a5, #ef4444); color: white; box-shadow: 0 8px 16px var(--slr-danger-glow); }
    .icon-warning { background: linear-gradient(135deg, #fcd34d, #f59e0b); color: white; box-shadow: 0 8px 16px var(--slr-warning-glow); }
    .icon-success { background: linear-gradient(135deg, #6ee7b7, #10b981); color: white; box-shadow: 0 8px 16px var(--slr-success-glow); }
    .icon-dark { background: linear-gradient(135deg, #94a3b8, #475569); color: white; box-shadow: 0 8px 16px rgba(100, 116, 139, 0.2); }
    .icon-primary { background: linear-gradient(135deg, #7dd3fc, #0ea5e9); color: white; box-shadow: 0 8px 16px rgba(14, 165, 233, 0.2); }

    .slr-stat-label { font-size: 14px; font-weight: 700; color: var(--slr-text-muted); margin-bottom: 5px; }
    .slr-stat-value { font-size: 36px; font-weight: 800; color: var(--slr-text); letter-spacing: -1px; line-height: 1; }

    /* Content Area (Chart + Actions) */
    .slr-content-area { display: grid; grid-template-columns: 1.5fr 1fr; gap: 24px; margin-bottom: 35px; }

    .slr-glass-card { background: var(--slr-card); border-radius: 24px; padding: 30px; box-shadow: var(--slr-shadow-soft); border: 1px solid var(--slr-border); transition: 0.3s; }
    .slr-glass-card:hover { box-shadow: var(--slr-shadow-hover); }
    
    .slr-card-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; }
    .slr-card-title { font-size: 20px; font-weight: 800; color: var(--slr-text); margin: 0; display: flex; align-items: center; gap: 10px; }
    .slr-card-icon { width: 32px; height: 32px; border-radius: 10px; background: var(--slr-primary-light); color: var(--slr-primary); display: flex; align-items: center; justify-content: center; font-size: 14px; }

    .slr-chart-canvas-wrap { position: relative; height: 320px; width: 100%; display: flex; align-items: center; justify-content: center; }

    /* Modern Quick Actions Grid */
    .slr-actions-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
    .slr-action-btn { display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center; gap: 12px; padding: 25px 15px; background: #f8fafc; border: 1px solid var(--slr-border); border-radius: 20px; cursor: pointer; transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1); text-decoration: none; position: relative; overflow: hidden; }
    .slr-action-btn:hover { background: white; border-color: var(--slr-primary); transform: translateY(-5px); box-shadow: 0 15px 30px var(--slr-primary-glow); }
    
    .slr-action-btn-icon { width: 50px; height: 50px; border-radius: 16px; display: flex; align-items: center; justify-content: center; font-size: 20px; transition: 0.3s; }
    .btn-icon-1 { background: var(--slr-primary-light); color: var(--slr-primary); }
    .btn-icon-2 { background: var(--slr-warning-light); color: var(--slr-warning); }
    .btn-icon-3 { background: #e0f2fe; color: #0284c7; }
    .btn-icon-4 { background: #fce7f3; color: #e11d48; }
    
    .slr-action-btn:hover .slr-action-btn-icon { transform: scale(1.1) rotate(5deg); }
    .slr-action-btn span { font-size: 15px; font-weight: 700; color: var(--slr-dark); }
    .slr-action-btn small { font-size: 12px; font-weight: 600; color: var(--slr-text-muted); margin-top: -8px; }

    /* Modern Table Styling */
    .slr-table-responsive { overflow-x: auto; border-radius: 16px; border: 1px solid var(--slr-border); }
    .slr-view-all-btn { padding: 8px 20px; border: 1px solid var(--slr-border); background: white; border-radius: 12px; cursor: pointer; font-size: 13px; font-weight: 700; color: var(--slr-dark); transition: all 0.2s; text-decoration: none; display: flex; align-items: center; gap: 6px; box-shadow: 0 2px 5px rgba(0,0,0,0.02); }
    .slr-view-all-btn:hover { background: var(--slr-dark); color: white; border-color: var(--slr-dark); }

    .slr-data-table { width: 100%; border-collapse: collapse; min-width: 600px; background: white; }
    .slr-data-table th { text-align: left; padding: 18px 20px; font-size: 12px; font-weight: 800; color: var(--slr-text-muted); text-transform: uppercase; letter-spacing: 0.5px; background: #f8fafc; border-bottom: 2px solid var(--slr-border); }
    .slr-data-table td { padding: 18px 20px; border-bottom: 1px solid var(--slr-border); font-size: 14px; color: var(--slr-text); font-weight: 600; vertical-align: middle; transition: 0.2s; }
    .slr-data-table tr:hover td { background: #fcfcfc; }
    .slr-data-table tr:last-child td { border-bottom: none; }

    .slr-order-id { font-weight: 800 !important; color: var(--slr-primary); font-family: monospace; font-size: 15px !important; }
    
    .slr-customer-cell { display: flex; align-items: center; gap: 14px; }
    .slr-avatar-sm { width: 40px; height: 40px; border-radius: 50%; background: linear-gradient(135deg, var(--slr-primary), #312e81); display: flex; align-items: center; justify-content: center; color: white; font-weight: 800; font-size: 15px; box-shadow: 0 4px 10px var(--slr-primary-glow); border: 2px solid white; }

    /* Pill Status Chips */
    .slr-status-chip { padding: 8px 16px; border-radius: 50px; font-size: 12px; font-weight: 800; display: inline-flex; align-items: center; gap: 6px; letter-spacing: 0.5px; text-transform: uppercase; }
    .slr-status-chip::before { content: ''; width: 6px; height: 6px; border-radius: 50%; }
    
    .slr-status-placed { background: var(--slr-danger-light); color: var(--slr-danger); }
    .slr-status-placed::before { background: var(--slr-danger); }
    
    .slr-status-pending { background: var(--slr-warning-light); color: #b45309; }
    .slr-status-pending::before { background: #b45309; }
    
    .slr-status-delivered { background: var(--slr-success-light); color: #047857; }
    .slr-status-delivered::before { background: #047857; }
    
    .slr-status-cancelled { background: var(--slr-dark-light); color: var(--slr-text-muted); }
    .slr-status-cancelled::before { background: var(--slr-text-muted); }

    /* Responsive adjustments */
    @media (max-width: 1024px) { 
        .slr-content-area { grid-template-columns: 1fr; } 
    }
    @media (max-width: 768px) {
        .slr-dashboard-wrap { padding: 15px; }
        .slr-header-block { flex-direction: column; align-items: flex-start; }
        .slr-filter-bar { flex-direction: column; align-items: stretch; }
        .slr-filter-left { flex-direction: column; align-items: stretch; }
        .slr-actions-grid { grid-template-columns: 1fr; }
        .slr-chart-canvas-wrap { height: 280px; }
        .slr-stat-value { font-size: 30px; }
    }
</style>

<div class="slr-dashboard-wrap">
    
    <div class="slr-header-block anim-1">
        <div>
            <h2 class="slr-header-title">Welcome Back, Chef! 👨‍🍳</h2>
            <p class="slr-header-subtitle">Here is what's happening in your bakery today.</p>
        </div>
        <div class="slr-sync-badge">
            <i class="fas fa-sync-alt slr-sync-icon"></i> Live Sync Active
        </div>
    </div>

    <div class="slr-filter-bar anim-2">
        <div class="slr-filter-left">
            <div style="display:flex; align-items:center; gap:10px;">
                <div class="slr-card-icon" style="background:#e0e7ff; color:#4f46e5; width:36px; height:36px;"><i class="fas fa-calendar-alt"></i></div>
                <strong style="color: var(--slr-dark); font-size: 15px;">Timeline Filter:</strong>
            </div>
            <asp:DropDownList ID="ddlDateFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlDateFilter_SelectedIndexChanged" CssClass="slr-form-control">
                <asp:ListItem Text="Today's Overview" Value="Today" Selected="True"></asp:ListItem>
                <asp:ListItem Text="Yesterday" Value="Yesterday"></asp:ListItem>
                <asp:ListItem Text="This Week" Value="ThisWeek"></asp:ListItem>
                <asp:ListItem Text="This Month" Value="ThisMonth"></asp:ListItem>
                <asp:ListItem Text="All Time Record" Value="AllTime"></asp:ListItem>
                <asp:ListItem Text="Custom Dates..." Value="Custom"></asp:ListItem>
            </asp:DropDownList>
        </div>

        <asp:Panel ID="pnlCustomDate" runat="server" Visible="false" style="display: flex; gap: 12px; align-items: center; flex-wrap: wrap;">
            <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" CssClass="slr-form-control"></asp:TextBox>
            <span style="color: var(--slr-text-muted); font-weight: 700; font-size: 13px; text-transform: uppercase;">To</span>
            <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" CssClass="slr-form-control"></asp:TextBox>
            <asp:Button ID="btnFilter" runat="server" Text="Apply Filter" OnClick="btnFilter_Click" CssClass="slr-btn-primary" />
        </asp:Panel>
    </div>

    <div class="slr-stats-grid anim-3">
        
        <div class="slr-stat-tile danger" onclick="location.href='orders.aspx'">
            <div class="slr-stat-icon-wrap icon-danger"><i class="fas fa-bell"></i></div>
            <div class="slr-stat-label">New Orders</div>
            <div class="slr-stat-value"><asp:Label ID="lblNewOrders" runat="server" Text="0" /></div>
        </div>
        
        <div class="slr-stat-tile warning" onclick="location.href='orders.aspx'">
            <div class="slr-stat-icon-wrap icon-warning"><i class="fas fa-spinner"></i></div>
            <div class="slr-stat-label">Preparing / Pending</div>
            <div class="slr-stat-value"><asp:Label ID="lblPendingOrders" runat="server" Text="0" /></div>
        </div>
        
        <div class="slr-stat-tile success" onclick="location.href='orders.aspx'">
            <div class="slr-stat-icon-wrap icon-success"><i class="fas fa-check-double"></i></div>
            <div class="slr-stat-label">Successfully Delivered</div>
            <div class="slr-stat-value"><asp:Label ID="lblDeliveredOrders" runat="server" Text="0" /></div>
        </div>

        <div class="slr-stat-tile dark" onclick="location.href='orders.aspx'">
            <div class="slr-stat-icon-wrap icon-dark"><i class="fas fa-ban"></i></div>
            <div class="slr-stat-label">Cancelled Orders</div>
            <div class="slr-stat-value"><asp:Label ID="lblCancelledOrders" runat="server" Text="0" /></div>
        </div>
        
        <div class="slr-stat-tile primary" onclick="location.href='inventory.aspx'">
            <div class="slr-stat-icon-wrap icon-primary"><i class="fas fa-wallet"></i></div>
            <div class="slr-stat-label">Total Stock Value</div>
            <div class="slr-stat-value">₹<asp:Label ID="lblTotalValue" runat="server" Text="0" /></div>
        </div>
        
    </div>

    <div class="slr-content-area anim-4">
        
        <div class="slr-glass-card">
            <div class="slr-card-header">
                <h3 class="slr-card-title">
                    <div class="slr-card-icon"><i class="fas fa-chart-pie"></i></div>
                    Order Status Analytics
                </h3>
            </div>
            <div class="slr-chart-canvas-wrap">
                <canvas id="slrOrderChart"></canvas>
            </div>
        </div>

        <div class="slr-glass-card">
            <div class="slr-card-header">
                <h3 class="slr-card-title">
                    <div class="slr-card-icon" style="background:#fef3c7; color:#f59e0b;"><i class="fas fa-bolt"></i></div>
                    Command Center
                </h3>
            </div>
            
            <div class="slr-actions-grid">
                <a href="addproduct.aspx" class="slr-action-btn">
                    <div class="slr-action-btn-icon btn-icon-1"><i class="fas fa-layer-group"></i></div>
                    <span>Add Product</span>
                    <small>Create new item</small>
                </a>
                
                <a href="orders.aspx" class="slr-action-btn">
                    <div class="slr-action-btn-icon btn-icon-2"><i class="fas fa-clipboard-list"></i></div>
                    <span>Live Orders</span>
                    <small>Process queue</small>
                </a>
                
                <a href="inventory.aspx" class="slr-action-btn">
                    <div class="slr-action-btn-icon btn-icon-3"><i class="fas fa-boxes"></i></div>
                    <span>Inventory</span>
                    <small><asp:Label ID="lblTotalProducts" runat="server" Text="0" /> Items live</small>
                </a>
                
                <a href="seereviews.aspx" class="slr-action-btn">
                    <div class="slr-action-btn-icon btn-icon-4"><i class="fas fa-star text-warning"></i></div>
                    <span>Reviews</span>
                    <small><asp:Label ID="lblAvgRating" runat="server" Text="0.0" /> Avg Rating</small>
                </a>
            </div>
        </div>
    </div>

    <div class="slr-glass-card anim-4" style="animation-delay: 0.4s; opacity: 0;">
        <div class="slr-card-header">
            <h3 class="slr-card-title">
                <div class="slr-card-icon" style="background:#d1fae5; color:#10b981;"><i class="fas fa-receipt"></i></div>
                Filtered Orders Log
            </h3>
            <a href="orders.aspx" class="slr-view-all-btn">View All <i class="fas fa-arrow-right"></i></a>
        </div>
        
        <div class="slr-table-responsive">
            <asp:GridView ID="gvRecentOrders" runat="server" AutoGenerateColumns="false" 
                CssClass="slr-data-table" GridLines="None" ShowHeaderWhenEmpty="true">
                <Columns>
                    <asp:BoundField DataField="OrderID" HeaderText="Order #" ItemStyle-CssClass="slr-order-id" />
                    <asp:TemplateField HeaderText="Customer Details">
                        <ItemTemplate>
                            <div class="slr-customer-cell">
                                <div class="slr-avatar-sm"><%# GetInitials(Eval("CustomerName")) %></div>
                                <span><%# Eval("CustomerName") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="FinalGrandTotal" HeaderText="Net Amount" 
                        DataFormatString="₹{0:N0}" ItemStyle-Font-Bold="true" ItemStyle-ForeColor="#0f172a" />
                    <asp:TemplateField HeaderText="Live Status">
                        <ItemTemplate>
                            <%# GetStatusChip(Eval("OrderStatus").ToString()) %>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
                <EmptyDataTemplate>
                    <div style="text-align:center; padding: 50px 20px; color: var(--slr-text-muted);">
                        <i class="fas fa-ghost fa-4x mb-3" style="opacity: 0.2;"></i>
                        <h4 style="font-weight: 700; color: var(--slr-dark);">It's quiet... too quiet.</h4>
                        <p>No orders found for this specific date range.</p>
                    </div>
                </EmptyDataTemplate>
            </asp:GridView>
        </div>
    </div>

</div>

<script type="text/javascript">
    document.addEventListener("DOMContentLoaded", function () {
        var ctx = document.getElementById('slrOrderChart').getContext('2d');
        
        var labels = <%= ChartLabels %>;
        var dataValues = <%= ChartData %>;

        if(dataValues.length === 0 || dataValues.reduce((a,b) => a+b, 0) === 0) {
            labels = ["No Orders Data"];
            dataValues = [1];
        }

        var bgColors = [];
        labels.forEach(function(label) {
            let l = label.toLowerCase();
            if(l.includes('placed')) bgColors.push('#ef4444'); // Vivid Red
            else if(l.includes('accept') || l.includes('prepar') || l.includes('out')) bgColors.push('#f59e0b'); // Amber
            else if(l.includes('deliver')) bgColors.push('#10b981'); // Emerald
            else if(l.includes('cancel')) bgColors.push('#64748b'); // Slate
            else bgColors.push('#4f46e5'); // Indigo Default
        });

        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: labels,
                datasets: [{
                    data: dataValues,
                    backgroundColor: bgColors,
                    borderWidth: 5,
                    borderColor: '#ffffff',
                    hoverOffset: 15,
                    borderRadius: 5 // Rounded cuts for premium feel
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '70%',
                layout: { padding: 20 },
                plugins: { 
                    legend: { 
                        position: 'right',
                        labels: { padding: 25, usePointStyle: true, pointStyle: 'circle', font: { family: "'Plus Jakarta Sans', sans-serif", size: 14, weight: '700' }, color: '#334155' }
                    },
                    tooltip: {
                        backgroundColor: 'rgba(15, 23, 42, 0.95)',
                        padding: 16,
                        titleFont: { size: 14, family: "'Plus Jakarta Sans', sans-serif" },
                        bodyFont: { size: 15, weight: 'bold', family: "'Plus Jakarta Sans', sans-serif" },
                        cornerRadius: 12,
                        displayColors: true,
                        boxPadding: 6,
                        callbacks: {
                            label: function(context) {
                                if(context.label === "No Orders Data") return " 0 Orders found";
                                let value = context.raw;
                                let total = context.chart._metasets[context.datasetIndex].total;
                                let percentage = Math.round((value / total) * 100) + '%';
                                return ' ' + value + ' Orders (' + percentage + ')';
                            }
                        }
                    }
                }
            }
        });
    });
</script>

</asp:Content>