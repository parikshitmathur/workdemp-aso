<%@ Page Title="Events Hub Dashboard | BakeLab" Language="C#" MasterPageFile="~/seller/organizer/organizer.master" AutoEventWireup="true" CodeFile="orgdashboard.aspx.cs" Inherits="seller_organizer_orgdashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        /* ============================
           ULTRA PREMIUM ORGANIZER CSS
        ============================ */
        :root { 
            --org-royal: #4f46e5; 
            --org-royal-glow: rgba(79, 70, 229, 0.15);
            --org-p-red: #f43f5e; 
            --org-red-glow: rgba(244, 63, 94, 0.15);
            --org-success: #10b981; 
            --org-success-glow: rgba(16, 185, 129, 0.15);
            --org-warning: #f59e0b;
            --org-warning-glow: rgba(245, 158, 11, 0.15);
            --org-bg: #f4f7fb;
            --org-card: #ffffff;
            --org-text: #0f172a;
            --org-muted: #64748b;
            --org-border: #e2e8f0;
            --org-shadow: 0 4px 20px -2px rgba(0,0,0,0.03);
            --org-shadow-hover: 0 20px 30px -5px rgba(0,0,0,0.08);
        }
        
        * { box-sizing: border-box; font-family: 'Plus Jakarta Sans', sans-serif; }
        .org-dashboard-wrap { padding: 30px 24px; max-width: 1450px; margin: 0 auto; min-height: 100vh; }
        
        /* Animations */
        @keyframes slideUpFade {
            0% { opacity: 0; transform: translateY(30px); }
            100% { opacity: 1; transform: translateY(0); }
        }
        .anim-1 { animation: slideUpFade 0.5s cubic-bezier(0.16, 1, 0.3, 1) forwards; }
        .anim-2 { animation: slideUpFade 0.5s cubic-bezier(0.16, 1, 0.3, 1) 0.1s forwards; opacity: 0; }
        .anim-3 { animation: slideUpFade 0.5s cubic-bezier(0.16, 1, 0.3, 1) 0.2s forwards; opacity: 0; }
        
        /* Header */
        .org-header-block { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; flex-wrap: wrap; gap: 15px; }
        .org-welcome-title { font-weight: 800; color: var(--org-text); margin: 0; font-size: 32px; display: flex; align-items: center; gap: 10px; letter-spacing: -0.5px; }
        .org-welcome-subtitle { color: var(--org-muted); font-size: 15px; margin-top: 6px; font-weight: 500; }
        
        .org-verify-icon { color: #0ea5e9; font-size: 22px; animation: org-pulse 2s infinite; cursor: help; }
        @keyframes org-pulse { 0%, 100% { transform: scale(1); filter: drop-shadow(0 0 5px rgba(14,165,233,0.4)); } 50% { transform: scale(1.1); filter: drop-shadow(0 0 10px rgba(14,165,233,0.8)); } }
        
        /* Floating Filter Panel */
        .org-filter-bar { background: rgba(255, 255, 255, 0.9); backdrop-filter: blur(10px); border-radius: 20px; box-shadow: var(--org-shadow); border: 1px solid rgba(255,255,255,0.5); padding: 18px 25px; margin-bottom: 35px; display: flex; flex-wrap: wrap; gap: 20px; align-items: center; justify-content: space-between; }
        .org-filter-left { display: flex; align-items: center; gap: 15px; flex-wrap: wrap; }
        
        .org-form-control { padding: 10px 18px; border-radius: 12px; border: 1px solid var(--org-border); outline: none; font-size: 14px; font-weight: 600; color: var(--org-text); background: #f8fafc; transition: 0.3s; cursor: pointer; }
        .org-form-control:focus, .org-form-control:hover { border-color: var(--org-royal); background: white; box-shadow: 0 0 0 4px var(--org-royal-glow); }
        .org-btn-primary { padding: 10px 24px; background: linear-gradient(135deg, #6366f1 0%, #4f46e5 100%); color: white; border: none; border-radius: 12px; cursor: pointer; font-weight: 700; font-size: 14px; transition: 0.3s; box-shadow: 0 4px 15px var(--org-royal-glow); }
        .org-btn-primary:hover { transform: translateY(-2px); box-shadow: 0 8px 20px var(--org-royal-glow); }

        /* Stats Grid */
        .org-stats-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 24px; margin-bottom: 35px; }
        
        .org-stat-card { background: var(--org-card); border-radius: 24px; padding: 25px; border: 1px solid var(--org-border); box-shadow: var(--org-shadow); transition: all 0.4s cubic-bezier(0.16, 1, 0.3, 1); display: flex; align-items: center; gap: 20px; cursor: pointer; position: relative; overflow: hidden; z-index: 1; text-decoration: none; }
        
        /* Hover Effects */
        .org-stat-card.blue:hover { transform: translateY(-6px); box-shadow: 0 20px 40px rgba(14, 165, 233, 0.15); border-color: rgba(14, 165, 233, 0.3); }
        .org-stat-card.green:hover { transform: translateY(-6px); box-shadow: 0 20px 40px var(--org-success-glow); border-color: rgba(16, 185, 129, 0.3); }
        .org-stat-card.orange:hover { transform: translateY(-6px); box-shadow: 0 20px 40px var(--org-warning-glow); border-color: rgba(245, 158, 11, 0.3); }
        .org-stat-card.pink:hover { transform: translateY(-6px); box-shadow: 0 20px 40px var(--org-red-glow); border-color: rgba(244, 63, 94, 0.3); }

        .org-icon-box { width: 56px; height: 56px; border-radius: 18px; display: flex; align-items: center; justify-content: center; font-size: 24px; flex-shrink: 0; transition: 0.3s; }
        .org-stat-card:hover .org-icon-box { transform: scale(1.1); }
        
        .org-icon-blue { background: linear-gradient(135deg, #7dd3fc, #0ea5e9); color: white; box-shadow: 0 8px 16px rgba(14,165,233,0.2); }
        .org-icon-green { background: linear-gradient(135deg, #6ee7b7, #10b981); color: white; box-shadow: 0 8px 16px var(--org-success-glow); }
        .org-icon-orange { background: linear-gradient(135deg, #fcd34d, #f59e0b); color: white; box-shadow: 0 8px 16px var(--org-warning-glow); }
        .org-icon-pink { background: linear-gradient(135deg, #fda4af, #f43f5e); color: white; box-shadow: 0 8px 16px var(--org-red-glow); }
        
        .org-stat-details h3 { font-weight: 800; color: var(--org-text); margin: 0 0 5px; font-size: 30px; letter-spacing: -1px; line-height: 1; }
        .org-stat-details p { color: var(--org-muted); font-size: 13px; font-weight: 700; margin: 0; }
        
        /* Main Panel & Table */
        .org-main-panel { background: var(--org-card); border-radius: 24px; padding: 30px; box-shadow: var(--org-shadow); border: 1px solid var(--org-border); transition: 0.3s; }
        .org-main-panel:hover { box-shadow: var(--org-shadow-hover); }
        
        .org-panel-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; flex-wrap: wrap; gap: 12px; }
        .org-panel-title { font-weight: 800; color: var(--org-text); margin: 0; font-size: 20px; display: flex; align-items: center; gap: 10px; }
        
        .org-view-all-btn { padding: 10px 24px; border-radius: 12px; font-weight: 700; font-size: 13px; background: white; border: 1px solid var(--org-border); color: var(--org-text); transition: all 0.2s; cursor: pointer; text-decoration: none; box-shadow: 0 2px 5px rgba(0,0,0,0.02); }
        .org-view-all-btn:hover { background: var(--org-royal); color: white; border-color: var(--org-royal); }
        
        .table-responsive { overflow-x: auto; border-radius: 16px; border: 1px solid var(--org-border); }
        .org-data-table { width: 100%; border-collapse: collapse; min-width: 700px; background: white; }
        .org-data-table th { border: none; background: #f8fafc; color: var(--org-muted); font-size: 12px; text-transform: uppercase; letter-spacing: 0.5px; padding: 18px 20px; text-align: left; font-weight: 800; border-bottom: 2px solid var(--org-border); }
        .org-data-table td { vertical-align: middle; border-bottom: 1px solid var(--org-border); padding: 18px 20px; font-size: 14px; color: var(--org-text); font-weight: 600; transition: 0.2s; }
        .org-data-table tr:hover td { background: #fcfcfc; }
        .org-data-table tr:last-child td { border-bottom: none; }
        
        .org-event-name { font-weight: 800; color: var(--org-royal); font-size: 15px; }
        .org-customer-name { color: var(--org-muted); font-size: 13px; font-weight: 500; }
        
        /* Premium Status Pills */
        .org-status-pill { padding: 8px 16px; border-radius: 50px; font-size: 12px; font-weight: 800; display: inline-flex; align-items: center; gap: 6px; text-transform: uppercase; letter-spacing: 0.5px; }
        .org-status-pill::before { content: ''; width: 6px; height: 6px; border-radius: 50%; }
        
        .status-confirmed { background: var(--org-success-light); color: #047857; }
        .status-confirmed::before { background: #047857; }
        
        .status-pending { background: var(--org-warning-light); color: #b45309; }
        .status-pending::before { background: #b45309; }
        
        .status-cancelled { background: var(--org-danger-light); color: #be123c; }
        .status-cancelled::before { background: #be123c; }
        
        /* Chat Icon */
        .org-chat-link { display: inline-flex; align-items: center; justify-content: center; width: 40px; height: 40px; border-radius: 12px; background: #f1f5f9; color: var(--org-royal); transition: all 0.2s; text-decoration: none; font-size: 16px; border: 1px solid transparent; }
        .org-chat-link:hover { background: white; color: var(--org-royal); transform: translateY(-3px); box-shadow: 0 8px 15px var(--org-royal-glow); border-color: var(--org-royal-light); }
        
        /* Empty State */
        .org-empty-state { text-align: center; padding: 60px 20px; color: var(--org-muted); }
        .org-empty-icon { font-size: 50px; color: #e2e8f0; margin-bottom: 16px; }
        .org-empty-text { font-size: 16px; font-weight: 700; color: var(--org-text); margin-bottom: 5px; }
        
        /* Responsive */
        @media (max-width: 768px) {
            .org-dashboard-wrap { padding: 15px; }
            .org-header-block { flex-direction: column; align-items: flex-start; }
            .org-filter-bar { flex-direction: column; align-items: stretch; }
            .org-filter-left { flex-direction: column; align-items: stretch; }
            .org-stats-row { grid-template-columns: 1fr 1fr; }
        }
        @media (max-width: 480px) {
            .org-stats-row { grid-template-columns: 1fr; }
            .org-panel-header { flex-direction: column; align-items: flex-start; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="org-dashboard-wrap">
        
        <div class="org-header-block anim-1">
            <div>
                <h2 class="org-welcome-title">
                    Hello, <asp:Label ID="lblOrgName" runat="server" Text="Organizer" />
                    <asp:PlaceHolder ID="phBlueTick" runat="server" Visible="false">
                        <i class="fas fa-certificate org-verify-icon" title="Verified Organizer"></i>
                    </asp:PlaceHolder>
                </h2>
                <p class="org-welcome-subtitle">Your Events Hub <span style="color:var(--org-royal); font-weight:700;">Command Center</span></p>
            </div>
            <div>
                <span class="org-form-control" style="cursor:default; background:white; color:var(--org-royal); font-weight:800; border-color:var(--org-royal-light);">
                    <i class="fas fa-calendar-day mr-2"></i> <asp:Label ID="lblDate" runat="server"></asp:Label>
                </span>
            </div>
        </div>

        <div class="org-filter-bar anim-2">
            <div class="org-filter-left">
                <div style="display:flex; align-items:center; gap:10px;">
                    <div style="width:36px; height:36px; border-radius:10px; background:#e0e7ff; color:#4f46e5; display:flex; align-items:center; justify-content:center;"><i class="fas fa-filter"></i></div>
                    <strong style="color: var(--org-text); font-size: 15px;">Filter Data:</strong>
                </div>
                <asp:DropDownList ID="ddlDateFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlDateFilter_SelectedIndexChanged" CssClass="org-form-control">
                    <asp:ListItem Text="Today's Overview" Value="Today" Selected="True"></asp:ListItem>
                    <asp:ListItem Text="Yesterday" Value="Yesterday"></asp:ListItem>
                    <asp:ListItem Text="This Week" Value="ThisWeek"></asp:ListItem>
                    <asp:ListItem Text="This Month" Value="ThisMonth"></asp:ListItem>
                    <asp:ListItem Text="All Time Data" Value="AllTime"></asp:ListItem>
                    <asp:ListItem Text="Custom Range..." Value="Custom"></asp:ListItem>
                </asp:DropDownList>
            </div>

            <asp:Panel ID="pnlCustomDate" runat="server" Visible="false" style="display: flex; gap: 12px; align-items: center; flex-wrap: wrap;">
                <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" CssClass="org-form-control"></asp:TextBox>
                <span style="color: var(--org-muted); font-weight: 700; font-size: 13px;">TO</span>
                <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" CssClass="org-form-control"></asp:TextBox>
                <asp:Button ID="btnFilter" runat="server" Text="Apply Filter" OnClick="btnFilter_Click" CssClass="org-btn-primary" />
            </asp:Panel>
        </div>

        <div class="org-stats-row anim-3">
            <a href="eventinquiries.aspx?status=pending" class="org-stat-card blue">
                <div class="org-icon-box org-icon-blue"><i class="fas fa-envelope-open-text"></i></div>
                <div class="org-stat-details">
                    <h3><asp:Label ID="lblNewInquiries" runat="server" Text="0" /></h3>
                    <p>New Inquiries</p>
                </div>
            </a>
            
            <a href="myevents.aspx?status=active" class="org-stat-card green">
                <div class="org-icon-box org-icon-green"><i class="fas fa-glass-cheers"></i></div>
                <div class="org-stat-details">
                    <h3><asp:Label ID="lblActiveEvents" runat="server" Text="0" /></h3>
                    <p>Active Events</p>
                </div>
            </a>
            
            <a href="tasks.aspx" class="org-stat-card orange">
                <div class="org-icon-box org-icon-orange"><i class="fas fa-clipboard-list"></i></div>
                <div class="org-stat-details">
                    <h3><asp:Label ID="lblPendingTasks" runat="server" Text="0" /></h3>
                    <p>Pending Tasks</p>
                </div>
            </a>
            
            <a href="earnings.aspx" class="org-stat-card pink">
                <div class="org-icon-box org-icon-pink"><i class="fas fa-chart-line"></i></div>
                <div class="org-stat-details">
                    <h3>₹<asp:Label ID="lblTotalRevenue" runat="server" Text="0" /></h3>
                    <p>Total Revenue</p>
                </div>
            </a>
        </div>

        <div class="org-main-panel anim-3">
            <div class="org-panel-header">
                <h5 class="org-panel-title"><i class="fas fa-calendar-check text-success mr-2"></i> Bookings & Requests</h5>
                <button type="button" class="org-view-all-btn" onclick="location.href='allbookings.aspx'">
                    View All Directory <i class="fas fa-arrow-right ml-1"></i>
                </button>
            </div>
            
            <div class="table-responsive">
                <asp:GridView ID="gvRecentBookings" runat="server" AutoGenerateColumns="false" 
                    CssClass="org-data-table" GridLines="None" OnRowDataBound="gvRecentBookings_RowDataBound">
                    <Columns>
                        <asp:TemplateField HeaderText="Event Details">
                            <ItemTemplate>
                                <div style="display:flex; flex-direction:column; gap:4px;">
                                    <span class="org-event-name"><%# Eval("EventType") %></span>
                                    <span class="org-customer-name"><%# Eval("EventLocation", "{0}") != "" ? "<i class='fas fa-map-marker-alt text-danger mr-1'></i> " + Eval("EventLocation") : "" %></span>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:TemplateField HeaderText="Client Info">
                            <ItemTemplate>
                                <div style="display:flex;align-items:center;gap:12px">
                                    <div style="width:36px;height:36px;border-radius:50%;background:linear-gradient(135deg,var(--org-royal),#312e81);display:flex;align-items:center;justify-content:center;color:white;font-weight:700;font-size:13px;border:2px solid #e2e8f0;">
                                        <%# GetInitials(Eval("CustomerName")) %>
                                    </div>
                                    <span style="font-weight:700;"><%# Eval("CustomerName") %></span>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:BoundField DataField="EventDate" HeaderText="Date Added" 
                            DataFormatString="{0:dd MMM yyyy}" ItemStyle-CssClass="text-nowrap" />
                        
                        <asp:TemplateField HeaderText="Live Status">
                            <ItemTemplate>
                                <%# GetStatusPill(Eval("Status").ToString()) %>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:TemplateField HeaderText="Action">
                            <ItemTemplate>
                                <a href='OrgChat.aspx?rid=<%# Eval("RequestID") %>' class="org-chat-link" title="Discuss Event">
                                    <i class="fas fa-comment-dots"></i>
                                </a>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataTemplate>
                        <div class="org-empty-state">
                            <i class="fas fa-folder-open org-empty-icon"></i>
                            <h4 class="org-empty-text">No data found</h4>
                            <p style="font-size:13px;">Try changing the date filter or create a new event.</p>
                            <button class="org-btn-primary mt-3" onclick="location.href='createevent.aspx'" style="border-radius:50px;">
                                <i class="fas fa-plus mr-2"></i> Create Event
                            </button>
                        </div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>

    </div>
</asp:Content>