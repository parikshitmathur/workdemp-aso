<%@ Page Title="Seller Dashboard" Language="C#" MasterPageFile="~/seller/seller.master" 
    AutoEventWireup="true" CodeFile="sellerdashboard.aspx.cs" Inherits="seller_sellerdashboard" %>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet" />
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<style>
    /* ============================
       PREMIUM DASHBOARD CSS
    ============================ */
    :root {
        --slr-primary: #6366f1;
        --slr-primary-light: #e0e7ff;
        --slr-success: #10b981;
        --slr-success-light: #d1fae5;
        --slr-warning: #f59e0b;
        --slr-warning-light: #fef3c7;
        --slr-danger: #ef4444;
        --slr-danger-light: #fee2e2;
        --slr-bg: #f8fafc;
        --slr-card: #ffffff;
        --slr-text: #0f172a;
        --slr-text-muted: #64748b;
        --slr-border: #f1f5f9;
        --slr-shadow: 0 4px 6px -1px rgba(0,0,0,0.05), 0 2px 4px -1px rgba(0,0,0,0.03);
        --slr-shadow-hover: 0 20px 25px -5px rgba(0,0,0,0.1), 0 10px 10px -5px rgba(0,0,0,0.04);
    }

    * { box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
    
    .slr-dashboard-wrap { padding: 24px; max-width: 1400px; margin: 0 auto; background: var(--slr-bg); min-height: 100vh; }

    /* Header */
    .slr-header-block { display: flex; justify-content: space-between; align-items: center; margin-bottom: 32px; flex-wrap: wrap; gap: 15px; }
    .slr-header-title { font-size: 28px; font-weight: 800; color: var(--slr-text); margin: 0; letter-spacing: -0.5px; }
    .slr-header-subtitle { color: var(--slr-text-muted); font-size: 15px; margin-top: 4px; font-weight: 500; }
    
    .slr-sync-badge { display: inline-flex; align-items: center; gap: 8px; background: white; color: var(--slr-primary); padding: 10px 20px; border-radius: 100px; font-weight: 700; font-size: 14px; box-shadow: var(--slr-shadow); border: 1px solid var(--slr-border); }
    .slr-sync-icon { animation: slr-spin 2s linear infinite; }
    @keyframes slr-spin { 100% { transform: rotate(360deg); } }

    /* Stats Grid */
    .slr-stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 24px; margin-bottom: 32px; }
    .slr-stat-tile { background: var(--slr-card); border-radius: 20px; padding: 24px; box-shadow: var(--slr-shadow); transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1); cursor: pointer; border: 1px solid var(--slr-border); position: relative; overflow: hidden; }
    .slr-stat-tile:hover { transform: translateY(-5px); box-shadow: var(--slr-shadow-hover); }
    
    /* Accent Borders */
    .slr-stat-tile::before { content: ''; position: absolute; top: 0; left: 0; width: 100%; height: 4px; opacity: 0; transition: 0.3s; }
    .slr-stat-tile:hover::before { opacity: 1; }
    .slr-stat-tile.warning-accent::before { background: var(--slr-danger); }
    .slr-stat-tile.primary-accent::before { background: var(--slr-warning); }
    .slr-stat-tile.success-accent::before { background: var(--slr-success); }

    .slr-stat-icon-wrap { width: 54px; height: 54px; border-radius: 16px; display: flex; align-items: center; justify-content: center; font-size: 22px; margin-bottom: 20px; }
    .rose { background: var(--slr-danger-light); color: var(--slr-danger); }
    .amber { background: var(--slr-warning-light); color: var(--slr-warning); }
    .emerald { background: var(--slr-success-light); color: var(--slr-success); }
    .sky { background: #e0f2fe; color: #0284c7; }

    .slr-stat-label { font-size: 13px; font-weight: 600; color: var(--slr-text-muted); text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 8px; }
    .slr-stat-value { font-size: 32px; font-weight: 800; color: var(--slr-text); letter-spacing: -1px; }
    .slr-stat-value.warning { color: var(--slr-warning); }
    .slr-stat-value.success { color: var(--slr-success); }

    /* Content Area (Chart + Actions) */
    .slr-content-area { display: grid; grid-template-columns: 2fr 1fr; gap: 24px; margin-bottom: 32px; }

    .slr-chart-card, .slr-actions-panel, .slr-orders-card { background: var(--slr-card); border-radius: 24px; padding: 28px; box-shadow: var(--slr-shadow); border: 1px solid var(--slr-border); }
    
    .slr-chart-header, .slr-orders-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px; }
    .slr-chart-title, .slr-actions-title, .slr-orders-title { font-size: 18px; font-weight: 800; color: var(--slr-text); margin: 0; }
    
    .slr-period-select { padding: 8px 16px; border: 1px solid #e2e8f0; border-radius: 10px; background: #f8fafc; font-size: 13px; font-weight: 600; color: var(--slr-text); cursor: pointer; outline: none; transition: 0.2s; }
    .slr-period-select:hover { border-color: var(--slr-primary); }

    .slr-chart-canvas-wrap { position: relative; height: 300px; width: 100%; }
    .slr-chart-placeholder { display: flex; align-items: center; justify-content: center; height: 100%; color: var(--slr-text-muted); font-size: 15px; font-weight: 500; background: #f8fafc; border-radius: 16px; border: 1px dashed #e2e8f0; }

    /* Quick Actions */
    .slr-actions-list { display: flex; flex-direction: column; gap: 12px; margin-top: 20px; }
    .slr-action-btn { display: flex; align-items: center; gap: 16px; padding: 16px; background: #f8fafc; border: 1px solid transparent; border-radius: 16px; cursor: pointer; transition: all 0.2s ease; font-size: 15px; font-weight: 600; color: var(--slr-text); text-decoration: none; }
    .slr-action-btn:hover { background: #ffffff; border-color: var(--slr-primary-light); box-shadow: 0 4px 12px rgba(99, 102, 241, 0.1); transform: translateX(5px); }
    .slr-action-icon { width: 40px; height: 40px; border-radius: 12px; background: var(--slr-primary-light); display: flex; align-items: center; justify-content: center; font-size: 18px; color: var(--slr-primary); }

    /* GridView / Table Styling */
    .slr-orders-card { overflow-x: auto; }
    .slr-view-btn { padding: 8px 20px; border: none; background: var(--slr-primary-light); border-radius: 10px; cursor: pointer; font-size: 13px; font-weight: 700; color: var(--slr-primary); transition: all 0.2s; }
    .slr-view-btn:hover { background: var(--slr-primary); color: white; }

    .slr-data-table { width: 100%; border-collapse: separate; border-spacing: 0; min-width: 600px; }
    .slr-data-table th { text-align: left; padding: 16px; font-size: 12px; font-weight: 700; color: var(--slr-text-muted); text-transform: uppercase; border-bottom: 2px solid var(--slr-border); background: #f8fafc; }
    .slr-data-table th:first-child { border-top-left-radius: 12px; border-bottom-left-radius: 12px; }
    .slr-data-table th:last-child { border-top-right-radius: 12px; border-bottom-right-radius: 12px; }
    
    .slr-data-table td { padding: 20px 16px; border-bottom: 1px solid var(--slr-border); font-size: 14px; color: var(--slr-text); font-weight: 500; vertical-align: middle; }
    .slr-data-table tr:last-child td { border-bottom: none; }
    .slr-data-table tr:hover td { background: #f8fafc; }

    .slr-order-id { font-weight: 800 !important; color: var(--slr-text); }
    
    .slr-customer-cell { display: flex; align-items: center; gap: 12px; }
    .slr-avatar-sm { width: 36px; height: 36px; border-radius: 50%; background: linear-gradient(135deg, var(--slr-primary), #4f46e5); display: flex; align-items: center; justify-content: center; color: white; font-weight: 700; font-size: 14px; box-shadow: 0 2px 4px rgba(99,102,241,0.3); }

    /* Status Chips */
    .slr-status-chip { padding: 6px 14px; border-radius: 100px; font-size: 12px; font-weight: 700; display: inline-block; letter-spacing: 0.3px; }
    .slr-status-placed { background: var(--slr-danger-light); color: var(--slr-danger); }
    .slr-status-pending { background: var(--slr-warning-light); color: #b45309; }
    .slr-status-delivered { background: var(--slr-success-light); color: #047857; }
    .slr-status-cancelled { background: #f1f5f9; color: #475569; }

    /* Responsive */
    @media (max-width: 1024px) { 
        .slr-content-area { grid-template-columns: 1fr; } 
    }
    @media (max-width: 768px) {
        .slr-dashboard-wrap { padding: 16px; }
        .slr-header-block { flex-direction: column; align-items: flex-start; }
        .slr-stats-grid { grid-template-columns: repeat(2, 1fr); gap: 16px; }
        .slr-stat-value { font-size: 24px; }
        .slr-stat-tile { padding: 20px; }
        .slr-chart-canvas-wrap { height: 250px; }
        .slr-chart-card, .slr-actions-panel, .slr-orders-card { padding: 20px; }
    }
    @media (max-width: 480px) { 
        .slr-stats-grid { grid-template-columns: 1fr; } 
    }
</style>

<div class="slr-dashboard-wrap">
    
    <div class="slr-header-block">
        <div>
            <h2 class="slr-header-title">🧁 Seller Dashboard</h2>
            <p class="slr-header-subtitle">Manage your bakery orders & products seamlessly</p>
        </div>
        <div class="slr-sync-badge">
            <i class="fas fa-sync-alt slr-sync-icon"></i> Live Sync
        </div>
    </div>

<div class="slr-stats-grid">
        
        <div class="slr-stat-tile warning-accent" onclick="location.href='orders.aspx'">
            <div class="slr-stat-icon-wrap rose"><i class="fas fa-bell"></i></div>
            <div class="slr-stat-label">New Orders</div>
            <div class="slr-stat-value" style="color:var(--slr-danger);"><asp:Label ID="lblNewOrders" runat="server" Text="0" /></div>
        </div>
        
        <div class="slr-stat-tile primary-accent" onclick="location.href='orders.aspx'">
            <div class="slr-stat-icon-wrap amber"><i class="fas fa-spinner"></i></div>
            <div class="slr-stat-label">In Progress</div>
            <div class="slr-stat-value warning"><asp:Label ID="lblPendingOrders" runat="server" Text="0" /></div>
        </div>
        
        <div class="slr-stat-tile success-accent" onclick="location.href='orders.aspx'">
            <div class="slr-stat-icon-wrap emerald"><i class="fas fa-check-circle"></i></div>
            <div class="slr-stat-label">Delivered</div>
            <div class="slr-stat-value success"><asp:Label ID="lblDeliveredOrders" runat="server" Text="0" /></div>
        </div>

        <div class="slr-stat-tile" style="border-top: 4px solid #64748b;" onclick="location.href='orders.aspx'">
            <div class="slr-stat-icon-wrap" style="background:#f1f5f9; color:#475569;"><i class="fas fa-times-circle"></i></div>
            <div class="slr-stat-label">Cancelled</div>
            <div class="slr-stat-value" style="color:#475569;"><asp:Label ID="lblCancelledOrders" runat="server" Text="0" /></div>
        </div>
        
        <div class="slr-stat-tile" onclick="location.href='inventory.aspx'">
            <div class="slr-stat-icon-wrap sky"><i class="fas fa-indian-rupee-sign"></i></div>
            <div class="slr-stat-label">Inventory Value</div>
            <div class="slr-stat-value">₹<asp:Label ID="lblTotalValue" runat="server" Text="0" /></div>
        </div>
        
    </div>

    <div class="slr-content-area">
        
        <div class="slr-chart-card">
            <div class="slr-chart-header">
                <h3 class="slr-chart-title"><i class="fas fa-chart-pie me-2 text-primary"></i> Order Trends</h3>
                <select class="slr-period-select" id="slrPeriodSelect">
                    <option value="7">Last 7 Days</option>
                    <option value="30">Last 30 Days</option>
                </select>
            </div>
            <div class="slr-chart-canvas-wrap">
                <canvas id="slrOrderChart"></canvas>
                <div id="slrChartPlaceholder" class="slr-chart-placeholder" style="display:none;">
                    <i class="fas fa-chart-line me-2"></i> Not enough data to show chart
                </div>
            </div>
        </div>

        <div>
            <div class="slr-actions-panel">
                <h4 class="slr-actions-title"><i class="fas fa-bolt text-warning me-2"></i> Quick Actions</h4>
                <div class="slr-actions-list">
                    <a href="addproduct.aspx" class="slr-action-btn">
                        <div class="slr-action-icon"><i class="fas fa-plus"></i></div>
                        <span>Add New Product</span>
                    </a>
                    <a href="orders.aspx" class="slr-action-btn">
                        <div class="slr-action-icon" style="background:#fffbeb; color:var(--slr-warning);"><i class="fas fa-tasks"></i></div>
                        <span>Manage Live Orders</span>
                    </a>
                    <a href="inventory.aspx" class="slr-action-btn">
                        <div class="slr-action-icon" style="background:#f0f9ff; color:#0ea5e9;"><i class="fas fa-box"></i></div>
                        <span>Update Stock (<asp:Label ID="lblTotalProducts" runat="server" Text="0" /> items)</span>
                    </a>
                    <a href="seereviews.aspx" class="slr-action-btn">
                        <div class="slr-action-icon" style="background:#fce7f3; color:#e11d48;"><i class="fas fa-star"></i></div>
                        <span>Avg Rating: <asp:Label ID="lblAvgRating" runat="server" Text="0.0" /> ★</span>
                    </a>
                </div>
            </div>
        </div>
    </div>

    <div class="slr-orders-card">
        <div class="slr-orders-header">
            <h3 class="slr-orders-title"><i class="fas fa-history text-secondary me-2"></i> Recent Live Orders</h3>
            <a href="orders.aspx" class="slr-view-btn text-decoration-none">View Full Dashboard <i class="fas fa-arrow-right ms-1"></i></a>
        </div>
        
        <asp:GridView ID="gvRecentOrders" runat="server" AutoGenerateColumns="false" 
            CssClass="slr-data-table" GridLines="None" ShowHeaderWhenEmpty="true">
            <Columns>
                <asp:BoundField DataField="OrderID" HeaderText="Order ID" ItemStyle-CssClass="slr-order-id" />
                <asp:TemplateField HeaderText="Customer">
                    <ItemTemplate>
                        <div class="slr-customer-cell">
                            <div class="slr-avatar-sm"><%# GetInitials(Eval("CustomerName")) %></div>
                            <span><%# Eval("CustomerName") %></span>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:BoundField DataField="FinalGrandTotal" HeaderText="Total Bill" 
                    DataFormatString="₹{0:N0}" ItemStyle-Font-Bold="true" ItemStyle-ForeColor="#10b981" />
                <asp:TemplateField HeaderText="Current Status">
                    <ItemTemplate>
                        <%# GetStatusChip(Eval("OrderStatus").ToString()) %>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <EmptyDataTemplate>
                <div class="text-center p-4 text-muted">
                    <i class="fas fa-inbox fa-3x mb-3 opacity-50"></i>
                    <h5>No orders yet!</h5>
                </div>
            </EmptyDataTemplate>
        </asp:GridView>
    </div>

</div>

<script type="text/javascript">
    var slrChartInstance = null;

    document.addEventListener("DOMContentLoaded", function () {
        loadChartData(7);

        document.getElementById('slrPeriodSelect').addEventListener('change', function (e) {
            loadChartData(parseInt(e.target.value));
        });
    });

    function loadChartData(days) {
        var canvas = document.getElementById('slrOrderChart');
        var placeholder = document.getElementById('slrChartPlaceholder');
        canvas.style.opacity = '0.5';

        fetch("<%= ResolveUrl("~/seller/sellerdashboard.aspx/GetOrderChartData") %>", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ days: days })
        })
        .then(res => res.json())
        .then(function (response) {
            canvas.style.opacity = '1';
            if (response.d && response.d.labels && response.d.labels.length > 0) {
                placeholder.style.display = 'none';
                canvas.style.display = 'block';
                renderSlrChart(response.d.labels, response.d.data);
            } else {
                canvas.style.display = 'none';
                placeholder.style.display = 'flex';
            }
        })
        .catch(function (err) {
            canvas.style.opacity = '1';
            canvas.style.display = 'none';
            placeholder.style.display = 'flex';
            placeholder.innerHTML = '<i class="fas fa-exclamation-circle me-2 text-danger"></i> Error loading chart data';
        });
    }

    function renderSlrChart(labels, data) {
        var ctx = document.getElementById('slrOrderChart').getContext('2d');
        
        // Purana chart destroy karo
        if (slrChartInstance) slrChartInstance.destroy();

        // 🔥 DYNAMIC COLORS: Status ke hisaab se color set karna
        var bgColors = [];
        labels.forEach(function(label) {
            var l = label.toLowerCase();
            if(l.includes('placed')) bgColors.push('#ef4444'); // Red for New
            else if(l.includes('accept') || l.includes('prepar') || l.includes('out')) bgColors.push('#f59e0b'); // Orange for Pending
            else if(l.includes('deliver')) bgColors.push('#10b981'); // Green for Delivered
            else if(l.includes('cancel')) bgColors.push('#64748b'); // Grey for Cancelled
            else bgColors.push('#6366f1'); // Blue default
        });

        // 🔥 NAYA DOUGHNUT (CIRCLE) CHART
        slrChartInstance = new Chart(ctx, {
            type: 'doughnut', // Type change kar diya circle ke liye
            data: {
                labels: labels,
                datasets: [{
                    data: data,
                    backgroundColor: bgColors,
                    borderWidth: 3,
                    borderColor: '#ffffff',
                    hoverOffset: 8 // Hover karne pe thoda bahar aayega
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '65%', // Circle ke beech ki khali jagah (Modern look)
                plugins: { 
                    legend: { 
                        display: true,
                        position: 'right', // Legend right side mein dikhega
                        labels: { 
                            usePointStyle: true, 
                            padding: 20,
                            font: { family: "'Plus Jakarta Sans', sans-serif", size: 13 }
                        }
                    }, 
                    tooltip: { 
                        backgroundColor: '#1e293b',
                        titleFont: { size: 13, family: "'Plus Jakarta Sans', sans-serif" },
                        bodyFont: { size: 14, weight: 'bold', family: "'Plus Jakarta Sans', sans-serif" },
                        padding: 12,
                        cornerRadius: 8,
                        callbacks: {
                            // 🔥 YAHAN PERCENTAGE (%) BANEGA
                            label: function(context) {
                                let label = context.label || '';
                                let value = context.raw || 0;
                                let total = context.chart._metasets[context.datasetIndex].total;
                                let percentage = Math.round((value / total) * 100) + '%';
                                return label + ': ' + value + ' Orders (' + percentage + ')';
                            }
                        }
                    } 
                }
            }
        });

        console.log("Circle Chart rendered successfully!");
    }
</script>

</asp:Content>