<%@ Page Title="Manage Sellers" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="sellerdetails.aspx.cs" Inherits="admin_sellerdetails" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .admin-card { background: #fff; border-radius: 12px; padding: 25px; box-shadow: 0 4px 20px rgba(0,0,0,0.05); border: none; }
        
        /* Table Styles */
        .table-custom th { background-color: #f8f9fa; text-transform: uppercase; font-size: 0.85rem; color: #6c757d; border-bottom: 2px solid #e2e8f0; padding: 15px; }
        .table-custom td { vertical-align: middle; font-weight: 500; color: #334155; padding: 12px 15px; border-bottom: 1px solid #f1f5f9; }
        
        /* Action Buttons */
        .action-btn { width: 35px; height: 35px; display: inline-flex; align-items: center; justify-content: center; border-radius: 8px; transition: 0.3s; margin-right: 5px; }
        .action-btn:hover { transform: translateY(-3px); box-shadow: 0 5px 10px rgba(0,0,0,0.1); }
        
        /* Badges */
        .badge-verified { background-color: #10b981; color: white; padding: 6px 12px; border-radius: 50px; font-size: 0.8rem; font-weight: 600; }
        .badge-pending { background-color: #f59e0b; color: white; padding: 6px 12px; border-radius: 50px; font-size: 0.8rem; font-weight: 600; }
        
        /* PREMIUM SEARCH BAR STYLES */
        .search-wrapper {
            background: #f8fafc;
            border: 2px solid #e2e8f0;
            border-radius: 50px; /* Chikna gol design */
            padding: 5px 10px 5px 20px;
            display: flex;
            align-items: center;
            transition: all 0.3s ease;
        }
        .search-wrapper:focus-within {
            background: #ffffff;
            border-color: #3b82f6;
            box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.15);
        }
        .search-input {
            border: none !important;
            background: transparent !important;
            box-shadow: none !important;
            padding-left: 10px;
            font-weight: 500;
        }
        .search-input:focus { outline: none; }
        .search-icon-btn {
            width: 38px;
            height: 38px;
            border-radius: 50% !important;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-left: 5px;
            transition: all 0.2s ease;
        }
        .search-icon-btn:hover { transform: scale(1.05); }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid py-4">
        <div class="admin-card">
            
            <div class="row mb-4 align-items-center">
                <div class="col-lg-5 mb-3 mb-lg-0">
                    <h4 class="font-weight-bold text-primary mb-1"><i class="fas fa-users-cog mr-2"></i>Sellers Management</h4>
                    <p class="text-muted small mb-0">Search, verify, and manage all registered sellers</p>
                </div>
                
                <div class="col-lg-7">
                    <div class="search-wrapper shadow-sm">
                        <i class="fas fa-search text-muted"></i>
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control search-input" placeholder="Search by ID, Name or Email..."></asp:TextBox>
                        
                        <asp:LinkButton ID="btnSearch" runat="server" CssClass="btn btn-primary search-icon-btn shadow-sm" OnClick="btnSearch_Click" ToolTip="Find Seller">
                            <i class="fas fa-arrow-right"></i>
                        </asp:LinkButton>
                        
                        <asp:LinkButton ID="btnClear" runat="server" CssClass="btn btn-danger search-icon-btn shadow-sm" OnClick="btnClear_Click" ToolTip="Clear Filter">
                            <i class="fas fa-times"></i>
                        </asp:LinkButton>
                    </div>
                </div>
            </div>

            <div class="table-responsive">
                <asp:GridView ID="gvSellers" runat="server" 
                    CssClass="table table-hover table-custom" 
                    AutoGenerateColumns="false" 
                    OnRowCommand="gvSellers_RowCommand" 
                    GridLines="None" 
                    EmptyDataText="<div class='text-center p-5 text-danger'><i class='fas fa-search-minus fa-3x mb-3 text-muted'></i><h5>Are bhai! Koi seller nahi mila is naam se.</h5><p class='text-muted'>Search me kuch aur daal ke dekh.</p></div>">
                    
                    <Columns>
                        <asp:BoundField DataField="UniqueSellerCode" HeaderText="Seller ID" ItemStyle-CssClass="font-weight-bold text-primary" />
                        <asp:BoundField DataField="FullName" HeaderText="Name" />
                        <asp:BoundField DataField="Email" HeaderText="Email" />
                        <asp:BoundField DataField="Category" HeaderText="Category" />
                        
                        <asp:TemplateField HeaderText="Profile %">
                            <ItemTemplate>
                                <div class="d-flex align-items-center">
                                    <div class="progress flex-grow-1 mr-2" style="height: 6px; border-radius: 10px;">
                                        <div class="progress-bar bg-success" style='width: <%# Eval("CompletionPercent") %>%'></div>
                                    </div>
                                    <small class="font-weight-bold"><%# Eval("CompletionPercent") %>%</small>
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <%# Convert.ToBoolean(Eval("IsProfileComplete")) 
                                    ? "<span class='badge-verified'><i class='fas fa-check-circle mr-1'></i> Verified</span>" 
                                    : "<span class='badge-pending'><i class='fas fa-clock mr-1'></i> Pending</span>" %>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Actions" ItemStyle-CssClass="text-center" HeaderStyle-CssClass="text-center">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnView" runat="server" CssClass="btn btn-info action-btn text-white shadow-sm" 
                                    CommandName="ViewSeller" CommandArgument='<%# Eval("SellerID") %>' ToolTip="View Full Profile">
                                    <i class="fas fa-eye"></i>
                                </asp:LinkButton>
                                
                                <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn btn-danger action-btn text-white shadow-sm" 
                                    CommandName="DeleteSeller" CommandArgument='<%# Eval("SellerID") %>' ToolTip="Delete Seller" 
                                    OnClientClick="return confirm('Bhai, dhyan se! Kya sach me is seller ko hamesha ke liye uda dena hai?');">
                                    <i class="fas fa-trash-alt"></i>
                                </asp:LinkButton>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>