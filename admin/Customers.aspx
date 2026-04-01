<%@ Page Title="Admin | Customer Directory" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="Customers.aspx.cs" Inherits="admin_Customers" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; background-color: #f8f9fa; }
        .main-card { border: none; border-radius: 20px; box-shadow: 0 10px 30px rgba(0,0,0,0.03); background: #fff; padding: 25px; }
        
        /* Stats Styling */
        .stat-box { position: relative; padding: 25px; border-radius: 15px; overflow: hidden; transition: 0.3s; border: 1px solid #f0f0f0; background: #fff; height: 100%; }
        .stat-box:hover { transform: translateY(-5px); box-shadow: 0 8px 20px rgba(0,0,0,0.06); }
        .stat-icon-circle { width: 50px; height: 50px; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-bottom: 15px; }
        .bg-light-primary { background: #eef2ff; color: #4f46e5; }
        .bg-light-success { background: #f0fdf4; color: #16a34a; }
        
        /* Table Styling */
        .custom-table thead { background: #f9fafb; border-bottom: 2px solid #f3f4f6; }
        .custom-table th { font-size: 12px; text-transform: uppercase; letter-spacing: 0.5px; color: #6b7280; padding: 15px; }
        .custom-table td { padding: 18px 15px; vertical-align: middle; border-bottom: 1px solid #f3f4f6; }
        
        .user-avatar { width: 48px; height: 48px; border-radius: 12px; object-fit: cover; border: 2px solid #fff; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .user-name { font-weight: 600; color: #111827; margin-bottom: 2px; }
        .user-meta { font-size: 13px; color: #6b7280; }
        
        .badge-active { background: #dcfce7; color: #15803d; font-size: 11px; font-weight: 600; padding: 5px 12px; border-radius: 30px; }
        .date-text { font-size: 13px; color: #374151; font-weight: 500; }
        
        /* Search Box */
        .search-wrapper { position: relative; max-width: 350px; }
        .search-wrapper i { position: absolute; left: 15px; top: 12px; color: #9ca3af; }
        .search-input { padding-left: 45px !important; border-radius: 12px !important; border: 1px solid #e5e7eb !important; height: 45px; transition: 0.3s; }
        .search-input:focus { border-color: #4f46e5 !important; box-shadow: 0 0 0 4px rgba(79, 70, 229, 0.1) !important; }

        .btn-view { background: #fff; border: 1px solid #e5e7eb; color: #374151; border-radius: 10px; padding: 8px 15px; font-size: 13px; font-weight: 500; transition: 0.2s; }
        .btn-view:hover { background: #f9fafb; border-color: #d1d5db; color: #111827; }
        
        @media (max-width: 768px) { .search-wrapper { max-width: 100%; margin-bottom: 20px; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid py-4">
        
        <div class="d-flex justify-content-between align-items-center flex-wrap mb-4">
            <div>
                <h2 class="fw-bold text-dark mb-1">Customer Insights</h2>
                <p class="text-muted mb-0">Manage and track your bakery's community</p>
            </div>
            <div class="search-wrapper">
                <i class="fas fa-search"></i>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control search-input" placeholder="Search by name, email..." AutoPostBack="true" OnTextChanged="txtSearch_TextChanged"></asp:TextBox>
            </div>
        </div>

        <div class="row g-4 mb-5">
            <div class="col-md-4">
                <div class="stat-box">
                    <div class="stat-icon-circle bg-light-primary"><i class="fas fa-users"></i></div>
                    <p class="text-muted small fw-bold text-uppercase mb-1">Total Members</p>
                    <h3 class="fw-bold mb-0"><asp:Literal ID="litTotalCustomers" runat="server">0</asp:Literal></h3>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-box">
                    <div class="stat-icon-circle bg-light-success"><i class="fas fa-calendar-check"></i></div>
                    <p class="text-muted small fw-bold text-uppercase mb-1">New This Month</p>
                    <h3 class="fw-bold mb-0"><asp:Literal ID="litNewCustomers" runat="server">0</asp:Literal></h3>
                </div>
            </div>
        </div>

        <div class="main-card">
            <div class="table-responsive">
                <table class="table custom-table mb-0">
                    <thead>
                        <tr>
                            <th>User Profile</th>
                            <th>Contact Details</th>
                            <th>Member Since</th>
                            <th>Status</th>
                            
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptCustomers" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td>
                                        <div class="d-flex align-items-center">
                                            <img src='<%# Eval("ProfileImage") != DBNull.Value && !string.IsNullOrEmpty(Eval("ProfileImage").ToString()) ? ResolveUrl("~/bakery-portal/photo/" + Eval("ProfileImage")) : ResolveUrl("~/images/default-user.png") %>' class="user-avatar me-3" />
                                            <div>
                                                <div class="user-name"><%# Eval("BakeFullName") %></div>
                                                <div class="user-meta">ID: #BKE-<%# Eval("BakeUID") %></div>
                                            </div>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="user-name" style="font-size: 14px;"><i class="far fa-envelope me-2 text-muted"></i><%# Eval("BakeEmail") %></div>
                                        <div class="user-meta"><i class="fas fa-phone-alt me-2 text-muted"></i><%# Eval("BakePhone") %></div>
                                    </td>
                                    <td>
                                        <div class="date-text"><%# Eval("JoinedDate", "{0:dd MMM, yyyy}") %></div>
                                    </td>
                                    <td>
                                        <span class="badge-active">Active</span>
                                    </td>
                                    <td class="text-end">
                                        <a
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>

            <div id="divEmpty" runat="server" visible="false" class="text-center py-5">
                <img src="../images/no-data.svg" style="width: 150px; opacity: 0.5;" class="mb-3" />
                <h5 class="text-muted">No customers found!</h5>
            </div>
        </div>
    </div>
</asp:Content>