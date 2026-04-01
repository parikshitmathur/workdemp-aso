<%@ Page Title="Manage Categories" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="addcategory.aspx.cs" Inherits="seller_addcategory" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .cat-card { background: #fff; border-radius: 20px; border: none; box-shadow: 0 10px 30px rgba(0,0,0,0.05); padding: 30px; }
        .section-title { font-weight: 800; color: #1e293b; font-size: 1.25rem; margin-bottom: 20px; }
        
        /* PREMIUM CLIENT-SIDE TABS */
        .nav-pills .nav-link { 
            border-radius: 12px; font-weight: 700; color: #64748b; padding: 12px 15px; text-align: center; 
            transition: all 0.3s ease; background: transparent; border: 2px solid transparent; 
        }
        .nav-pills .nav-link:hover { color: #3b82f6; background: #f8fafc; }
        .nav-pills .nav-link.active { 
            background: #fff; color: #3b82f6; box-shadow: 0 4px 15px rgba(0,0,0,0.08); border-color: #e2e8f0; 
        }
        .tab-content { background: #f8fafc; border-radius: 15px; padding: 20px; border: 1px solid #e2e8f0; margin-bottom: 25px; min-height: 150px; }

        /* MULTI-SELECT CHIPS */
        .chk-chip-container { display: flex; flex-wrap: wrap; margin-left: -5px; }
        .chk-chip-container span { display: inline-block; }
        .chk-chip-container input[type="checkbox"] { display: none; }
        .chk-chip-container label {
            display: inline-block; padding: 10px 20px; border-radius: 50px; 
            background: #fff; border: 2px solid #e2e8f0; cursor: pointer; 
            font-weight: 600; color: #64748b; margin: 5px; transition: all 0.3s ease; user-select: none;
        }
        .chk-chip-container input[type="checkbox"]:checked + label {
            background: #3b82f6; color: #fff; border-color: #2563eb; 
            box-shadow: 0 4px 15px rgba(59,130,246,0.35); transform: translateY(-2px);
        }
        
        /* Custom Input */
        .custom-input-grp { border-radius: 12px; overflow: hidden; box-shadow: 0 4px 15px rgba(0,0,0,0.03); border: 2px solid #e2e8f0; }
        .custom-input-grp input { border: none; padding: 15px 20px; font-weight: 500; }
        .custom-input-grp input:focus { box-shadow: none; outline: none; }
        
        .btn-add-bulk { background: linear-gradient(135deg, #10b981 0%, #059669 100%); color: white !important; font-weight: 700; padding: 15px 25px; border: none; border-radius: 12px; transition: 0.3s; width: 100%; box-shadow: 0 5px 15px rgba(16,185,129,0.3); font-size: 1.1rem; display: block; }
        .btn-add-bulk:hover { transform: translateY(-3px); box-shadow: 0 8px 20px rgba(16,185,129,0.4); text-decoration: none;}

        /* Table & Pagination */
        .cat-table th { background: #f8fafc; text-transform: uppercase; font-size: 0.8rem; letter-spacing: 0.5px; color: #64748b; border-bottom: 2px solid #e2e8f0; padding: 15px; }
        .cat-table td { vertical-align: middle; font-weight: 600; color: #1e293b; padding: 12px 15px; }
        .btn-delete { color: #ef4444; background: #fee2e2; border-radius: 8px; width: 35px; height: 35px; display: inline-flex; align-items: center; justify-content: center; transition: 0.2s; }
        .btn-delete:hover { background: #ef4444; color: white; }

        /* PREMIUM PAGINATION STYLING */
        .premium-pager table { margin: 15px auto; border: none; }
        .premium-pager td { padding: 0 4px; }
        .premium-pager a, .premium-pager span {
            display: block; width: 32px; height: 32px; line-height: 32px; text-align: center;
            border-radius: 8px; font-weight: 700; text-decoration: none; transition: 0.3s;
        }
        .premium-pager a { background: #f1f5f9; color: #64748b; border: 1px solid #e2e8f0; }
        .premium-pager a:hover { background: #3b82f6; color: #fff; transform: translateY(-2px); }
        .premium-pager span { background: #3b82f6; color: #fff; box-shadow: 0 4px 10px rgba(59,130,246,0.3); }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>
    
    <div class="container-fluid py-4">
        <asp:UpdatePanel ID="upCategories" runat="server">
            <ContentTemplate>
                
                <div class="row">
                    <div class="col-lg-7 mb-4">
                        <div class="cat-card h-100">
                            <h4 class="section-title"><i class="fas fa-layer-group text-primary mr-2"></i>Smart Category Adder</h4>
                            <p class="text-muted small mb-3">Har tab me jaakar items select karo. Ek hi baar 'Save' dabane par sab add ho jayega!</p>
                            
                            <ul class="nav nav-pills d-flex mb-3" id="pills-tab" role="tablist">
                                <li class="nav-item flex-fill mx-1">
                                    <a class="nav-link active" id="pills-bakery-tab" data-toggle="pill" href="#pills-bakery" role="tab"><i class="fas fa-bread-slice mr-1"></i> Bakery</a>
                                </li>
                                <li class="nav-item flex-fill mx-1">
                                    <a class="nav-link" id="pills-org-tab" data-toggle="pill" href="#pills-org" role="tab"><i class="fas fa-glass-cheers mr-1"></i> Organizer</a>
                                </li>
                                <li class="nav-item flex-fill mx-1">
                                    <a class="nav-link" id="pills-home-tab" data-toggle="pill" href="#pills-home" role="tab"><i class="fas fa-home mr-1"></i> Home Baker</a>
                                </li>
                            </ul>

                            <div class="tab-content" id="pills-tabContent">
                                <div class="tab-pane fade show active" id="pills-bakery" role="tabpanel">
                                    <div class="chk-chip-container">
                                        <asp:CheckBoxList ID="chkBakery" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal"></asp:CheckBoxList>
                                        <asp:Label ID="lblNoBakery" runat="server" CssClass="text-success font-weight-bold w-100 mt-2" Visible="false"><i class="fas fa-check-double mr-1"></i> Sab add ho gaya bhai yahan se!</asp:Label>
                                    </div>
                                </div>
                                
                                <div class="tab-pane fade" id="pills-org" role="tabpanel">
                                    <div class="chk-chip-container">
                                        <asp:CheckBoxList ID="chkOrganizer" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal"></asp:CheckBoxList>
                                        <asp:Label ID="lblNoOrg" runat="server" CssClass="text-success font-weight-bold w-100 mt-2" Visible="false"><i class="fas fa-check-double mr-1"></i> Organizer ki saari category aa chuki hai.</asp:Label>
                                    </div>
                                </div>

                                <div class="tab-pane fade" id="pills-home" role="tabpanel">
                                    <div class="chk-chip-container">
                                        <asp:CheckBoxList ID="chkHomeBaker" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal"></asp:CheckBoxList>
                                        <asp:Label ID="lblNoHome" runat="server" CssClass="text-success font-weight-bold w-100 mt-2" Visible="false"><i class="fas fa-check-double mr-1"></i> Home Baker items already added hain!</asp:Label>
                                    </div>
                                </div>
                            </div>

                            <div class="pt-2">
                                <label class="small font-weight-bold text-muted text-uppercase mb-2"><i class="fas fa-robot mr-1"></i> Auto-Emoji Custom Add</label>
                                <p class="small text-info mb-2">Agar upar list me kuch nahi mila, toh yahan comma (,) laga ke likh do.</p>
                                <div class="input-group custom-input-grp mb-4">
                                    <asp:TextBox ID="txtCustomCategory" runat="server" CssClass="form-control" placeholder="e.g. Muffins, Wedding Decor, Ice Cream..."></asp:TextBox>
                                </div>
                            </div>

                            <asp:LinkButton ID="btnSaveBulk" runat="server" CssClass="btn btn-add-bulk text-center" OnClick="btnSaveBulk_Click">
                                <i class="fas fa-bolt mr-2"></i> Save All Selected & Custom Items
                            </asp:LinkButton>
                            
                            <div class="mt-3 text-center">
                                <asp:Label ID="lblMsg" runat="server" CssClass="font-weight-bold"></asp:Label>
                            </div>
                        </div>
                    </div>

                    <div class="col-lg-5 mb-4">
                        <div class="cat-card h-100">
                            <h4 class="section-title"><i class="fas fa-list-ul text-info mr-2"></i>My Active Categories</h4>
                            
                            <div class="table-responsive">
                                <asp:GridView ID="gvCategories" runat="server" CssClass="table cat-table" 
                                    AutoGenerateColumns="false" GridLines="None" 
                                    AllowPaging="true" PageSize="8" OnPageIndexChanging="gvCategories_PageIndexChanging"
                                    EmptyDataText="<div class='text-center p-5 text-muted'><i class='fas fa-box-open fa-3x mb-3 text-light'></i><br/><h4>Dukaan khali hai!</h4><p>Left side se items select karo.</p></div>" 
                                    OnRowCommand="gvCategories_RowCommand">
                                    
                                    <Columns>
                                        <asp:BoundField DataField="CategoryName" HeaderText="Category Name" />
                                        
                                        <asp:TemplateField HeaderText="Action" ItemStyle-Width="80px" ItemStyle-CssClass="text-center" HeaderStyle-CssClass="text-center">
                                            <ItemTemplate>
                                                <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-delete shadow-sm" CommandName="DeleteCat" CommandArgument='<%# Eval("CategoryID") %>' ToolTip="Remove Category" OnClientClick="return confirm('Pakka isko uda dena hai?');">
                                                    <i class="fas fa-trash-alt"></i>
                                                </asp:LinkButton>
                                            </ItemTemplate>
                                        </asp:TemplateField>
                                    </Columns>

                                    <PagerStyle CssClass="premium-pager" HorizontalAlign="Center" />
                                </asp:GridView>
                            </div>
                        </div>
                    </div>
                </div>

            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>