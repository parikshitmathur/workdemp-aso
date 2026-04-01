<%@ Page Title="Events Hub Dashboard | BakeLab" Language="C#" 
    MasterPageFile="~/seller/organizer/organizer.master" 
    AutoEventWireup="true" CodeFile="orgdashboard.aspx.cs" 
    Inherits="seller_organizer_orgdashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        :root { 
            --org-royal: #1a237e; 
            --org-p-red: #ff4d6d; 
            --org-success: #2e7d32; 
            --org-insta-blue: #0095f6;
            --org-bg: #f8fafc;
            --org-card: #ffffff;
            --org-text: #1e293b;
            --org-muted: #64748b;
            --org-border: #e2e8f0;
        }
        
        /* === UNIQUE ORGANIZER CLASSES === */
        .org-dashboard-wrap { padding: 24px; }
        
        /* Header */
        .org-header-block { display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 28px; flex-wrap: wrap; gap: 16px; }
        .org-welcome-title { font-weight: 800; color: var(--org-text); margin-bottom: 4px; font-size: 24px; display: flex; align-items: center; gap: 8px; }
        .org-welcome-subtitle { color: var(--org-muted); font-size: 13px; margin: 0; }
        .org-date-badge { background: #fff; border-radius: 10px; padding: 8px 16px; font-weight: 700; color: var(--org-royal); border: 1px solid var(--org-border); }
        
        /* Verified Badge Animation */
        .org-verify-icon { color: var(--org-insta-blue); font-size: 0.75em; vertical-align: middle; animation: org-pulse 2s infinite; cursor: help; }
        @keyframes org-pulse { 0%, 100% { opacity: 0.7; transform: scale(1); } 50% { opacity: 1; transform: scale(1.1); } }
        
        /* Stats Grid */
        .org-stats-row { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 20px; margin-bottom: 28px; }
        
        .org-stat-card { 
            background: var(--org-card); border-radius: 20px; padding: 24px; 
            border: none; box-shadow: 0 8px 25px rgba(0,0,0,0.04); 
            transition: all 0.3s ease; display: flex; align-items: center; gap: 18px; cursor: pointer;
        }
        .org-stat-card:hover { transform: translateY(-4px); box-shadow: 0 15px 35px rgba(0,0,0,0.08); }
        
        .org-icon-box { 
            width: 52px; height: 52px; border-radius: 14px; 
            display: flex; align-items: center; justify-content: center; font-size: 20px; flex-shrink: 0;
        }
        .org-icon-blue { background: #e8eaf6; color: var(--org-royal); }
        .org-icon-green { background: #e8f5e9; color: var(--org-success); }
        .org-icon-orange { background: #fff3e0; color: #ef6c00; }
        .org-icon-pink { background: #fff1f3; color: var(--org-p-red); }
        
        .org-stat-details h3 { font-weight: 800; color: var(--org-text); margin: 0 0 2px; font-size: 22px; line-height: 1.2; }
        .org-stat-details p { color: var(--org-muted); font-size: 11px; font-weight: 700; text-transform: uppercase; margin: 0; letter-spacing: 0.5px; }
        
        /* Main Panel */
        .org-main-panel { 
            background: var(--org-card); border-radius: 20px; padding: 28px; 
            box-shadow: 0 8px 25px rgba(0,0,0,0.04); margin-top: 20px; 
        }
        .org-panel-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; flex-wrap: wrap; gap: 12px; }
        .org-panel-title { font-weight: 700; color: var(--org-text); margin: 0; font-size: 18px; }
        .org-view-all-btn { 
            padding: 8px 20px; border-radius: 50px; font-weight: 600; font-size: 13px;
            background: transparent; border: 1.5px solid var(--org-royal); color: var(--org-royal);
            transition: all 0.2s; cursor: pointer;
        }
        .org-view-all-btn:hover { background: var(--org-royal); color: white; }
        
        /* Dynamic Table */
        .org-data-table { width: 100%; border-collapse: collapse; }
        .org-data-table th { 
            border: none; color: var(--org-muted); font-size: 11px; 
            text-transform: uppercase; letter-spacing: 1px; padding: 14px 12px; text-align: left; 
            font-weight: 700; border-bottom: 1px solid var(--org-border);
        }
        .org-data-table td { 
            vertical-align: middle; border-top: 1px solid #f1f5f9; 
            padding: 16px 12px; font-size: 14px; color: var(--org-text);
        }
        .org-data-table tr:hover { background: #f8fafc; }
        .org-event-name { font-weight: 600; color: var(--org-text); }
        .org-customer-name { color: var(--org-muted); font-size: 13px; }
        
        /* Status Pills */
        .org-status-pill { padding: 5px 14px; border-radius: 50px; font-size: 11px; font-weight: 700; display: inline-block; }
        .org-status-confirmed { background: #dcfce7; color: #166534; }
        .org-status-pending { background: #fef3c7; color: #92400e; }
        .org-status-discussion { background: #dbeafe; color: #1e40af; }
        .org-status-cancelled { background: #fee2e2; color: #991b1b; }
        
        /* Chat Icon */
        .org-chat-link { 
            display: inline-flex; align-items: center; justify-content: center; 
            width: 34px; height: 34px; border-radius: 10px; 
            background: #f1f5f9; color: var(--org-insta-blue); 
            transition: all 0.2s; text-decoration: none;
        }
        .org-chat-link:hover { background: var(--org-insta-blue); color: white; transform: scale(1.05); }
        
        /* Empty State */
        .org-empty-state { text-align: center; padding: 40px 20px; color: var(--org-muted); }
        .org-empty-icon { font-size: 48px; color: #cbd5e1; margin-bottom: 16px; }
        .org-empty-text { font-size: 14px; margin-bottom: 20px; }
        
        /* Responsive */
        @media (max-width: 768px) {
            .org-dashboard-wrap { padding: 16px; }
            .org-header-block { flex-direction: column; align-items: flex-start; }
            .org-stats-row { grid-template-columns: repeat(2, 1fr); }
            .org-stat-card { padding: 18px; }
            .org-icon-box { width: 44px; height: 44px; font-size: 18px; }
            .org-stat-details h3 { font-size: 18px; }
        }
        @media (max-width: 480px) {
            .org-stats-row { grid-template-columns: 1fr; }
            .org-panel-header { flex-direction: column; align-items: flex-start; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="org-dashboard-wrap">
        
        <!-- Header -->
        <div class="org-header-block">
            <div>
                <h2 class="org-welcome-title">
                    Welcome, <asp:Label ID="lblOrgName" runat="server" Text="Organizer" />
                    <asp:PlaceHolder ID="phBlueTick" runat="server" Visible="false">
                        <i class="fas fa-check-circle org-verify-icon" title="Verified BakeLab Organizer"></i>
                    </asp:PlaceHolder>
                </h2>
                <p class="org-welcome-subtitle">Events Hub <span style="color:var(--org-p-red)">Dashboard</span> | What's happening today?</p>
            </div>
            <div>
                <asp:Label ID="lblDate" runat="server" CssClass="org-date-badge"></asp:Label>
            </div>
        </div>

        <!-- Stats Cards (Dynamic) -->
        <div class="org-stats-row">
            <!-- New Inquiries -->
            <div class="org-stat-card" onclick="location.href='eventinquiries.aspx?status=pending'">
                <div class="org-icon-box org-icon-blue">
                    <i class="fas fa-calendar-plus"></i>
                </div>
                <div class="org-stat-details">
                    <h3><asp:Label ID="lblNewInquiries" runat="server" Text="0" /></h3>
                    <p>New Inquiries</p>
                </div>
            </div>
            
            <!-- Active Events -->
            <div class="org-stat-card" onclick="location.href='myevents.aspx?status=active'">
                <div class="org-icon-box org-icon-green">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="org-stat-details">
                    <h3><asp:Label ID="lblActiveEvents" runat="server" Text="0" /></h3>
                    <p>Active Events</p>
                </div>
            </div>
            
            <!-- Pending Tasks -->
            <div class="org-stat-card" onclick="location.href='tasks.aspx'">
                <div class="org-icon-box org-icon-orange">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="org-stat-details">
                    <h3><asp:Label ID="lblPendingTasks" runat="server" Text="0" /></h3>
                    <p>Pending Tasks</p>
                </div>
            </div>
            
            <!-- Total Revenue -->
            <div class="org-stat-card" onclick="location.href='earnings.aspx'">
                <div class="org-icon-box org-icon-pink">
                    <i class="fas fa-wallet"></i>
                </div>
                <div class="org-stat-details">
                    <h3>₹<asp:Label ID="lblTotalRevenue" runat="server" Text="0" /></h3>
                    <p>Total Revenue</p>
                </div>
            </div>
        </div>

        <!-- Recent Bookings Table -->
        <div class="org-main-panel">
            <div class="org-panel-header">
                <h5 class="org-panel-title">📅 Recent Event Bookings</h5>
                <button type="button" class="org-view-all-btn" onclick="location.href='allbookings.aspx'">
                    View All <i class="fas fa-arrow-right ml-1" style="font-size:10px"></i>
                </button>
            </div>
            
            <div class="table-responsive">
                <asp:GridView ID="gvRecentBookings" runat="server" AutoGenerateColumns="false" 
                    CssClass="org-data-table" GridLines="None" OnRowDataBound="gvRecentBookings_RowDataBound">
                    <Columns>
                        <asp:TemplateField HeaderText="EVENT TYPE">
                            <ItemTemplate>
                                <span class="org-event-name"><%# Eval("EventType") %></span>
                                <br /><span class="org-customer-name"><%# Eval("EventLocation", "{0}") != "" ? "📍 " + Eval("EventLocation") : "" %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:TemplateField HeaderText="CUSTOMER">
                            <ItemTemplate>
                                <div style="display:flex;align-items:center;gap:8px">
                                    <div style="width:28px;height:28px;border-radius:50%;background:linear-gradient(135deg,#6366f1,#818cf8);display:flex;align-items:center;justify-content:center;color:white;font-weight:600;font-size:11px">
                                        <%# GetInitials(Eval("CustomerName")) %>
                                    </div>
                                    <span><%# Eval("CustomerName") %></span>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:BoundField DataField="EventDate" HeaderText="EVENT DATE" 
                            DataFormatString="{0:dd MMM yyyy}" ItemStyle-CssClass="text-nowrap" />
                        
                        <asp:TemplateField HeaderText="STATUS">
                            <ItemTemplate>
                                <%# GetStatusPill(Eval("Status").ToString()) %>
                            </ItemTemplate>
                        </asp:TemplateField>
                        
                        <asp:TemplateField HeaderText="CHAT">
                            <ItemTemplate>
                                <a href='OrgChat.aspx?rid=<%# Eval("RequestID") %>' class="org-chat-link" title="Open Chat">
                                    <i class="fas fa-comment-dots"></i>
                                </a>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                    <EmptyDataTemplate>
                        <div class="org-empty-state">
                            <i class="fas fa-calendar-times org-empty-icon"></i>
                            <p class="org-empty-text">No recent bookings found</p>
                            <button class="org-view-all-btn" onclick="location.href='createevent.aspx'">
                                + Create New Event
                            </button>
                        </div>
                    </EmptyDataTemplate>
                </asp:GridView>
            </div>
        </div>

    </div>
</asp:Content>