<%@ Page Title="Live Orders | BakeLab Seller" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="orders.aspx.cs" Inherits="seller_orders" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body { background-color: #f4f7f6; }
        .order-card { background: #fff; border-radius: 20px; padding: 25px; margin-bottom: 25px; box-shadow: 0 10px 30px rgba(0,0,0,0.05); border: 1px solid #f1f5f9; transition: 0.3s; position: relative; overflow: hidden; }
        .order-card:hover { transform: translateY(-5px); box-shadow: 0 15px 35px rgba(0,0,0,0.1); }
        
        /* Status Borders */
        .order-card.placed { border-left: 8px solid #ff4d6d; }
        .order-card.accepted { border-left: 8px solid #00b894; }
        .order-card.out-for-delivery { border-left: 8px solid #0984e3; }
        .order-card.delivered { border-left: 8px solid #636e72; opacity: 0.8; }
        .order-card.cancelled { border-left: 8px solid #d63031; opacity: 0.7; }

        /* Animation for New Orders */
        .placed { animation: pulse-border 2s infinite; }
        @keyframes pulse-border {
            0% { box-shadow: 0 0 0 0px rgba(255, 77, 109, 0.2); }
            100% { box-shadow: 0 0 0 15px rgba(255, 77, 109, 0); }
        }

        /* Badge Colors */
        .bg-light-danger { background: #fff0f3; color: #ff4d6d; }
        .bg-light-success { background: #e6fcf5; color: #00b894; }
        .bg-light-primary { background: #e7f5ff; color: #0984e3; }
        .bg-light-dark { background: #dfe6e9; color: #2d3436; }
        
        .live-indicator { color: #ff4d6d; font-weight: 800; font-size: 12px; letter-spacing: 1px; }
        .dot { height: 10px; width: 10px; background-color: #ff4d6d; border-radius: 50%; display: inline-block; margin-right: 5px; animation: blink 1s infinite; }
        @keyframes blink { 0% { opacity: 1; } 50% { opacity: 0.3; } 100% { opacity: 1; } }

        .filter-bar { background: #fff; padding: 12px 25px; border-radius: 50px; box-shadow: 0 5px 15px rgba(0,0,0,0.05); margin-bottom: 30px; }
        .search-input { border: none; width: 100%; outline: none; font-weight: 500; }
        
        .btn-action { border-radius: 50px; padding: 10px 25px; font-weight: 700; transition: 0.3s; border: none; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <audio id="orderSound" src="https://www.soundjay.com/buttons/beep-07a.mp3" preload="auto"></audio>

    <div class="container py-4">
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

        <div class="d-flex justify-content-between align-items-center mb-4 flex-wrap">
            <div class="mb-2">
                <h2 class="font-weight-bold mb-0">Live Orders Dashboard 🍰</h2>
                <span class="live-indicator"><span class="dot"></span>LIVE MONITORING ACTIVE (2s)</span>
            </div>
        </div>

        <div class="filter-bar d-flex align-items-center flex-wrap">
            <div class="flex-grow-1 d-flex align-items-center mb-2 mb-md-0">
                <i class="fa fa-search text-muted mr-2"></i>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="search-input" placeholder="Search customer or order ID..." AutoPostBack="true" OnTextChanged="txtSearch_TextChanged"></asp:TextBox>
            </div>
            <div class="px-md-3 border-left d-none d-md-block"></div>
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="border-0 font-weight-bold text-muted bg-transparent" AutoPostBack="true" OnSelectedIndexChanged="ddlStatus_SelectedIndexChanged">
                <asp:ListItem Text="All Today's Orders" Value="All"></asp:ListItem>
                <asp:ListItem Text="New Orders" Value="Placed"></asp:ListItem>
                <asp:ListItem Text="Preparing" Value="Accepted"></asp:ListItem>
                <asp:ListItem Text="On the Way" Value="Out for Delivery"></asp:ListItem>
                <asp:ListItem Text="Delivered" Value="Delivered"></asp:ListItem>
                <asp:ListItem Text="Cancelled" Value="Cancelled"></asp:ListItem>
            </asp:DropDownList>
        </div>

        <asp:UpdatePanel ID="upOrders" runat="server" UpdateMode="Conditional">
            <ContentTemplate>
                <asp:Timer ID="Timer1" runat="server" Interval="2000" OnTick="Timer1_Tick"></asp:Timer>
                <asp:HiddenField ID="hfOrderCount" runat="server" Value="0" />

                <div class="row">
                    <asp:Repeater ID="rptOrders" runat="server" OnItemCommand="rptOrders_ItemCommand">
                        <ItemTemplate>
                            <div class="col-12 col-lg-6">
                                <div class='<%# "order-card " + Eval("Status").ToString().ToLower().Replace(" ", "-") %>'>
                                    <div class="d-flex justify-content-between mb-3">
                                        <h5 class="font-weight-bold mb-0 text-dark">#<%# Eval("OrderID") %></h5>
                                        <span class='<%# "badge p-2 px-3 rounded-pill " + 
                                            (Eval("Status").ToString() == "Placed" ? "bg-light-danger" : 
                                             Eval("Status").ToString() == "Accepted" ? "bg-light-success" : 
                                             Eval("Status").ToString() == "Cancelled" ? "bg-dark text-white" : "bg-light-primary") %>'>
                                            <%# Eval("Status") %>
                                        </span>
                                    </div>
<div class="p-3 rounded-lg mb-3" style="background:#fcfcfc; border:1px solid #f1f1f1;">
    <h6 class="font-weight-bold text-danger mb-1"><%# Eval("ProductName") %></h6>
    
    <div class="d-flex justify-content-between align-items-center">
        <div class="small text-muted">
            Price: <b>₹<%# Eval("Price") %></b> <span class="mx-1">x</span> Qty: <b><%# Eval("Quantity") %></b>
        </div>
        
        <div class="text-dark font-weight-bold" style="font-size: 15px;">
            Total: ₹<%# Eval("GrandTotal") %>
        </div>
    </div>
</div>

                                    <div class="mb-4">
                                        <div class="small text-muted mb-1"><i class="fa fa-user mr-1"></i> <%# Eval("CustomerName") %></div>
                                        <div class="small text-muted mb-1"><i class="fa fa-phone mr-1"></i> <%# Eval("CustomerPhone") %></div>
                                        <div class="small text-muted"><i class="fa fa-map-marker-alt mr-1 text-danger"></i> <%# Eval("DeliveryAddress") %></div>
                                    </div>

                                    <div class="d-flex flex-wrap gap-2">
                                        <%-- Accept Button --%>
                                        <asp:LinkButton ID="btnAccept" runat="server" CommandName="Accept" CommandArgument='<%# Eval("OrderID") %>' 
                                            CssClass="btn btn-success btn-action shadow-sm mr-2" Visible='<%# Eval("Status").ToString()=="Placed" %>'>
                                            <i class="fa fa-check mr-1"></i> Accept
                                        </asp:LinkButton>

                                        <%-- Dispatch Button --%>
                                        <asp:LinkButton ID="btnDispatch" runat="server" CommandName="Dispatch" CommandArgument='<%# Eval("OrderID") %>' 
                                            CssClass="btn btn-primary btn-action shadow-sm mr-2" Visible='<%# Eval("Status").ToString()=="Accepted" %>'>
                                            <i class="fa fa-motorcycle mr-1"></i> Dispatch
                                        </asp:LinkButton>

                                        <%-- Deliver Button --%>
                                        <asp:LinkButton ID="btnDeliver" runat="server" CommandName="Deliver" CommandArgument='<%# Eval("OrderID") %>' 
                                            CssClass="btn btn-dark btn-action shadow-sm mr-2" Visible='<%# Eval("Status").ToString()=="Out for Delivery" %>'>
                                            <i class="fa fa-home mr-1"></i> Delivered
                                        </asp:LinkButton>

                                        <%-- Cancel Button (Added) --%>
                                        <asp:LinkButton ID="btnCancelOrder" runat="server" CommandName="CancelOrder" CommandArgument='<%# Eval("OrderID") %>' 
                                            CssClass="btn btn-outline-danger btn-action shadow-sm" 
                                            Visible='<%# Eval("Status").ToString()=="Placed" || Eval("Status").ToString()=="Accepted" %>'
                                            OnClientClick="return confirm('Pakka cancel karna hai? Stock wapas inventory mein chala jayega.');">
                                            <i class="fa fa-times mr-1"></i> Cancel
                                        </asp:LinkButton>

                                        <%-- Completed Label --%>
                                        <asp:Label ID="lblDone" runat="server" CssClass="text-success font-weight-bold h6" Text="✔ Completed" 
                                            Visible='<%# Eval("Status").ToString()=="Delivered" %>'></asp:Label>
                                            
                                        <%-- Cancelled Label --%>
                                        <asp:Label ID="lblCancelled" runat="server" CssClass="text-danger font-weight-bold h6" Text="✘ Order Cancelled" 
                                            Visible='<%# Eval("Status").ToString()=="Cancelled" %>'></asp:Label>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <asp:Panel ID="pnlNoOrders" runat="server" Visible="false" CssClass="text-center py-5">
                    <img src="https://cdn-icons-png.flaticon.com/512/4076/4076432.png" width="80" style="opacity:0.4" />
                    <h5 class="text-muted mt-3">No orders found. Dashboard is empty!</h5>
                </asp:Panel>

            </ContentTemplate>
        </asp:UpdatePanel>
    </div>

    <script>
        function playOrderSound() {
            var sound = document.getElementById('orderSound');
            if (sound) sound.play().catch(function (e) { console.log("Sound error"); });
        }
    </script>
</asp:Content>