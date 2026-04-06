<%@ Page Title="Checkout | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="checkout.aspx.cs" Inherits="bakery_checkout" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root { --p-red: #ff4d6d; --p-dark: #2b2d42; }
        body { background-color: #f8fafc; font-family: 'Segoe UI', Tahoma, sans-serif; }
        .checkout-card { background: #fff; border-radius: 20px; padding: 25px; box-shadow: 0 10px 30px rgba(0,0,0,0.05); border: none; margin-bottom: 20px; }
        .form-input { background: #f1f5f9; border: 2px solid transparent; border-radius: 12px; padding: 12px 15px; margin-bottom: 15px; font-weight: 500; transition: 0.3s; }
        .form-input:focus { border-color: var(--p-red); background: #fff; outline: none; }
        .gps-btn { background: #fff0f3; color: var(--p-red); border: 2px dashed var(--p-red); border-radius: 15px; padding: 15px; width: 100%; font-weight: 700; margin-bottom: 20px; transition: 0.3s; cursor: pointer; text-align: center; }
        .gps-btn:hover { background: var(--p-red); color: white; border-style: solid; }
        .summary-row { display: flex; justify-content: space-between; margin-bottom: 12px; font-weight: 600; align-items: center; }
        .grand-total { font-size: 26px; color: var(--p-red); border-top: 2px dashed #eee; padding-top: 15px; margin-top: 15px; font-weight: 800; }
        #successOverlay { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.85); z-index: 9999; display: none; align-items: center; justify-content: center; }
        .success-box { background: #fff; padding: 40px; border-radius: 30px; max-width: 500px; width: 90%; text-align: center; box-shadow: 0 20px 50px rgba(0,0,0,0.3); animation: popIn 0.4s cubic-bezier(0.68, -0.55, 0.27, 1.55); }
        @keyframes popIn { from { transform: scale(0.5); opacity: 0; } to { transform: scale(1); opacity: 1; } }
    </style>

    <div id="successOverlay">
        <div class="success-box">
            <i class="fa-solid fa-circle-check text-success mb-4" style="font-size: 80px;"></i>
            <h2 class="font-weight-bold">Order Confirmed! 🎉</h2>
            <p class="text-muted mb-4">Aapka order mil gaya hai! Hamara partner jald hi pahunch jayega.</p>
            <a id="lnkTrack" href="#" class="btn btn-danger btn-lg px-5 rounded-pill font-weight-bold shadow w-100">Track My Order</a>
        </div>
    </div>

    <div class="container py-5">
        <div class="row">
    <div class="col-lg-7">
    <div class="checkout-card">
        <h4 class="font-weight-bold mb-4">Delivery Details 📍</h4>
        <div class="gps-btn" id="btnGPS" onclick="getLocation()">
            <i class="fa-solid fa-location-crosshairs mr-2"></i> Auto-Detect My Location
        </div>
        
        <div class="row">
            <div class="col-md-6">
                <label class="small font-weight-bold">NAME</label>
                <asp:TextBox ID="txtName" runat="server" CssClass="form-control form-input" required="required"></asp:TextBox>
            </div>
            <div class="col-md-6">
                <label class="small font-weight-bold">PHONE</label>
                <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control form-input" 
                    MaxLength="10" 
                    onkeypress="return event.charCode >= 48 && event.charCode <= 57" 
                    onpaste="return false;" 
                    required="required">
                </asp:TextBox>
            </div>
        </div>
        
        <label class="small font-weight-bold">ADDRESS</label>
        <asp:TextBox ID="txtAddress" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control form-input" required="required"></asp:TextBox>
        
        <div class="row">
            <div class="col-md-6">
                <asp:TextBox ID="txtCity" runat="server" placeholder="City" CssClass="form-control form-input" required="required"></asp:TextBox>
            </div>
            <div class="col-md-6">
                <asp:TextBox ID="txtPincode" runat="server" placeholder="Pincode" CssClass="form-control form-input" 
                    MaxLength="6" 
                    onkeypress="return event.charCode >= 48 && event.charCode <= 57" 
                    onpaste="return false;" 
                    required="required">
                </asp:TextBox>
            </div>
        </div>
    </div>
</div>
            <div class="col-lg-5">
                <div class="checkout-card border-top border-danger" style="border-width: 5px !important;">
                    <h4 class="font-weight-bold mb-4">Summary 🧾</h4>
                    <asp:Repeater ID="rptSummary" runat="server">
                        <ItemTemplate>
                            <div class="summary-row text-muted small">
                                <span><%# Eval("ProductName") %> (x<%# Eval("Qty") %>)</span>
                                <span>₹<%# Eval("ItemTotal") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    <hr />
                    <div class="summary-row"><span>Subtotal</span><span>₹<asp:Literal ID="litSubtotal" runat="server"></asp:Literal></span></div>
                    <div class="summary-row"><span>Delivery</span><span>₹<asp:Literal ID="litDeliveryCharge" runat="server"></asp:Literal></span></div>
                    <div class="summary-row text-success"><span>Platform Fees</span><span>FREE</span></div>
                    <div class="summary-row grand-total"><span>Total</span><span>₹<asp:Literal ID="litGrandTotal" runat="server"></asp:Literal></span></div>
                    <asp:Button ID="btnPlaceOrder" runat="server" Text="Confirm Order 🚀" CssClass="btn btn-danger btn-block py-3 mt-4 rounded-pill font-weight-bold" OnClick="btnPlaceOrder_Click" />
                    <asp:Label ID="lblError" runat="server" CssClass="text-danger mt-3 d-block text-center"></asp:Label>
                </div>
            </div>
        </div>
    </div>

    <script>
        function showSuccessPopup(orderID) {
            document.getElementById('lnkTrack').href = "order-status.aspx?oid=" + orderID;
            document.getElementById('successOverlay').style.display = 'flex';
        }

        function getLocation() {
            const btn = document.getElementById('btnGPS');

            if (navigator.geolocation) {
                btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Locating...';

                navigator.geolocation.getCurrentPosition(
                    function (position) {

                        fetch('https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=' 
                            + position.coords.latitude + 
                            '&lon=' + position.coords.longitude)

                        .then(res => res.json())
                        .then(data => {
                            const addr = data.address;

                        document.getElementById('<%= txtAddress.ClientID %>').value = data.display_name;
                document.getElementById('<%= txtCity.ClientID %>').value = addr.city || addr.town || addr.village || "";
                document.getElementById('<%= txtPincode.ClientID %>').value = addr.postcode || "";

                btn.innerHTML = 'Location Captured!';
                btn.style.background = "#d4edda";
            })
                .catch(() => {
                    btn.innerHTML = "Failed to fetch address";
    });
},

function (error) {
    btn.innerHTML = "Location Permission Denied ❌";
}
        );

} else {
    btn.innerHTML = "Geolocation not supported ❌";
}
}
</script>
</asp:Content>