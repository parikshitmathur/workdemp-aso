<%@ Page Title="" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="slider.aspx.cs" Inherits="admin_slider" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        body { background-color: #f8faff; font-family: 'Plus Jakarta Sans', sans-serif; }
        .admin-card { background: #ffffff; border-radius: 20px; box-shadow: 0 10px 30px rgba(0, 0, 0, 0.05); padding: 30px; margin-bottom: 30px; }
        .page-title { font-weight: 800; color: #1a202c; margin-bottom: 25px; display: flex; align-items: center; gap: 10px; }
        .page-title::before { content: ''; width: 6px; height: 30px; background: #27ae60; border-radius: 10px; display: inline-block; }
        label { font-weight: 700; color: #4a5568; font-size: 0.9rem; margin-bottom: 8px; display: block; }
        .form-control { border-radius: 12px; border: 1.5px solid #e2e8f0; padding: 12px 15px; transition: 0.3s; width: 100%; }
        .form-control:focus { border-color: #27ae60; box-shadow: 0 0 0 4px rgba(39, 174, 96, 0.1); outline: none; }
        .btn-action { border-radius: 12px; padding: 12px 20px; font-weight: 700; transition: 0.3s; display: inline-flex; align-items: center; justify-content: center; gap: 8px; border: none; cursor: pointer; }
        .btn-save { background: #27ae60; color: white; width: 100%; }
        .btn-save:hover { background: #219150; transform: translateY(-2px); }
        .btn-cancel { background: #edf2f7; color: #4a5568; width: 100%; margin-top: 10px; }
        .table-wrap { border-radius: 20px; overflow: hidden; background: white; box-shadow: 0 4px 15px rgba(0,0,0,0.03); }
        .table thead { background: #f1f5f9; }
        .table thead th { color: #64748b; text-transform: uppercase; font-size: 0.75rem; letter-spacing: 0.05em; padding: 18px; border: none; text-align: left; }
        .table td { vertical-align: middle; padding: 18px; border-top: 1px solid #f1f5f9; }
        .img-preview { width: 100px; height: 60px; object-fit: cover; border-radius: 12px; border: 2px solid #fff; box-shadow: 0 4px 10px rgba(0,0,0,0.1); }
        .btn-edit { color: #3182ce; background: #ebf8ff; border: none; padding: 8px 12px; border-radius: 8px; cursor: pointer; text-decoration: none; }
        .btn-delete { color: #e53e3e; background: #fff5f5; border: none; padding: 8px 12px; border-radius: 8px; cursor: pointer; text-decoration: none; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container mt-5">
        <h3 class="page-title">Manage Hero Banners</h3>
        
        <asp:HiddenField ID="hfBannerID" runat="server" Value="0" />
        <asp:HiddenField ID="hfOldImagePath" runat="server" />

        <div class="admin-card">
            <div class="row align-items-end">
                <div class="col-md-4">
                    <label>Banner Title</label>
                    <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" placeholder="E.g. Delicious Cakes"></asp:TextBox>
                </div>
                <div class="col-md-3">
                    <label>Badge Text</label>
                    <asp:TextBox ID="txtSubtitle" runat="server" CssClass="form-control" placeholder="E.g. Chef's Special"></asp:TextBox>
                </div>
                <div class="col-md-3">
                    <label>Image File <small class="text-muted">(Leave blank if editing)</small></label>
                    <asp:FileUpload ID="fuBanner" runat="server" CssClass="form-control" />
                </div>
                <div class="col-md-2">
                    <asp:Button ID="btnSave" runat="server" Text="Save Banner" CssClass="btn-action btn-save" OnClick="btnSave_Click" />
                    <asp:Button ID="btnCancel" runat="server" Text="Cancel" CssClass="btn-action btn-cancel" OnClick="btnCancel_Click" Visible="false" />
                </div>
            </div>
        </div>

        <div class="table-wrap">
            <asp:GridView ID="gvBanners" runat="server" AutoGenerateColumns="False" 
                CssClass="table table-hover mb-0" 
                OnRowDeleting="gvBanners_RowDeleting" 
                OnRowCommand="gvBanners_RowCommand"
                DataKeyNames="BannerID">
                <Columns>
                    <asp:BoundField DataField="BannerTitle" HeaderText="Main Title" />
                    <asp:BoundField DataField="BannerSubtitle" HeaderText="Badge" />
                    <asp:TemplateField HeaderText="Preview">
                        <ItemTemplate>
                            <img src='<%# Eval("BannerImage") %>' class="img-preview" />
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Actions">
                        <ItemTemplate>
                            <asp:LinkButton ID="lbEdit" runat="server" CommandName="EditRow" CommandArgument='<%# Container.DisplayIndex %>' CssClass="btn-edit mr-2">
                                <i class="fa fa-edit"></i> Edit
                            </asp:LinkButton>
                            <asp:LinkButton ID="lbDelete" runat="server" CommandName="Delete" CssClass="btn-delete" 
                                OnClientClick="return confirm('Pakka delete karna hai?');">
                                <i class="fa fa-trash"></i>
                            </asp:LinkButton>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>