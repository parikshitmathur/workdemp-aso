<%@ Page Title="Add New Product" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="addproduct.aspx.cs" Inherits="seller_addproduct" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .product-card { background: #fff; border-radius: 20px; border: none; box-shadow: 0 10px 30px rgba(0,0,0,0.05); padding: 40px; }
        .section-title { font-weight: 800; color: #1e293b; font-size: 1.5rem; margin-bottom: 10px; }
        .section-subtitle { color: #64748b; font-size: 0.9rem; margin-bottom: 30px; }

        /* Form Styling */
        .form-label { font-weight: 700; color: #475569; font-size: 0.85rem; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 8px; display: block; }
        .form-control-premium { 
            border-radius: 12px; border: 2px solid #e2e8f0; padding: 12px 18px; font-weight: 600; color: #1e293b; transition: all 0.3s ease; 
        }
        .form-control-premium:focus { border-color: #3b82f6; box-shadow: 0 0 0 4px rgba(59, 130, 246, 0.1); outline: none; }

        /* Diet Section Radio Chips */
        .diet-toggle-container { display: flex; gap: 15px; margin-top: 5px; }
        .diet-toggle-container span { display: inline-block; }
        .diet-toggle-container input[type="radio"] { display: none; }
        .diet-toggle-container label {
            padding: 10px 20px; border-radius: 12px; background: #f8fafc; border: 2px solid #e2e8f0; 
            cursor: pointer; font-weight: 700; color: #64748b; transition: all 0.3s ease; margin: 0;
        }
        .diet-toggle-container input[type="radio"]:checked + label {
            background: #3b82f6; color: #fff; border-color: #2563eb; box-shadow: 0 4px 12px rgba(59,130,246,0.3);
        }

        /* Image Upload Box */
        .upload-box { border: 2px dashed #cbd5e1; border-radius: 15px; padding: 20px; text-align: center; background: #f8fafc; transition: 0.3s; }
        .upload-box:hover { border-color: #3b82f6; background: #f1f5f9; }

        .btn-save-product { 
            background: linear-gradient(135deg, #10b981 0%, #059669 100%); color: white !important; 
            font-weight: 800; padding: 15px; border: none; border-radius: 12px; width: 100%; 
            box-shadow: 0 10px 20px rgba(16,185,129,0.25); font-size: 1.1rem; transition: 0.3s; margin-top: 20px;
        }
        .btn-save-product:hover { transform: translateY(-3px); box-shadow: 0 15px 25px rgba(16,185,129,0.35); }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <asp:ScriptManager ID="sm1" runat="server"></asp:ScriptManager>
    
    <div class="container py-5">
        <div class="row justify-content-center">
            <div class="col-lg-10 col-xl-8">
                <div class="product-card">
                    <div class="text-center">
                        <h2 class="section-title"><i class="fas fa-plus-circle text-primary mr-2"></i>Product Studio</h2>
                        <p class="section-subtitle">Apni bakery ka naya item yahan se add karein.</p>
                    </div>

                    <asp:UpdatePanel ID="upProduct" runat="server">
                        <ContentTemplate>
                            <div class="row">
                                <div class="col-md-12 mb-4">
                                    <label class="form-label"><i class="fas fa-tag mr-1"></i> Product Title</label>
                                    <asp:TextBox ID="txtName" runat="server" CssClass="form-control form-control-premium" placeholder="e.g. Belgian Chocolate Truffle Cake"></asp:TextBox>
                                </div>

                                <div class="col-md-6 mb-4">
                                    <label class="form-label"><i class="fas fa-th-large mr-1"></i> Category</label>
                                    <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-control form-control-premium" 
                                        AutoPostBack="true" OnSelectedIndexChanged="ddlCategory_SelectedIndexChanged">
                                    </asp:DropDownList>
                                </div>

                                <div class="col-md-6 mb-4">
                                    <label class="form-label"><i class="fas fa-rupee-sign mr-1"></i> Price (INR)</label>
                                    <asp:TextBox ID="txtPrice" runat="server" CssClass="form-control form-control-premium" placeholder="0.00" TextMode="Number"></asp:TextBox>
                                </div>

                                <div class="col-md-12 mb-4">
                                    <label class="form-label"><i class="fas fa-align-left mr-1"></i> Description</label>
                                    <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control form-control-premium" TextMode="MultiLine" Rows="3" placeholder="Isko khake maza aa jayega..."></asp:TextBox>
                                </div>

                                <div class="col-md-12 mb-4" id="dietSection" runat="server">
                                    <label class="form-label"><i class="fas fa-leaf mr-1"></i> Dietary Choice</label>
                                    <div class="diet-toggle-container">
                                        <asp:RadioButton ID="rbVeg" runat="server" GroupName="Diet" Checked="true" />
                                        <asp:Label ID="Label1" AssociatedControlID="rbVeg" runat="server" CssClass="diet-label">🌿 Pure Veg (Eggless)</asp:Label>

                                        <asp:RadioButton ID="rbEgg" runat="server" GroupName="Diet" />
                                        <asp:Label ID="Label2" AssociatedControlID="rbEgg" runat="server" CssClass="diet-label">🥚 Contains Egg</asp:Label>
                                    </div>
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>

                    <div class="row">
                        <div class="col-md-12 mb-4">
                            <label class="form-label"><i class="fas fa-image mr-1"></i> Product Display Image</label>
                            <div class="upload-box">
                                <asp:FileUpload ID="fuImage" runat="server" CssClass="w-100" />
                                <p class="small text-muted mt-2 mb-0">Best size: 800x800 px (PNG/JPG)</p>
                            </div>
                        </div>

                        <div class="col-md-12">
                            <asp:Button ID="btnSave" runat="server" Text="🚀 Publish Product Now" CssClass="btn-save-product" OnClick="btnSave_Click" />
                        </div>

                        <div class="col-md-12 mt-4 text-center">
                            <asp:Label ID="lblMsg" runat="server" CssClass="font-weight-bold"></asp:Label>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>