<%@ Page Title="Inventory Management | BakeLab" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="inventory.aspx.cs" Inherits="seller_inventory" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        :root { --p-pink: #ff4d6d; --p-blue: #007aff; --p-bg: #f8fafc; }
        body { background-color: var(--p-bg); }
        
        .inventory-wrapper { padding: 30px 0; }
        .glass-card { 
            background: white; border-radius: 20px; 
            box-shadow: 0 10px 30px rgba(0,0,0,0.03); 
            padding: 30px; border: 1px solid #f1f5f9; margin-bottom: 30px; 
        }

        .header-flex { display: flex; justify-content: space-between; align-items: center; margin-bottom: 25px; }
        .total-badge { 
            background: linear-gradient(45deg, #ff4d6d, #ff758c); 
            color: white; padding: 10px 25px; border-radius: 12px; 
            font-weight: 800; box-shadow: 0 5px 15px rgba(255, 77, 109, 0.3); 
        }

        /* Responsive Grid Styling */
        .gv-clean { width: 100%; border-collapse: separate; border-spacing: 0 10px; }
        .gv-clean th { background: #f8fafc; color: #64748b; padding: 15px; font-size: 12px; text-transform: uppercase; border: none; }
        .gv-clean tr { transition: 0.3s; }
        .gv-clean td { background: white; padding: 15px; border-top: 1px solid #f1f5f9; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        .gv-clean tr td:first-child { border-left: 1px solid #f1f5f9; border-top-left-radius: 12px; border-bottom-left-radius: 12px; }
        .gv-clean tr td:last-child { border-right: 1px solid #f1f5f9; border-top-right-radius: 12px; border-bottom-right-radius: 12px; }
        .gv-clean tr:hover td { background: #fff8f9; border-color: #ffcad4; }

        /* Stock Badges */
        .badge-pill { padding: 6px 14px; border-radius: 50px; font-weight: 700; font-size: 11px; display: inline-block; }
        .badge-out { background: #fee2e2; color: #ef4444; border: 1px solid #fecaca; }
        .badge-low { background: #fef3c7; color: #d97706; border: 1px solid #fde68a; }
        .badge-good { background: #dcfce7; color: #16a34a; border: 1px solid #bbf7d0; }

        .action-btn { 
            width: 35px; height: 35px; line-height: 35px; text-align: center; 
            display: inline-block; border-radius: 10px; transition: 0.3s; margin: 0 3px;
        }
        .btn-edit { background: #eff6ff; color: #2563eb; }
        .btn-del { background: #fff1f2; color: #e11d48; }
        .btn-edit:hover { background: #2563eb; color: white; }
        .btn-del:hover { background: #e11d48; color: white; }

        .form-control-custom { border-radius: 10px; border: 1px solid #e2e8f0; padding: 10px 15px; }
        .form-control-custom:focus { border-color: var(--p-pink); box-shadow: 0 0 0 3px rgba(255, 77, 109, 0.1); }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="inventory-wrapper container">
        
        <div class="glass-card">
            <h5 class="fw-bold mb-4 text-dark"><i class="fas fa-plus-circle me-2 text-pink"></i> Quick Add Item</h5>
            <div class="row g-3">
                <div class="col-lg-5 col-md-12">
                    <asp:TextBox ID="txtManualName" runat="server" placeholder="Product Name (e.g. Red Velvet)" CssClass="form-control form-control-custom"></asp:TextBox>
                </div>
                <div class="col-lg-3 col-md-6">
                    <asp:TextBox ID="txtManualPrice" runat="server" placeholder="Price (₹)" CssClass="form-control form-control-custom" TextMode="Number"></asp:TextBox>
                </div>
                <div class="col-lg-2 col-md-6">
                    <asp:TextBox ID="txtManualQty" runat="server" Text="1" CssClass="form-control form-control-custom" TextMode="Number"></asp:TextBox>
                </div>
                <div class="col-lg-2 col-md-12">
                    <asp:Button ID="btnManualAdd" runat="server" Text="Add to List" CssClass="btn btn-danger w-100 fw-bold" style="border-radius:10px; height:45px;" OnClick="btnManualAdd_Click" />
                </div>
            </div>
        </div>

        <div class="glass-card">
            <div class="header-flex flex-column flex-md-row gap-3">
                <div>
                    <h4 class="fw-bold m-0 text-dark">Live Inventory Dashboard</h4>
                    <p class="text-muted small m-0">Manage your stock and track total value in real-time.</p>
                </div>
                <asp:Label ID="lblGrandTotal" runat="server" CssClass="total-badge"></asp:Label>
            </div>

            <div class="table-responsive">
                <asp:GridView ID="gvLiveInventory" runat="server" AutoGenerateColumns="False" DataKeyNames="ProductID" 
                    CssClass="gv-clean" GridLines="None"
                    OnRowEditing="gvLiveInventory_RowEditing" OnRowCancelingEdit="gvLiveInventory_RowCancelingEdit" 
                    OnRowUpdating="gvLiveInventory_RowUpdating" OnRowDeleting="gvLiveInventory_RowDeleting">
                    <Columns>
                        <asp:BoundField DataField="ProductID" HeaderText="PID" ReadOnly="True" ItemStyle-CssClass="fw-bold text-muted" />
                        
                        <asp:TemplateField HeaderText="Product Name">
                            <ItemTemplate><span class="fw-bold text-dark"><%# Eval("ProductName") %></span></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditName" runat="server" Text='<%# Bind("ProductName") %>' CssClass="form-control form-control-custom"></asp:TextBox>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Stock Status">
                            <ItemTemplate>
                                <span class='badge-pill <%# Convert.ToInt32(Eval("Quantity")) <= 0 ? "badge-out" : (Convert.ToInt32(Eval("Quantity")) < 10 ? "badge-low" : "badge-good") %>'>
                                    <i class='<%# Convert.ToInt32(Eval("Quantity")) <= 0 ? "fas fa-times-circle" : (Convert.ToInt32(Eval("Quantity")) < 10 ? "fas fa-exclamation-triangle" : "fas fa-check-circle") %> me-1'></i>
                                    <%# Convert.ToInt32(Eval("Quantity")) <= 0 ? "OUT OF STOCK" : Eval("Quantity") + " IN STOCK" %>
                                </span>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditQty" runat="server" Text='<%# Bind("Quantity") %>' CssClass="form-control form-control-custom" TextMode="Number"></asp:TextBox>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Price (₹)">
                            <ItemTemplate><span class="fw-bold">₹<%# Eval("Price") %></span></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox ID="txtEditPrice" runat="server" Text='<%# Bind("Price") %>' CssClass="form-control form-control-custom" TextMode="Number"></asp:TextBox>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Total Value">
                            <ItemTemplate><span class="text-primary fw-bold">₹<%# Eval("TotalValue", "{0:N0}") %></span></ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <asp:LinkButton ID="btnEdit" runat="server" CommandName="Edit" CssClass="action-btn btn-edit" ToolTip="Edit"><i class="fas fa-edit"></i></asp:LinkButton>
                                <asp:LinkButton ID="btnDel" runat="server" CommandName="Delete" CssClass="action-btn btn-del" ToolTip="Delete" OnClientClick="return confirm('Pakka nikaal dein?');"><i class="fas fa-trash"></i></asp:LinkButton>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:LinkButton ID="btnUpdate" runat="server" CommandName="Update" CssClass="text-success me-2"><i class="fas fa-check-circle fa-lg"></i></asp:LinkButton>
                                <asp:LinkButton ID="btnCancel" runat="server" CommandName="Cancel" CssClass="text-danger"><i class="fas fa-times-circle fa-lg"></i></asp:LinkButton>
                            </EditItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>