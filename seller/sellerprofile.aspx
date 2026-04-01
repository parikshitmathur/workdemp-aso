<%@ Page Language="C#" AutoEventWireup="true" CodeFile="SellerProfile.aspx.cs" Inherits="seller_SellerProfile" %>

<!DOCTYPE html>
<html>
<head id="Head1" runat="server">
    <title>Setup Store | BakeLab</title>
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" />
    <style>
        body { background: #f4f7fe; font-family: 'Segoe UI', sans-serif; }
        .spx-card { border-radius: 20px; background: #fff; box-shadow: 0 10px 30px rgba(0,0,0,0.05); }
        .wizard-step { display: none; padding: 35px; }
        .active-step { display: block; }
        .spx-input { border-radius: 10px; padding: 10px; border: 2px solid #eee; height: auto; }
        .spx-label { font-weight: 700; font-size: 13px; text-transform: uppercase; color: #555; display: block; margin-bottom: 5px; }
        .step-indicator { flex: 1; text-align: center; padding: 12px; border-bottom: 3px solid #eee; font-weight: 700; color: #999; }
        .step-indicator.active { border-color: #007bff; color: #007bff; }
        .gps-btn { background: #f0f7ff; color: #007bff; border: 1px solid #d0e6ff; padding: 10px 15px; border-radius: 10px; font-weight: 700; cursor: pointer; }
    </style>
</head>

<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

        <div class="container py-5">
            <div class="row justify-content-center">
                <div class="col-lg-9">
                    <div class="spx-card">
                        <div class="p-4 border-bottom d-flex justify-content-between align-items-center">
                            <div>
                                <h4 class="font-weight-bold m-0">Setup Store ✨</h4>
                                <asp:Label ID="lblCategoryNote" runat="server" CssClass="text-primary small font-weight-bold"></asp:Label>
                            </div>
                            <span class="badge badge-dark p-2 px-3">ID: <asp:Label ID="lblSellerCode" runat="server"></asp:Label></span>
                        </div>

                        <div class="d-flex bg-light">
                            <div class="step-indicator active" id="indicator1">Identity</div>
                            <div class="step-indicator" id="indicator2">Address</div>
                            <div class="step-indicator" id="indicator3">Documents</div>
                            <div class="step-indicator" id="indicator4">Bank</div>
                        </div>

                        <asp:UpdatePanel ID="upProfile" runat="server">
                            <ContentTemplate>
                                <asp:HiddenField ID="hfStep" runat="server" Value="1" ClientIDMode="Static" />

                                <div id="step1" class="wizard-step active-step">
                                    <h5 class="font-weight-bold mb-3">Shop Identity</h5>
                                    <label class="spx-label">Shop Name</label>
                                    <asp:TextBox ID="txtShopName" runat="server" CssClass="form-control spx-input"></asp:TextBox>

                                    <label class="spx-label mt-3">Tagline</label>
                                    <asp:TextBox ID="txtTagline" runat="server" CssClass="form-control spx-input"></asp:TextBox>

                                    <div class="mt-3 p-3 bg-light rounded border">
                                        <asp:CheckBox ID="chkSelfDelivery" runat="server" /> <b>Self Delivery Available</b> (मैं खुद डिलीवरी कर सकता हूँ)
                                        <br />
                                        <asp:CheckBox ID="chkPrivacy" runat="server" /> Accept Terms & Privacy
                                    </div>

                                    <label class="spx-label mt-3">Logo / Profile Image</label>
                                    <asp:FileUpload ID="fuProfile" runat="server" />
                                </div>

                                <div id="step2" class="wizard-step">
                                    <h5 class="font-weight-bold mb-3">Address & GPS</h5>
                                    <button type="button" class="gps-btn mb-3" onclick="getLocation()">Detect Location</button>

                                    <asp:HiddenField ID="hfLat" runat="server" />
                                    <asp:HiddenField ID="hfLong" runat="server" />

                                    <label class="spx-label">Full Address</label>
                                    <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control spx-input"></asp:TextBox>

                                    <div class="row mt-3">
                                        <div class="col-md-6">
                                            <label class="spx-label">City</label>
                                            <asp:TextBox ID="txtCity" runat="server" CssClass="form-control spx-input"></asp:TextBox>
                                        </div>
                                        <div class="col-md-6">
                                            <label class="spx-label">Pincode</label>
                                            <asp:TextBox ID="txtPincode" runat="server" CssClass="form-control spx-input"></asp:TextBox>
                                        </div>
                                    </div>
                                </div>

                                <div id="step3" class="wizard-step">
                                    <h5 class="font-weight-bold mb-3">Documents</h5>
                                    <label class="spx-label">PAN Number <asp:Label ID="lblReqPAN" runat="server" Text="*" Visible="false" CssClass="text-danger"></asp:Label></label>
                                    <asp:TextBox ID="txtPAN" runat="server" CssClass="form-control spx-input"></asp:TextBox>

                                    <label class="spx-label mt-3">GST Number <asp:Label ID="lblReqGST" runat="server" Text="*" Visible="false" CssClass="text-danger"></asp:Label></label>
                                    <asp:TextBox ID="txtGST" runat="server" CssClass="form-control spx-input"></asp:TextBox>
                                    
                                    <label class="spx-label mt-3">Address Proof Image</label>
                                    <asp:FileUpload ID="fuAddressProof" runat="server" />
                                </div>

                                <div id="step4" class="wizard-step">
                                    <h5 class="font-weight-bold mb-3">Bank Details</h5>
                                    
                                    <label class="spx-label">Account Holder Name</label>
                                    <asp:TextBox ID="txtHolderName" runat="server" CssClass="form-control spx-input"></asp:TextBox>

                                    <div class="row mt-3">
                                        <div class="col-md-6">
                                            <label class="spx-label">Account Number <asp:Label ID="lblReqBank" runat="server" Text="*" Visible="false" CssClass="text-danger"></asp:Label></label>
                                            <asp:TextBox ID="txtBank" runat="server" CssClass="form-control spx-input"></asp:TextBox>
                                        </div>
                                        <div class="col-md-6">
                                            <label class="spx-label">IFSC Code <asp:Label ID="lblReqIFSC" runat="server" Text="*" Visible="false" CssClass="text-danger"></asp:Label></label>
                                            <asp:TextBox ID="txtIFSC" runat="server" CssClass="form-control spx-input"></asp:TextBox>
                                        </div>
                                    </div>

                                    <label class="spx-label mt-3">Bank Name & Branch</label>
                                    <asp:TextBox ID="txtBankName" runat="server" CssClass="form-control spx-input"></asp:TextBox>
                                </div>

                                <div class="p-4 border-top">
                                    <div class="d-flex justify-content-between">
                                        <button type="button" id="btnPrev" class="btn btn-secondary px-4 d-none" onclick="changeStep(-1)">Back</button>
                                        <div>
                                            <button type="button" id="btnNext" class="btn btn-primary px-5" onclick="changeStep(1)">Next</button>
                                            <asp:Button ID="btnSave" runat="server" Text="Finish Setup 🚀" CssClass="btn btn-success px-5 d-none" OnClick="btnSave_Click" />
                                        </div>
                                    </div>
                                    <div class="text-center mt-3">
                                        <asp:Label ID="lblMsg" runat="server" Font-Bold="true"></asp:Label>
                                    </div>
                                </div>
                            </ContentTemplate>
                            <Triggers>
                                <asp:PostBackTrigger ControlID="btnSave" />
                            </Triggers>
                        </asp:UpdatePanel>
                    </div>
                </div>
            </div>
        </div>
    </form>

    <script>
        function pageLoad() { updateUI(); }
        function getCurrentStep() { return parseInt(document.getElementById("hfStep").value); }
        function setCurrentStep(val) { document.getElementById("hfStep").value = val; }

        function changeStep(n) {
            let step = getCurrentStep();
            document.getElementById("step" + step).classList.remove("active-step");
            document.getElementById("indicator" + step).classList.remove("active");
            step += n;
            if (step < 1) step = 1;
            if (step > 4) step = 4;
            setCurrentStep(step);
            document.getElementById("step" + step).classList.add("active-step");
            document.getElementById("indicator" + step).classList.add("active");
            updateUI();
            window.scrollTo(0, 0);
        }

        function updateUI() {
            let step = getCurrentStep();
            let btnPrev = document.getElementById("btnPrev");
            let btnNext = document.getElementById("btnNext");
            let btnSave = document.getElementById("<%=btnSave.ClientID%>");

            btnPrev.classList.toggle("d-none", step === 1);
            if (step === 4) {
                btnNext.classList.add("d-none");
                btnSave.classList.remove("d-none");
            } else {
                btnNext.classList.remove("d-none");
                btnSave.classList.add("d-none");
            }
        }

        function getLocation() {
            if (!navigator.geolocation) { alert("GPS not supported"); return; }
            navigator.geolocation.getCurrentPosition(function (pos) {
                document.getElementById("<%=hfLat.ClientID%>").value = pos.coords.latitude;
                document.getElementById("<%=hfLong.ClientID%>").value = pos.coords.longitude;
                alert("📍 Location captured!");
            });
        }
    </script>
</body>
</html>