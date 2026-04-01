<%@ Page Title="Admin | Orders" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="Orders.aspx.cs" Inherits="admin_Orders" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Plus Jakarta Sans', sans-serif; background-color: #f4f7fe; }
        .order-card { background: #fff; border-radius: 20px; box-shadow: 0 10px 30px rgba(0,0,0,0.04); padding: 25px; margin-bottom: 20px; }
        .table thead th { background: #f9fafb; color: #8e94a3; font-size: 11px; text-transform: uppercase; letter-spacing: 1px; padding: 15px; border: none; }
        .table tbody td { padding: 18px 15px; border-bottom: 1px solid #f1f4f9; vertical-align: middle; }
        
        /* Modern Badges */
        .status-badge { padding: 6px 14px; border-radius: 10px; font-size: 11px; font-weight: 700; display: inline-block; }
        .status-placed { background: #e0f2fe; color: #0369a1; }
        .status-cancelled { background: #fee2e2; color: #b91c1c; }
        .status-outfordelivery { background: #fef3c7; color: #92400e; }
        .status-delivered { background: #dcfce7; color: #15803d; }

        .btn-view-modern { background: #4f46e5; color: #fff; border: none; padding: 8px 18px; border-radius: 12px; font-size: 12px; font-weight: 600; cursor:pointer; text-decoration:none; }
        
        /* Custom Modal CSS */
        #orderModal { display:none; background:rgba(0,0,0,0.6); position:fixed; top:0; left:0; width:100%; height:100%; z-index:9999; }
        .modal-container { background:white; width:90%; max-width:600px; margin:50px auto; border-radius:24px; overflow:hidden; box-shadow:0 20px 50px rgba(0,0,0,0.3); animation: slideIn 0.3s ease-out; }
        @keyframes slideIn { from { transform: translateY(-30px); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
        .modal-header { padding:20px; border-bottom:1px solid #eee; display:flex; justify-content:space-between; align-items:center; }
        .modal-body { padding:25px; max-height:70vh; overflow-y:auto; }
        .item-list { background:#f8fafc; border-radius:12px; padding:12px; margin-bottom:8px; display:flex; justify-content:space-between; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
<asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

<div class="container-fluid py-4">
    <div class="row mb-4 align-items-center">
        <div class="col-md-6">
            <h2 class="fw-bold text-dark mb-1">Bakery Orders</h2>
            <p class="text-muted small">Manage and track your cake deliveries</p>
        </div>
        <div class="col-md-6 d-flex justify-content-md-end gap-2">
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" style="border-radius:12px; width:250px;" 
                AutoPostBack="true" OnTextChanged="txtSearch_TextChanged" placeholder="Search Order ID/Name..." />
            
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select" style="border-radius:12px; width:160px;" 
                AutoPostBack="true" OnSelectedIndexChanged="ddlStatus_SelectedIndexChanged">
                <asp:ListItem Text="All Orders" Value="All"></asp:ListItem>
                <asp:ListItem Value="Placed">Placed</asp:ListItem>
                <asp:ListItem Value="Out For Delivery">Out For Delivery</asp:ListItem>
                <asp:ListItem Value="Cancelled">Cancelled</asp:ListItem>
            </asp:DropDownList>
        </div>
    </div>

    <div class="order-card">
        <div class="table-responsive">
            <table class="table">
                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Customer</th>
                        <th>Amount</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptOrders" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-bold" style="color:#4f46e5;">#<%# Eval("OrderID") %></td>
                                <td>
                                    <div class="fw-bold"><%# Eval("CustomerName") %></div>
                                    <div class="text-muted small"><%# Eval("CustomerPhone") %></div>
                                </td>
                                <td class="fw-bold">₹<%# Eval("FinalGrandTotal") %></td>
                                <td>
                                    <span class='status-badge status-<%# Eval("OrderStatus").ToString().ToLower().Replace(" ", "") %>'>
                                        <%# Eval("OrderStatus") %>
                                    </span>
                                </td>
                                <td>
                                    <asp:UpdatePanel ID="updBtn" runat="server" UpdateMode="Conditional">
                                        <ContentTemplate>
                                            <asp:LinkButton ID="btnView" runat="server" CssClass="btn-view-modern" 
                                                CommandArgument='<%# Eval("OrderID") %>' OnClick="btnView_Click">
                                                View Details
                                            </asp:LinkButton>
                                        </ContentTemplate>
                                    </asp:UpdatePanel>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
        <div id="divEmpty" runat="server" visible="false" class="text-center p-5">
            <h5 class="text-muted">No orders found matching your search.</h5>
        </div>
    </div>
</div>

<div id="orderModal">
    <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional">
        <ContentTemplate>
            <div class="modal-container">
                <div class="modal-header">
                    <h4 class="fw-bold m-0">Order #<asp:Literal ID="litOrderID" runat="server"></asp:Literal></h4>
                    <button type="button" onclick="hideModal()" style="border:none; background:none; font-size:24px; cursor:pointer;">&times;</button>
                </div>
                <div class="modal-body">
                    <div style="background:#eef2ff; padding:15px; border-radius:15px; margin-bottom:20px;">
                        <p class="mb-1"><b>Bakery:</b> <asp:Literal ID="litBakeryName" runat="server"></asp:Literal></p>
                        <p class="mb-0"><b>Address:</b> <asp:Literal ID="litFullAddr" runat="server"></asp:Literal></p>
                    </div>

                    <h6 class="fw-bold mb-3">Items Summary:</h6>
                    <asp:Repeater ID="rptItems" runat="server">
                        <ItemTemplate>
                            <div class="item-list">
                                <span><%# Eval("ProductName") %> <small>x<%# Eval("Quantity") %></small></span>
                                <span class="fw-bold">₹<%# Eval("ItemTotal") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>

                    <asp:Panel ID="pnlCancel" runat="server" Visible="false" style="margin-top:20px; padding:15px; background:#fee2e2; border-radius:12px; color:#b91c1c;">
                        <p class="mb-0"><b>Cancellation:</b> <asp:Literal ID="litCancelReason" runat="server"></asp:Literal></p>
                    </asp:Panel>

                    <div style="margin-top:25px; border-top:2px solid #f1f4f9; padding-top:15px; display:flex; justify-content:space-between; align-items:center;">
                        <span class="text-muted fw-bold">Grand Total Paid:</span>
                        <h3 class="fw-bold text-success m-0">₹<asp:Literal ID="litTotal" runat="server"></asp:Literal></h3>
                    </div>
                </div>
                <div style="padding:15px; text-align:center; background:#f9fafb;">
                    <button type="button" onclick="hideModal()" class="btn-view-modern" style="background:#64748b; width:100%;">Close Details</button>
                </div>
            </div>
        </ContentTemplate>
    </asp:UpdatePanel>
</div>

<script type="text/javascript">
    function showOrderModal() {
        document.getElementById("orderModal").style.display = "block";
    }
    function hideModal() {
        document.getElementById("orderModal").style.display = "none";
    }
</script>

</asp:Content>