<%@ Page Title="My Products Catalog" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="showproducts.aspx.cs" Inherits="showproducts" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .filter-card { background: #fff; border-radius: 15px; padding: 25px; box-shadow: 0 5px 15px rgba(0,0,0,0.03); margin-bottom: 25px; border: 1px solid #e2e8f0; }
        .grid-card { background: #fff; border-radius: 15px; padding: 25px; box-shadow: 0 5px 20px rgba(0,0,0,0.05); }
        
        .filter-input { border-radius: 10px; border: 1px solid #cbd5e1; padding: 10px 15px; background: #f8fafc; }
        .filter-input:focus { border-color: #3b82f6; box-shadow: none; outline: none; background: #fff; }
        .btn-filter { border-radius: 10px; padding: 10px 20px; font-weight: 600; }
        
        .prod-table th { background: #f1f5f9; text-transform: uppercase; font-size: 0.8rem; color: #475569; padding: 15px; border: none; }
        .prod-table td { vertical-align: middle; font-weight: 500; color: #1e293b; padding: 12px 15px; border-bottom: 1px solid #f1f5f9; }
        .prod-thumb { width: 60px; height: 60px; border-radius: 10px; object-fit: cover; border: 2px solid #e2e8f0; }
        
        .action-btn { width: 35px; height: 35px; display: inline-flex; align-items: center; justify-content: center; border-radius: 8px; transition: 0.2s; margin-right: 5px; }
        .btn-edit { background: #e0f2fe; color: #0284c7; border: none; }
        .btn-edit:hover { background: #0284c7; color: #fff; }
        .btn-delete { background: #fee2e2; color: #ef4444; border: none; }
        .btn-delete:hover { background: #ef4444; color: #fff; }

        /* Modal Styles */
        .modal-content { border-radius: 20px; border: none; }
        .modal-header { background: linear-gradient(135deg, #1e293b 0%, #334155 100%); color: white; border-radius: 20px 20px 0 0; padding: 20px 25px; }
        .modal-title { font-weight: 800; }
        .btn-close-white { filter: invert(1) grayscale(100%) brightness(200%); opacity: 0.8; }
        
        .diet-container { display: flex; gap: 15px; }
        .diet-container input[type="radio"] { display: none; }
        .diet-container label { flex: 1; text-align: center; padding: 10px; border-radius: 10px; border: 2px solid #e2e8f0; cursor: pointer; font-weight: 700; transition: all 0.3s; color: #64748b; background: #f8fafc; }
        #ContentPlaceHolder1_rbEditVeg:checked + label { border-color: #10b981; background: #ecfdf5; color: #059669; }
        #ContentPlaceHolder1_rbEditEgg:checked + label { border-color: #ef4444; background: #fef2f2; color: #dc2626; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    
    <div class="container-fluid py-4">
        
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h3 class="font-weight-bold text-dark m-0"><i class="fas fa-store text-primary mr-2"></i>My Product Catalog</h3>
            <a href="addproduct.aspx" class="btn btn-primary font-weight-bold rounded-pill px-4"><i class="fas fa-plus mr-1"></i> Add New</a>
        </div>

        <asp:UpdatePanel ID="upMain" runat="server">
            <ContentTemplate>
                
                <div class="filter-card">
                    <div class="row align-items-end">
                        <div class="col-md-3 mb-3 mb-md-0">
                            <label class="small font-weight-bold text-muted text-uppercase">Search Product/Category</label>
                            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control filter-input" placeholder="e.g. Cake, Chocolate..."></asp:TextBox>
                        </div>
                        <div class="col-md-3 mb-3 mb-md-0">
                            <label class="small font-weight-bold text-muted text-uppercase">From Date</label>
                            <asp:TextBox ID="txtFromDate" runat="server" CssClass="form-control filter-input" TextMode="Date"></asp:TextBox>
                        </div>
                        <div class="col-md-3 mb-3 mb-md-0">
                            <label class="small font-weight-bold text-muted text-uppercase">To Date</label>
                            <asp:TextBox ID="txtToDate" runat="server" CssClass="form-control filter-input" TextMode="Date"></asp:TextBox>
                        </div>
                        <div class="col-md-3 d-flex gap-2">
                            <asp:LinkButton ID="btnSearch" runat="server" CssClass="btn btn-primary btn-filter flex-fill shadow-sm mr-2" OnClick="btnSearch_Click"><i class="fas fa-search"></i> Search</asp:LinkButton>
                            <asp:LinkButton ID="btnClear" runat="server" CssClass="btn btn-secondary btn-filter flex-fill shadow-sm" OnClick="btnClear_Click"><i class="fas fa-undo"></i> Clear</asp:LinkButton>
                        </div>
                    </div>
                </div>

                <asp:Label ID="lblMsg" runat="server" CssClass="font-weight-bold d-block mb-3 text-center"></asp:Label>

                <div class="grid-card table-responsive">
                    <asp:GridView ID="gvProducts" runat="server" CssClass="table prod-table" AutoGenerateColumns="false" GridLines="None" 
                        EmptyDataText="<div class='text-center p-5 text-muted'><i class='fas fa-box-open fa-3x mb-3 text-light'></i><h4>Koi product nahi mila!</h4><p>Naya add karein ya filter change karke dekhein.</p></div>" 
                        OnRowCommand="gvProducts_RowCommand" DataKeyNames="ProductID">
                        <Columns>
                            <asp:TemplateField HeaderText="Image">
                                <ItemTemplate>
                                    <img src='<%# ResolveUrl("~/" + Eval("ProductImage")) %>' class="prod-thumb" onerror="this.onerror=null;this.src='../assets/img/no-image.png';" alt="Product" />
                                </ItemTemplate>
                            </asp:TemplateField>
                            
                            <asp:TemplateField HeaderText="Product Details">
                                <ItemTemplate>
                                    <h6 class="mb-0 font-weight-bold text-dark"><%# Eval("ProductName") %></h6>
                                    <small class="text-muted"><i class="fas fa-tag mr-1"></i><%# Eval("CategoryName") %></small>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:BoundField DataField="Price" HeaderText="Price" DataFormatString="₹{0:0.00}" ItemStyle-CssClass="font-weight-bold text-success" />

                            <asp:TemplateField HeaderText="Type">
                                <ItemTemplate>
                                    <%# Convert.ToBoolean(Eval("IsVeg")) 
                                        ? "<span class='badge badge-success px-2 py-1'><i class='fas fa-leaf'></i> Veg</span>" 
                                        : "<span class='badge badge-danger px-2 py-1'><i class='fas fa-egg'></i> Egg</span>" %>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:BoundField DataField="CreatedAt" HeaderText="Added On" DataFormatString="{0:dd MMM yyyy}" ItemStyle-CssClass="text-muted small" />
                            
                            <asp:TemplateField HeaderText="Action" ItemStyle-CssClass="text-center" HeaderStyle-CssClass="text-center">
                                <ItemTemplate>
                                    <asp:LinkButton ID="btnEdit" runat="server" CssClass="action-btn btn-edit shadow-sm" CommandName="EditProd" CommandArgument='<%# Eval("ProductID") %>' ToolTip="Edit Product">
                                        <i class="fas fa-edit"></i>
                                    </asp:LinkButton>
                                    
                                    <asp:LinkButton ID="btnDelete" runat="server" CssClass="action-btn btn-delete shadow-sm" CommandName="DeleteProd" CommandArgument='<%# Eval("ProductID") + "|" + Eval("ProductImage") %>' ToolTip="Delete Product" OnClientClick="return confirm('Dhyan se! Kya is product ko pakka delete karna hai?');">
                                        <i class="fas fa-trash-alt"></i>
                                    </asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>

                <div class="modal fade" id="editModal" tabindex="-1" aria-labelledby="editModalLabel" aria-hidden="true">
                    <div class="modal-dialog modal-lg modal-dialog-centered">
                        <div class="modal-content shadow-lg">
                            <div class="modal-header">
                                <h5 class="modal-title" id="editModalLabel"><i class="fas fa-edit mr-2"></i>Edit Product</h5>
                                <button type="button" class="close btn-close-white" data-dismiss="modal" aria-label="Close">
                                    <span aria-hidden="true">&times;</span>
                                </button>
                            </div>
                            <div class="modal-body p-4">
                                <asp:HiddenField ID="hfEditProdID" runat="server" />
                                <asp:HiddenField ID="hfOldImagePath" runat="server" />

                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="small font-weight-bold text-muted text-uppercase">Product Name</label>
                                        <asp:TextBox ID="txtEditName" runat="server" CssClass="form-control filter-input"></asp:TextBox>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="small font-weight-bold text-muted text-uppercase">Category</label>
                                        <asp:DropDownList ID="ddlEditCategory" runat="server" CssClass="form-control filter-input"></asp:DropDownList>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="small font-weight-bold text-muted text-uppercase">Price (₹)</label>
                                        <asp:TextBox ID="txtEditPrice" runat="server" CssClass="form-control filter-input" TextMode="Number"></asp:TextBox>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="small font-weight-bold text-muted text-uppercase">Dietary Preference</label>
                                        <div class="diet-container">
                                            <asp:RadioButton ID="rbEditVeg" runat="server" GroupName="EditDiet" />
                                            <label for="<%= rbEditVeg.ClientID %>"><i class="fas fa-leaf mr-1"></i> Veg</label>

                                            <asp:RadioButton ID="rbEditEgg" runat="server" GroupName="EditDiet" />
                                            <label for="<%= rbEditEgg.ClientID %>"><i class="fas fa-egg mr-1"></i> Egg</label>
                                        </div>
                                    </div>
                                    <div class="col-md-12 mb-3">
                                        <label class="small font-weight-bold text-muted text-uppercase">Description</label>
                                        <asp:TextBox ID="txtEditDesc" runat="server" CssClass="form-control filter-input" TextMode="MultiLine" Rows="2"></asp:TextBox>
                                    </div>
                                    <div class="col-md-12 mb-3">
                                        <label class="small font-weight-bold text-muted text-uppercase d-block">Update Image (Optional)</label>
                                        <small class="text-danger mb-2 d-block">Sirf tabhi upload karein agar photo badalni ho.</small>
                                        <asp:FileUpload ID="fuEditImage" runat="server" CssClass="form-control p-1" />
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer bg-light border-0" style="border-radius: 0 0 20px 20px;">
                                <button type="button" class="btn btn-secondary font-weight-bold" data-dismiss="modal">Cancel</button>
                                <asp:Button ID="btnUpdateProd" runat="server" Text="Save Changes" CssClass="btn btn-success font-weight-bold px-4" OnClick="btnUpdateProd_Click" />
                            </div>
                        </div>
                    </div>
                </div>

            </ContentTemplate>
            <Triggers>
                <asp:PostBackTrigger ControlID="btnUpdateProd" />
            </Triggers>
        </asp:UpdatePanel>

    </div>

    <script>
        function openEditModal() {
            $('#editModal').modal('show');
        }
        function closeEditModal() {
            $('#editModal').modal('hide');
        }
    </script>
</asp:Content>