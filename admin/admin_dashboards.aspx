<%@ Page Title="Super Admin Dashboard" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="admin_dashboards.aspx.cs" Inherits="admin_dashboards" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        /* === PREMIUM DASHBOARD CONTENT CSS === */
        .bky-dashboard-wrapper { max-width: 1400px; margin: 0 auto; padding: 20px; font-family: 'Plus Jakarta Sans', sans-serif; color: #1e293b; }
        
        .bky-header-area { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; flex-wrap: wrap; gap: 15px; }
        .bky-main-heading { font-size: 28px; font-weight: 800; color: #0f172a; letter-spacing: -0.5px; margin: 0; }
        .bky-datetime-display { background: white; padding: 8px 16px; border-radius: 50px; color: #475569; font-size: 14px; font-weight: 600; box-shadow: 0 2px 10px rgba(0,0,0,0.03); display: flex; align-items: center; gap: 8px; }
        
        /* Metric Cards */
        .bky-metrics-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 20px; margin-bottom: 30px; }
        .bky-metric-box { padding: 25px; border-radius: 20px; color: white; position: relative; overflow: hidden; transition: all 0.3s ease; border: 1px solid rgba(255,255,255,0.1); }
        .bky-metric-box:hover { transform: translateY(-5px); box-shadow: 0 15px 30px rgba(0,0,0,0.15); }
        
        .purple-gradient { background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%); }
        .green-gradient { background: linear-gradient(135deg, #10b981 0%, #059669 100%); }
        .cyan-gradient { background: linear-gradient(135deg, #0ea5e9 0%, #0284c7 100%); }
        .red-gradient { background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%); }
        
        .bky-metric-label { font-size: 13px; font-weight: 700; margin-bottom: 10px; opacity: 0.9; text-transform: uppercase; letter-spacing: 0.5px; }
        .bky-metric-number { font-size: 36px; font-weight: 800; margin-bottom: 5px; }
        .bky-metric-icon { position: absolute; right: 20px; bottom: -10px; font-size: 80px; opacity: 0.15; transform: rotate(-15deg); }
        
        /* Content Grids */
        .bky-content-grid { display: grid; grid-template-columns: 1fr 2fr; gap: 25px; margin-bottom: 30px; }
        .bky-panel { background: white; border-radius: 24px; padding: 25px; box-shadow: 0 4px 15px rgba(0,0,0,0.03); border: 1px solid #e2e8f0; }
        
        .bky-section-heading { font-size: 18px; font-weight: 800; color: #0f172a; margin-bottom: 20px; display: flex; align-items: center; gap: 10px; }
        
        /* Chart Area */
        .bky-chart-wrapper { position: relative; height: 320px; width: 100%; display: flex; align-items: center; justify-content: center; }
        
        /* Tables */
        .table-responsive { overflow-x: auto; }
        .bky-data-table { width: 100%; border-collapse: separate; border-spacing: 0; min-width: 600px; }
        .bky-data-table th { padding: 15px; text-align: left; font-size: 12px; font-weight: 700; color: #64748b; text-transform: uppercase; border-bottom: 2px solid #f1f5f9; background: #f8fafc; }
        .bky-data-table td { padding: 16px 15px; text-align: left; border-bottom: 1px solid #f1f5f9; font-size: 14px; font-weight: 600; color: #334155; vertical-align: middle; }
        .bky-data-table tr:hover td { background: #f8fafc; }
        
        .shop-name { color: #4f46e5; font-weight: 800; }
        .cancel-count { color: #ef4444; background: #fee2e2; padding: 4px 10px; border-radius: 20px; font-size: 12px; }
        
        /* Status Badges */
        .bky-status-badge { padding: 6px 14px; border-radius: 100px; font-size: 12px; font-weight: 700; display: inline-block; }
        .bky-status-placed { background: #fee2e2; color: #dc2626; }
        .bky-status-pending { background: #fef3c7; color: #d97706; }
        .bky-status-delivered { background: #d1fae5; color: #059669; }
        .bky-status-cancelled { background: #e2e8f0; color: #475569; }
        
        .bky-avatar-mini { width: 35px; height: 35px; border-radius: 50%; background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%); display: inline-flex; align-items: center; justify-content: center; color: white; font-weight: 700; font-size: 13px; margin-right: 10px; }
        
        @media (max-width: 1024px) { .bky-content-grid { grid-template-columns: 1fr; } }
        @media (max-width: 600px) {
            .bky-metrics-row { grid-template-columns: 1fr; }
            .bky-main-heading { font-size: 24px; }
            .bky-metric-number { font-size: 32px; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="bky-dashboard-wrapper">
        
        <div class="bky-header-area">
            <h1 class="bky-main-heading"><i class="fas fa-shield-alt text-primary mr-2"></i> Master Control Panel</h1>
            <div class="bky-datetime-display">
                <i class="far fa-clock text-primary"></i>
                <span id="currentDate"><%= DateTime.Now.ToString("dd MMM yyyy, hh:mm tt") %></span>
            </div>
        </div>

        <div class="bky-panel" style="margin-bottom: 30px; display: flex; flex-wrap: wrap; gap: 15px; align-items: center; padding: 15px 25px;">
            <strong style="color: #334155; font-size: 15px;"><i class="fas fa-filter text-primary"></i> Filter Data:</strong>
            
            <asp:DropDownList ID="ddlDateFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlDateFilter_SelectedIndexChanged" CssClass="form-control" style="padding: 8px 12px; border-radius: 8px; border: 1px solid #cbd5e1; outline: none; font-family: 'Plus Jakarta Sans', sans-serif;">
                <asp:ListItem Text="Today (Roj Ka)" Value="Today" Selected="True"></asp:ListItem>
                <asp:ListItem Text="Yesterday" Value="Yesterday"></asp:ListItem>
                <asp:ListItem Text="This Week" Value="ThisWeek"></asp:ListItem>
                <asp:ListItem Text="This Month" Value="ThisMonth"></asp:ListItem>
                <asp:ListItem Text="All Time" Value="AllTime"></asp:ListItem>
                <asp:ListItem Text="Custom Dates" Value="Custom"></asp:ListItem>
            </asp:DropDownList>

            <asp:Panel ID="pnlCustomDate" runat="server" Visible="false" style="display: flex; gap: 10px; align-items: center; flex-wrap: wrap;">
                <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" style="padding: 8px 12px; border-radius: 8px; border: 1px solid #cbd5e1; outline: none;"></asp:TextBox>
                <span style="color: #64748b; font-weight: bold;">To</span>
                <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" style="padding: 8px 12px; border-radius: 8px; border: 1px solid #cbd5e1; outline: none;"></asp:TextBox>
                <asp:Button ID="btnFilter" runat="server" Text="Apply Filter" OnClick="btnFilter_Click" style="padding: 8px 20px; background: #4f46e5; color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600;" />
            </asp:Panel>
        </div>

        <div class="bky-metrics-row">
            <div class="bky-metric-box green-gradient">
                <div class="bky-metric-label">Portal Revenue (Delivered)</div>
                <div class="bky-metric-number">₹<asp:Label ID="lblRevenue" runat="server" Text="0" /></div>
                <i class="fas fa-chart-line bky-metric-icon"></i>
            </div>
            <div class="bky-metric-box purple-gradient">
                <div class="bky-metric-label">Total Portal Orders</div>
                <div class="bky-metric-number"><asp:Label ID="lblTotalOrders" runat="server" Text="0" /></div>
                <i class="fas fa-boxes bky-metric-icon"></i>
            </div>
            <div class="bky-metric-box cyan-gradient">
                <div class="bky-metric-label">Active Bakeries</div>
                <div class="bky-metric-number"><asp:Label ID="lblActiveSellers" runat="server" Text="0" /></div>
                <i class="fas fa-store-alt bky-metric-icon"></i>
            </div>
            <div class="bky-metric-box red-gradient">
                <div class="bky-metric-label">Total Cancelled Orders</div>
                <div class="bky-metric-number"><asp:Label ID="lblCancelled" runat="server" Text="0" /></div>
                <i class="fas fa-times-circle bky-metric-icon"></i>
            </div>
        </div>

        <div class="bky-content-grid">
            
            <div class="bky-panel">
                <h3 class="bky-section-heading"><i class="fas fa-chart-pie text-primary"></i> Order Success Rate</h3>
                <div class="bky-chart-wrapper">
                    <canvas id="adminOrderChart"></canvas>
                </div>
            </div>

            <div class="bky-panel">
                <h3 class="bky-section-heading"><i class="fas fa-crown text-warning"></i> Top Bakery Performance</h3>
                <div class="table-responsive">
                    <asp:GridView ID="gvTopSellers" runat="server" AutoGenerateColumns="false" CssClass="bky-data-table" GridLines="None">
                        <Columns>
                            <asp:TemplateField HeaderText="Bakery Name">
                                <ItemTemplate>
                                    <i class="fas fa-store text-muted mr-2"></i> <span class="shop-name"><%# Eval("ShopName") %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="TotalOrders" HeaderText="Total Orders" />
                            <asp:BoundField DataField="Revenue" HeaderText="Revenue" DataFormatString="₹{0:N0}" ItemStyle-ForeColor="#059669" />
                            <asp:TemplateField HeaderText="Cancelled">
                                <ItemTemplate>
                                    <span class="cancel-count"><i class="fas fa-ban"></i> <%# Eval("CancelledCount") %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                        <EmptyDataTemplate>
                            <div style="text-align:center; padding: 20px; color:#94a3b8;">No seller data found for this period.</div>
                        </EmptyDataTemplate>
                    </asp:GridView>
                </div>
            </div>
            
        </div>

        <div class="bky-panel" style="margin-bottom: 50px;">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:20px;">
                <h3 class="bky-section-heading" style="margin:0;"><i class="fas fa-history text-secondary"></i> Portal Orders</h3>
                <a href="orders.aspx" style="text-decoration:none; font-size:13px; font-weight:700; color:#6366f1;">View All Orders</a>
            </div>
            <div class="table-responsive">
                <asp:GridView ID="gvAllOrders" runat="server" AutoGenerateColumns="false" CssClass="bky-data-table" GridLines="None">
                    <Columns>
                        <asp:BoundField DataField="OrderID" HeaderText="Order ID" ItemStyle-Font-Bold="true" />
                        <asp:TemplateField HeaderText="Customer">
                            <ItemTemplate>
                                <span class="bky-avatar-mini"><%# GetInitials(Eval("CustomerName").ToString()) %></span>
                                <%# Eval("CustomerName") %>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Sold By (Bakery)">
                            <ItemTemplate>
                                <span class="shop-name"><%# Eval("ShopName") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="FinalGrandTotal" HeaderText="Bill Amount" DataFormatString="₹{0:N0}" />
                        <asp:TemplateField HeaderText="Live Status">
                            <ItemTemplate>
                                <%# GetStatusBadge(Eval("OrderStatus").ToString()) %>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataTemplate>
                        <div style="text-align:center; padding: 30px; color:#94a3b8;">No orders found for this period.</div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>

    </div>

    <script type="text/javascript">
        document.addEventListener('DOMContentLoaded', function() {
            var ctx = document.getElementById('adminOrderChart').getContext('2d');
            
            var labels = <%= ChartLabels %>;
            var dataValues = <%= ChartData %>;

            if(dataValues.length === 0 || dataValues.reduce((a,b) => a+b, 0) === 0) {
                labels = ["No Orders Yet"];
                dataValues = [1];
            }

            var bgColors = [];
            labels.forEach(function(label) {
                let l = label.toLowerCase();
                if(l.includes('deliver')) bgColors.push('#10b981'); // Green
                else if(l.includes('cancel')) bgColors.push('#ef4444'); // Red
                else if(l.includes('prepar') || l.includes('accept') || l.includes('out')) bgColors.push('#f59e0b'); // Orange
                else if(l.includes('placed')) bgColors.push('#6366f1'); // Blue
                else bgColors.push('#cbd5e1'); // Default Grey
            });

            new Chart(ctx, {
                type: 'doughnut',
                data: {
                    labels: labels,
                    datasets: [{
                        data: dataValues,
                        backgroundColor: bgColors,
                        borderWidth: 4,
                        borderColor: '#ffffff',
                        hoverOffset: 10
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    cutout: '65%', // Modern thin circle
                    plugins: { 
                        legend: { 
                            position: 'bottom',
                            labels: { padding: 20, usePointStyle: true, font: { family: "'Plus Jakarta Sans', sans-serif", size: 13, weight: 'bold' } }
                        },
                        tooltip: {
                            backgroundColor: '#1e293b',
                            padding: 15,
                            cornerRadius: 10,
                            bodyFont: { size: 14, family: "'Plus Jakarta Sans', sans-serif" },
                            callbacks: {
                                label: function(context) {
                                    if(context.label === "No Orders Yet") return " 0 Orders";
                                    let value = context.raw;
                                    let total = context.chart._metasets[context.datasetIndex].total;
                                    let percentage = Math.round((value / total) * 100) + '%';
                                    return ' ' + context.label + ': ' + value + ' Orders (' + percentage + ')';
                                }
                            }
                        }
                    }
                }
            });
        });
    </script>
</asp:Content>