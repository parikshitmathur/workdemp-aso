<%@ Page Title="Bakery Reports | Admin" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="admin_reports.aspx.cs" Inherits="admin_reports" %>

<asp:Content ID="Content1" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
    <style>
        .report-card { background: #fff; border-radius: 20px; box-shadow: 0 10px 30px rgba(0,0,0,0.05); border: none; margin-bottom: 25px; padding: 25px; }
        .table-premium { border-collapse: separate; border-spacing: 0 10px; }
        .table-premium thead th { border: none; color: #94a3b8; font-size: 11px; text-transform: uppercase; letter-spacing: 1px; padding: 15px; }
        .table-premium tbody tr { background: #fdfdfd; box-shadow: 0 2px 10px rgba(0,0,0,0.02); transition: 0.3s; }
        .table-premium tbody tr:hover { transform: scale(1.01); background: #fff5f6; }
        .table-premium td { padding: 15px; border: none; vertical-align: middle; }
        .badge-rating { background: #2ecc71; color: #fff; padding: 5px 12px; border-radius: 10px; font-weight: 800; font-size: 12px; }
    </style>

    <div class="container-fluid py-4">
        <div class="d-flex justify-content-between align-items-center mb-4 px-2">
            <h3 class="font-weight-bold m-0"><i class="fas fa-chart-pie text-danger mr-2"></i> Performance Analytics</h3>
            <span class="text-muted small">Updated: <%= DateTime.Now.ToString("dd MMM, yyyy") %></span>
        </div>

        <div class="row">
            <div class="col-lg-6">
                <div class="report-card">
                    <h5 class="font-weight-bold mb-4"><i class="fas fa-medal text-warning mr-2"></i> Top Bakeries</h5>
                    <div class="table-responsive">
                        <asp:GridView ID="gvBakeries" runat="server" CssClass="table table-premium" AutoGenerateColumns="false" GridLines="None">
                            <Columns>
                                <asp:BoundField DataField="ShopName" HeaderText="Bakery Name" />
                                <asp:TemplateField HeaderText="Avg Rating">
                                    <ItemTemplate>
                                        <span class="badge-rating"><%# string.Format("{0:0.0}", Eval("AvgRating")) %> <i class="fas fa-star ml-1" style="font-size:9px;"></i></span>
                                    </ItemTemplate>
                                </asp:TemplateField>
                                <asp:BoundField DataField="TotalReviews" HeaderText="Reviews" ItemStyle-Font-Bold="true" />
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>

            <div class="col-lg-6">
                <div class="report-card">
                    <h5 class="font-weight-bold mb-4"><i class="fas fa-fire text-danger mr-2"></i> Trending Products</h5>
                    <div class="table-responsive">
                        <asp:GridView ID="gvProducts" runat="server" CssClass="table table-premium" AutoGenerateColumns="false" GridLines="None">
                            <Columns>
                                <asp:BoundField DataField="ProductName" HeaderText="Product" />
                                <asp:BoundField DataField="ShopName" HeaderText="Source Bakery" />
                                <asp:TemplateField HeaderText="Rating">
                                    <ItemTemplate><b class="text-dark"><%# string.Format("{0:0.0}", Eval("Rating")) %> ⭐</b></ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>