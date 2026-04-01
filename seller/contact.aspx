<%@ Page Title="Business Identity" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="Contact.aspx.cs" Inherits="seller_Contact" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        /* Glassmorphism & Premium Styles (Wahi jo tumne provide ki) */
        .profile-card { background: rgba(255, 255, 255, 0.9); backdrop-filter: blur(10px); border-radius: 20px; border: 1px solid rgba(214, 51, 132, 0.1); box-shadow: 0 15px 35px rgba(0,0,0,0.05); padding: 40px; margin-bottom: 30px; }
        .section-title { font-weight: 800; color: #1e1e2d; border-left: 5px solid #d63384; padding-left: 15px; margin-bottom: 25px; text-transform: uppercase; font-size: 1.1rem; }
        .form-control-premium { border: 2px solid #f1f1f4; border-radius: 12px; padding: 12px 15px; transition: 0.3s; background: #fdfdfd; width: 100%; }
        .form-control-premium:focus { border-color: #d63384; box-shadow: 0 0 10px rgba(214, 51, 132, 0.1); background: #fff; outline: none; }
        .trust-badge { background: #fff; border: 2px dashed #ddd; padding: 20px; border-radius: 15px; text-align: center; flex: 1; min-width: 180px; transition: 0.3s; cursor: pointer; }
        .trust-badge:hover { border-color: #28a745; background: #f0fff4; }
        .save-btn { background: linear-gradient(45deg, #1e1e2d, #2c3e50); color: white; border: none; padding: 15px 45px; border-radius: 50px; font-weight: 700; transition: 0.3s; box-shadow: 0 5px 15px rgba(0,0,0,0.2); cursor: pointer; }
        .save-btn:hover { transform: translateY(-3px); box-shadow: 0 8px 25px rgba(0,0,0,0.3); }
        /* Purani CSS mein ye properties update/add karein */
    .trust-badge {
        cursor: pointer; /* Isse hand icon banega */
        user-select: none; /* Text select nahi hoga click par */
        transition: all 0.2s ease-in-out;
    }

    /* Checkbox ko hide ya stylish karne ke liye (Optional) */
    .trust-badge input[type="checkbox"] {
        transform: scale(1.3);
        cursor: pointer;
    }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="profile-card">
        <div class="section-title">Company Identity</div>
        <div class="row mb-3">
            <div class="col-md-6">
                <label class="small font-weight-bold">Registered Shop Name</label>
                <asp:TextBox ID="txtShopName" runat="server" CssClass="form-control-premium"></asp:TextBox>
            </div>
            <div class="col-md-6">
                <label class="small font-weight-bold">Business Tagline</label>
                <asp:TextBox ID="txtTagline" runat="server" CssClass="form-control-premium" placeholder="e.g. Pure Taste, Pure Joy"></asp:TextBox>
            </div>
        </div>

        <div class="row mb-4">
            <div class="col-md-4">
                <label class="small font-weight-bold">GST Number</label>
                <asp:TextBox ID="txtGST" runat="server" CssClass="form-control-premium"></asp:TextBox>
            </div>
            <div class="col-md-4">
                <label class="small font-weight-bold">FSSAI License No.</label>
                <asp:TextBox ID="txtFSSAI" runat="server" CssClass="form-control-premium"></asp:TextBox>
            </div>
            <div class="col-md-4">
                <label class="small font-weight-bold">Years of Experience</label>
                <asp:TextBox ID="txtExperience" runat="server" CssClass="form-control-premium"></asp:TextBox>
            </div>
        </div>

        <div class="section-title">About Our Business</div>
        <div class="mb-4">
            <asp:TextBox ID="txtDesc" runat="server" TextMode="MultiLine" Rows="4" CssClass="form-control-premium" placeholder="Tell customers about your bakery's history..."></asp:TextBox>
        </div>

        <div class="section-title">Specialities & Services</div>
        <div class="row mb-4">
            <div class="col-md-3 p-2">
                <div class="trust-badge">
                    <i class="fas fa-truck text-info mb-2"></i><br />
                    <small class="font-weight-bold">Free Delivery</small><br />
                    <asp:CheckBox ID="chkDelivery" runat="server" />
                </div>
            </div>
            <div class="col-md-3 p-2">
                <div class="trust-badge">
                    <i class="fas fa-leaf text-success mb-2"></i><br />
                    <small class="font-weight-bold">100% Eggless</small><br />
                    <asp:CheckBox ID="chkEggless" runat="server" />
                </div>
            </div>
            <div class="col-md-3 p-2">
                <div class="trust-badge">
                    <i class="fas fa-clock text-warning mb-2"></i><br />
                    <small class="font-weight-bold">Midnight Delivery</small><br />
                    <asp:CheckBox ID="chkMidnight" runat="server" />
                </div>
            </div>
            <div class="col-md-3 p-2">
                <div class="trust-badge">
                    <i class="fas fa-birthday-cake text-danger mb-2"></i><br />
                    <small class="font-weight-bold">Custom Cakes</small><br />
                    <asp:CheckBox ID="chkCustom" runat="server" />
                </div>
            </div>
        </div>

        <div class="section-title">Social Presence</div>
        <div class="row mb-4">
            <div class="col-md-6">
                <label class="small font-weight-bold"><i class="fab fa-instagram mr-1"></i>Instagram Handle</label>
                <asp:TextBox ID="txtInsta" runat="server" CssClass="form-control-premium" placeholder="@archi_bakery"></asp:TextBox>
            </div>
            <div class="col-md-6">
                <label class="small font-weight-bold"><i class="fab fa-whatsapp mr-1"></i>WhatsApp Number</label>
                <asp:TextBox ID="txtWhatsapp" runat="server" CssClass="form-control-premium"></asp:TextBox>
            </div>
        </div>

        <div class="text-center mt-5">
            <asp:Button ID="btnSave" runat="server" Text="Update Business Identity" CssClass="save-btn" OnClick="btnSave_Click" />
        </div>
    </div>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    $(document).ready(function () {
        // Pure badge card par click karne par checkbox toggle hoga
        $('.trust-badge').on('click', function (e) {
            // Checkbox ko dhoondo badge ke andar
            var checkbox = $(this).find('input[type="checkbox"]');

            // Agar seedha checkbox par click nahi kiya hai, toh toggle karo
            if (!$(e.target).is('input[type="checkbox"]')) {
                checkbox.prop('checked', !checkbox.prop('checked'));
            }

            // Visual feedback: Jab select ho jaye toh border green rahega
            updateBadgeStyle();
        });

        // Load hone par bhi style update karein
        updateBadgeStyle();

        function updateBadgeStyle() {
            $('.trust-badge').each(function () {
                var isChecked = $(this).find('input[type="checkbox"]').is(':checked');
                if (isChecked) {
                    $(this).css({
                        'border-color': '#28a745',
                        'background': '#f0fff4',
                        'box-shadow': '0 5px 15px rgba(40, 167, 69, 0.1)'
                    });
                } else {
                    $(this).css({
                        'border-color': '#ddd',
                        'background': '#fff',
                        'box-shadow': 'none'
                    });
                }
            });
        }
    });
</script>
</asp:Content>