<%@ Page Title="Manage Sellers" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="sellerdetails.aspx.cs" Inherits="admin_sellerdetails" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root { --adm-primary: #4f46e5; --adm-primary-glow: rgba(79, 70, 229, 0.2); --adm-bg: #f4f7fb; --adm-card: #ffffff; --adm-text: #0f172a; --adm-muted: #64748b; --adm-border: #e2e8f0; --adm-success: #10b981; --adm-warning: #f59e0b; --adm-danger: #ef4444; --adm-shadow: 0 10px 30px -10px rgba(0,0,0,0.05); }
        body { background-color: var(--adm-bg); font-family: 'Plus Jakarta Sans', sans-serif; }
        .admin-wrap { padding: 30px 20px; max-width: 1500px; margin: 0 auto; }
        .admin-glass-card { background: var(--adm-card); border-radius: 24px; padding: 30px; box-shadow: var(--adm-shadow); border: 1px solid var(--adm-border); }
        .page-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; flex-wrap: wrap; gap: 20px; }
        .header-title-box h4 { font-size: 26px; font-weight: 800; color: var(--adm-text); margin: 0 0 5px 0; display: flex; align-items: center; gap: 12px; letter-spacing: -0.5px; }
        .header-title-box h4 i { color: var(--adm-primary); background: #e0e7ff; padding: 10px; border-radius: 12px; font-size: 20px; }
        .header-title-box p { color: var(--adm-muted); font-size: 14px; font-weight: 500; margin: 0; }
        .search-container { flex-grow: 1; max-width: 500px; display: flex; justify-content: flex-end; }
        .premium-search-box { background: #f8fafc; border: 2px solid #e2e8f0; border-radius: 50px; padding: 6px 6px 6px 20px; display: flex; align-items: center; width: 100%; transition: all 0.3s ease; }
        .premium-search-box:focus-within { background: #ffffff; border-color: var(--adm-primary); box-shadow: 0 0 0 4px var(--adm-primary-glow); }
        .search-icon { color: #94a3b8; font-size: 16px; margin-right: 10px; }
        .search-input { border: none !important; background: transparent !important; box-shadow: none !important; width: 100%; font-weight: 600; color: var(--adm-text); font-size: 14px; outline: none !important; }
        .btn-search-action { width: 40px; height: 40px; border-radius: 50% !important; display: flex; align-items: center; justify-content: center; font-size: 14px; transition: 0.3s; margin-left: 5px; border: none; outline: none; }
        .btn-search-go { background: linear-gradient(135deg, #6366f1, #4f46e5); color: white; }
        .btn-search-go:hover { transform: scale(1.05); color: white; }
        .btn-search-clear { background: #fee2e2; color: var(--adm-danger); }
        .btn-search-clear:hover { background: var(--adm-danger); color: white; transform: scale(1.05); }
        .table-wrapper { overflow-x: auto; }
        .premium-table { width: 100%; border-collapse: separate; border-spacing: 0 12px; min-width: 1100px; }
        .premium-table th { color: var(--adm-muted); font-size: 12px; font-weight: 800; text-transform: uppercase; padding: 0 20px 10px; border: none; text-align: left; }
        .premium-table td { background: #ffffff; padding: 18px 20px; font-size: 14px; color: var(--adm-text); font-weight: 600; vertical-align: middle; border-top: 1px solid var(--adm-border); border-bottom: 1px solid var(--adm-border); transition: 0.2s; }
        .premium-table td:first-child { border-left: 1px solid var(--adm-border); border-top-left-radius: 16px; border-bottom-left-radius: 16px; }
        .premium-table td:last-child { border-right: 1px solid var(--adm-border); border-top-right-radius: 16px; border-bottom-right-radius: 16px; }
        .premium-table tr:hover td { background: #f8fafc; transform: scale(1.002); box-shadow: 0 5px 15px rgba(0,0,0,0.03); }
        .seller-id-badge { background: #f1f5f9; color: var(--adm-primary); padding: 6px 12px; border-radius: 8px; font-family: monospace; font-size: 14px; font-weight: 800; border: 1px dashed #cbd5e1; }
        .user-info-cell { display: flex; align-items: center; gap: 15px; }
        .user-avatar { width: 44px; height: 44px; border-radius: 12px; background: linear-gradient(135deg, #e0e7ff, #c7d2fe); color: var(--adm-primary); display: flex; align-items: center; justify-content: center; font-size: 18px; font-weight: 800; }
        .user-details strong { display: block; font-size: 15px; color: var(--adm-text); }
        .user-details span { display: flex; align-items: center; gap: 5px; font-size: 12px; color: var(--adm-muted); }
        .contact-cell strong { display: block; font-size: 14px; color: var(--adm-text); }
        .contact-cell span { display: block; font-size: 12px; color: var(--adm-muted); }
        .prog-wrap { display: flex; align-items: center; gap: 10px; width: 120px; }
        .prog-bar-bg { width: 100%; height: 8px; background: #e2e8f0; border-radius: 10px; overflow: hidden; }
        .prog-bar-fill { height: 100%; background: linear-gradient(90deg, #34d399, #10b981); border-radius: 10px; }
        .prog-text { font-size: 12px; font-weight: 800; color: var(--adm-text); width: 35px; }
        .status-pill { padding: 6px 14px; border-radius: 50px; font-size: 12px; font-weight: 800; display: inline-flex; align-items: center; gap: 6px; }
        .status-pill::before { content: ''; width: 6px; height: 6px; border-radius: 50%; }
        .status-verified { background: #d1fae5; color: #047857; }
        .status-verified::before { background: #047857; }
        .status-pending { background: #fef3c7; color: #b45309; }
        .status-pending::before { background: #b45309; }
        .action-cell { display: flex; gap: 8px; justify-content: center; }
        .btn-act { width: 36px; height: 36px; border-radius: 10px; display: inline-flex; align-items: center; justify-content: center; color: white; transition: 0.3s; border: none; text-decoration: none; }
        .btn-view { background: var(--adm-primary); }
        .btn-view:hover { background: #4338ca; transform: translateY(-3px); color: white; }
        .btn-approve { background: var(--adm-success); }
        .btn-approve:hover { background: #059669; transform: translateY(-3px); color: white; }
        .btn-block { background: var(--adm-warning); }
        .btn-block:hover { background: #b45309; transform: translateY(-3px); color: white; }
        .btn-del { background: var(--adm-danger); }
        .btn-del:hover { background: #be123c; transform: translateY(-3px); color: white; }
        .empty-state { text-align: center; padding: 60px 20px; }
        .empty-state i { font-size: 60px; color: #cbd5e1; margin-bottom: 20px; }
        .empty-state h5 { font-size: 20px; font-weight: 800; color: var(--adm-text); margin-bottom: 8px; }
        @media (max-width: 768px) { .page-header { flex-direction: column; align-items: stretch; } .search-container { max-width: 100%; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="admin-wrap">
        <div class="admin-glass-card">
            <div class="page-header">
                <div class="header-title-box">
                    <h4><i class="fas fa-store-alt"></i> Sellers Management</h4>
                    <p>Search, verify, approve, and monitor all registered vendors</p>
                </div>
                <div class="search-container">
                    <div class="premium-search-box">
                        <i class="fas fa-search search-icon"></i>
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="search-input" placeholder="Search by ID, Name, Phone or Email..."></asp:TextBox>
                        <asp:LinkButton ID="btnSearch" runat="server" CssClass="btn-search-action btn-search-go" OnClick="btnSearch_Click" ToolTip="Search Seller"><i class="fas fa-arrow-right"></i></asp:LinkButton>
                        <asp:LinkButton ID="btnClear" runat="server" CssClass="btn-search-action btn-search-clear" OnClick="btnClear_Click" ToolTip="Clear Filters"><i class="fas fa-times"></i></asp:LinkButton>
                    </div>
                </div>
            </div>

            <div class="table-wrapper">
                <asp:GridView ID="gvSellers" runat="server" CssClass="premium-table" AutoGenerateColumns="false" DataKeyNames="SellerID"
                    OnRowCommand="gvSellers_RowCommand" GridLines="None" ShowHeaderWhenEmpty="true"
                    EmptyDataText="<div class='empty-state'><i class='fas fa-ghost'></i><h5>Are bhai! Koi seller nahi mila.</h5><p>Is naam ya ID se koi registered nahi hai.</p></div>">
                    <Columns>
                        <asp:TemplateField HeaderText="Seller ID">
                            <ItemTemplate><span class="seller-id-badge"><%# Eval("UniqueSellerCode") %></span></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Seller / Shop Info">
                            <ItemTemplate>
                                <div class="user-info-cell">
                                    <div class="user-avatar"><i class="fas fa-user-tie"></i></div>
                                    <div class="user-details">
                                        <strong><%# Eval("FullName") %></strong>
                                        <span><i class="fas fa-store text-primary"></i> <%# Eval("ShopName") %></span>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Contact Details">
                            <ItemTemplate>
                                <div class="contact-cell">
                                    <strong><i class="fas fa-phone-alt text-muted mr-1"></i> <%# Eval("Phone") %></strong>
                                    <span><%# Eval("Email") %></span>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Profile %">
                            <ItemTemplate>
                                <div class="prog-wrap">
                                    <div class="prog-bar-bg"><div class="prog-bar-fill" style='width: <%# Eval("CompletionPercent") %>%'></div></div>
                                    <div class="prog-text"><%# Eval("CompletionPercent") %>%</div>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Admin Status">
                            <ItemTemplate>
                                <%# Convert.ToBoolean(Eval("IsApproved")) ? "<span class='status-pill status-verified'>Approved</span>" : "<span class='status-pill status-pending'>Pending</span>" %>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Actions" ItemStyle-CssClass="text-center" HeaderStyle-CssClass="text-center">
                            <ItemTemplate>
                                <div class="action-cell">
                                    <asp:LinkButton ID="btnView" runat="server" CssClass="btn-act btn-view" CommandName="ViewSeller" CommandArgument='<%# Eval("SellerID") %>' ToolTip="View Full Profile"><i class="fas fa-eye"></i></asp:LinkButton>
                                    <asp:LinkButton ID="btnToggleApprove" runat="server" CssClass='<%# Convert.ToBoolean(Eval("IsApproved")) ? "btn-act btn-block" : "btn-act btn-approve" %>' CommandName="ToggleApproval" CommandArgument='<%# Eval("SellerID") + "|" + Eval("IsApproved") %>' ToolTip='<%# Convert.ToBoolean(Eval("IsApproved")) ? "Revoke Approval / Block" : "Approve Seller" %>' OnClientClick="return confirm('Kya aap sure hain ki iska status change karna hai?');"><i class='<%# Convert.ToBoolean(Eval("IsApproved")) ? "fas fa-ban" : "fas fa-check" %>'></i></asp:LinkButton>
                                    <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-act btn-del" CommandName="DeleteSeller" CommandArgument='<%# Eval("SellerID") %>' ToolTip="Delete Seller" OnClientClick="return confirm('Bhai, dhyan se! Kya sach me is seller ko hamesha ke liye uda dena hai?');"><i class="fas fa-trash-alt"></i></asp:LinkButton>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>