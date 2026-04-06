<%@ Page Language="C#" AutoEventWireup="true" CodeFile="organizerfrom.aspx.cs" Inherits="bakery_organizerfrom" %>

<!DOCTYPE html>
<html>
<head id="Head1" runat="server">
    <title>Organizer Registration | BakeLab</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet" />
    <style>
        :root { --royal: #1a237e; --p-red: #ff4d6d; }
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: #fdfdfd; }
        .reg-card { max-width: 600px; margin: 40px auto; background: #fff; border-radius: 25px; box-shadow: 0 15px 50px rgba(0,0,0,0.1); overflow: hidden; }
        .step-header { background: linear-gradient(135deg, var(--royal), #3949ab); color: white; padding: 35px; text-align: center; }
        .form-section { padding: 30px; }
        .form-control { border-radius: 12px; padding: 10px 15px; border: 1.5px solid #eee; height: auto; }
        .btn-royal { background: var(--royal); color: white; border-radius: 50px; padding: 12px; font-weight: 700; border: none; width: 100%; transition: 0.3s; cursor:pointer; }
        .btn-royal:hover { transform: translateY(-2px); box-shadow: 0 5px 15px rgba(26, 35, 126, 0.3); }
        .otp-input { letter-spacing: 15px; font-size: 28px; text-align: center; font-weight: 800; color: var(--royal); border: 2px solid var(--royal) !important; }
        .val-error { font-size: 11px; color: red; font-weight: 600; margin-top: 2px; display: block; }

        /* ============================================================
           SPINNERS (ARROWS) HATANE KE LIYE CSS
        ============================================================ */
        /* Chrome, Safari, Edge, Opera */
        input::-webkit-outer-spin-button,
        input::-webkit-inner-spin-button {
            -webkit-appearance: none;
            margin: 0;
        }
        /* Firefox */
        input[type=number] {
            -moz-appearance: textfield;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container">
            <div class="reg-card">
                <div class="step-header">
                    <h2 class="font-weight-bold">Organizer Join 🚀</h2>
                    <p class="opacity-75 mb-0" id="stepTitle">BakeLab Event Community</p>
                </div>

                <div class="px-4 pt-3 text-center">
                    <asp:Label ID="lblMsg" runat="server" Font-Bold="true" ForeColor="Red" Font-Size="Small"></asp:Label>
                </div> 

                <asp:Panel ID="pnlStep1" runat="server" CssClass="form-section">
                    <h5 class="font-weight-bold mb-4">Step 1: Create Profile</h5>
                    <div class="form-group">
                        <label class="small font-weight-bold">Full Name</label>
                        <asp:TextBox ID="OrgFullName" runat="server" CssClass="form-control" placeholder="Your Name "></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfv1" runat="server" ControlToValidate="OrgFullName" ErrorMessage="Naam toh likho bhai!" CssClass="val-error" Display="Dynamic" ValidationGroup="vg1"></asp:RequiredFieldValidator>
                    </div>

                    <div class="form-group">
                        <label class="small font-weight-bold">Email Address</label>
                        <asp:TextBox ID="OrgEmail" runat="server" CssClass="form-control" placeholder="name@example.com"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfv2" runat="server" ControlToValidate="OrgEmail" ErrorMessage="Email required!" CssClass="val-error" Display="Dynamic" ValidationGroup="vg1"></asp:RequiredFieldValidator>
                        <asp:RegularExpressionValidator ID="rev1" runat="server" ControlToValidate="OrgEmail" ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*" ErrorMessage="Sahi email format daalo!" CssClass="val-error" Display="Dynamic" ValidationGroup="vg1"></asp:RegularExpressionValidator>
                    </div>

                    <div class="row">
                      <div class="col-md-6 form-group">
    <label class="small font-weight-bold">Phone (10 Digits)</label>
    
    <asp:TextBox ID="OrgPhone" runat="server" CssClass="form-control" 
        placeholder="96....." MaxLength="10" 
        onkeypress="return event.charCode >= 48 && event.charCode <= 57" 
        onpaste="return false;">
    </asp:TextBox>
    
    <asp:RequiredFieldValidator ID="rfv3" runat="server" ControlToValidate="OrgPhone" 
        ErrorMessage="Phone required!" CssClass="val-error" 
        Display="Dynamic" ValidationGroup="vg1">
    </asp:RequiredFieldValidator>
    
    <asp:RegularExpressionValidator ID="rev2" runat="server" ControlToValidate="OrgPhone" 
        ValidationExpression="^[0-9]{10}$" ErrorMessage="Exactly 10 digits chahiye!" 
        CssClass="val-error" Display="Dynamic" ValidationGroup="vg1">
    </asp:RegularExpressionValidator>
</div>
                        <div class="col-md-6 form-group">
                            <label class="small font-weight-bold">Password</label>
                            <asp:TextBox ID="OrgPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="••••••"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfv4" runat="server" ControlToValidate="OrgPassword" ErrorMessage="Password toh set karo!" CssClass="val-error" Display="Dynamic" ValidationGroup="vg1"></asp:RequiredFieldValidator>
                        </div>
                    </div>
                    <asp:Button ID="btnReg" runat="server" Text="Get OTP 📩" CssClass="btn-royal mt-2" OnClick="btnReg_Click" ValidationGroup="vg1" />
                    
                    <div class="text-center mt-4">
                        <a href="orglogin.aspx" class="small font-weight-bold text-muted"><i class="fas fa-arrow-left mr-1"></i> Back to Seller Portal / Login</a>
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlOTP" runat="server" CssClass="form-section" Visible="false">
                    <h5 class="font-weight-bold text-center mb-3">Verify Your Email</h5>
                    <div class="form-group text-center">
                        <asp:TextBox ID="txtOTP" runat="server" CssClass="form-control otp-input mx-auto" MaxLength="6" placeholder="000000" Width="220px" TextMode="Number"></asp:TextBox>
                    </div>
                    <asp:Button ID="btnVerify" runat="server" Text="Verify & Continue ✅" CssClass="btn-royal mt-3" OnClick="btnVerify_Click" />
                </asp:Panel>

                <asp:Panel ID="pnlAgency" runat="server" CssClass="form-section" Visible="false">
                    <h5 class="font-weight-bold mb-4">Step 2: Agency Profile</h5>
                    <div class="form-group">
                        <label class="small font-weight-bold">Agency / Brand Name</label>
                        <asp:TextBox ID="OrgAgencyName" runat="server" CssClass="form-control" placeholder="Royal Events"></asp:TextBox>
                        <asp:RequiredFieldValidator ID="rfv5" runat="server" ControlToValidate="OrgAgencyName" ErrorMessage="Agency name?" CssClass="val-error" Display="Dynamic" ValidationGroup="vg2"></asp:RequiredFieldValidator>
                    </div>
                    <div class="row">
                        <div class="col-md-6 form-group">
                            <label class="small font-weight-bold">Exp (Years)</label>
                            <asp:TextBox ID="OrgExperience" runat="server" CssClass="form-control" TextMode="Number" placeholder="0"></asp:TextBox>
                        </div>
                        <div class="col-md-6 form-group">
                            <label class="small font-weight-bold">Service City</label>
                            <asp:TextBox ID="OrgCity" runat="server" CssClass="form-control" placeholder="Bhilwara"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfv6" runat="server" ControlToValidate="OrgCity" ErrorMessage="City?" CssClass="val-error" Display="Dynamic" ValidationGroup="vg2"></asp:RequiredFieldValidator>
                        </div>
                    </div>
                    <div class="form-group">
                        <label class="small font-weight-bold">Office Address</label>
                        <asp:TextBox ID="OrgOfficeAddress" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2"></asp:TextBox>
                    </div>
                    <asp:Button ID="btnToDocs" runat="server" Text="Next: Documents ➡️" CssClass="btn-royal mt-2" OnClick="btnToDocs_Click" ValidationGroup="vg2" />
                </asp:Panel>

                <asp:Panel ID="pnlDocs" runat="server" CssClass="form-section" Visible="false">
                    <h5 class="font-weight-bold mb-4">Step 3: Verification</h5>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="small font-weight-bold">Aadhar Front</label>
                            <asp:FileUpload ID="fuAadharFront" runat="server" CssClass="form-control-file border p-2" />
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="small font-weight-bold">Aadhar Back</label>
                            <asp:FileUpload ID="fuAadharBack" runat="server" CssClass="form-control-file border p-2" />
                        </div>
                    </div>
                    <div class="form-group mt-2">
                        <label class="small font-weight-bold">Profile / Logo</label>
                        <asp:FileUpload ID="fuProfile" runat="server" CssClass="form-control-file border p-2" />
                    </div>
                    <div class="my-3">
                        <asp:CheckBox ID="chkAgree" runat="server" Text="&nbsp;I accept all Terms & Conditions." CssClass="small font-weight-bold" />
                    </div>
                    <asp:Button ID="btnFinalSubmit" runat="server" Text="Finish Registration 🚀" CssClass="btn-royal" OnClick="btnFinalSubmit_Click" />
                </asp:Panel>
            </div>
        </div>
    </form>
    
    <script>
        function setupNumericOnly(elementId) {
            var el = document.getElementById(elementId);
            if (el) {
                el.addEventListener('keydown', function (e) {
                    if ([46, 8, 9, 27, 13].indexOf(e.keyCode) !== -1 ||
                        (e.keyCode === 65 && (e.ctrlKey === true || e.metaKey === true)) ||
                        (e.keyCode >= 35 && e.keyCode <= 40)) {
                        return;
                    }
                    if ((e.shiftKey || (e.keyCode < 48 || e.keyCode > 57)) && (e.keyCode < 96 || e.keyCode > 105)) {
                        e.preventDefault();
                    }
                });
            }
        }
        window.onload = function () {
            setupNumericOnly('<%= OrgPhone.ClientID %>');
            setupNumericOnly('<%= txtOTP.ClientID %>');
            setupNumericOnly('<%= OrgExperience.ClientID %>');
        }
    </script>
</body>
</html>