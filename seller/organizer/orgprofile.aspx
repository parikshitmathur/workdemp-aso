<%@ Page Title="My Profile | BakeLab" Language="C#" MasterPageFile="~/seller/organizer/organizer.master" AutoEventWireup="true" CodeFile="orgprofile.aspx.cs" Inherits="seller_organizer_orgprofile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        :root { --royal: #1a237e; --p-red: #ff4d6d; --insta-blue: #0095f6; }
        .profile-card { background: #fff; border-radius: 25px; box-shadow: 0 10px 30px rgba(0,0,0,0.05); overflow: hidden; }
        .profile-header { background: linear-gradient(135deg, var(--royal), #3949ab); padding: 40px; text-align: center; color: white; }
        
        /* Blue Tick Animation */
        .verify-tick { color: #fff; background: var(--insta-blue); border-radius: 50%; padding: 2px; font-size: 0.6em; vertical-align: middle; margin-left: 5px; border: 2px solid #fff; }

        .avatar-upload { position: relative; max-width: 120px; margin: -60px auto 20px; }
        .avatar-preview { width: 120px; height: 120px; border-radius: 30px; border: 5px solid #fff; box-shadow: 0 10px 25px rgba(0,0,0,0.1); object-fit: cover; background: #eee; }
        
        .form-section { padding: 30px 40px; }
        .section-title { font-size: 14px; font-weight: 800; color: var(--royal); text-transform: uppercase; letter-spacing: 1px; margin-bottom: 25px; border-left: 4px solid var(--p-red); padding-left: 15px; }
        
        .form-control { border-radius: 12px; padding: 12px 15px; border: 1.5px solid #eee; height: auto; font-size: 14px; transition: 0.3s; }
        .form-control:focus { border-color: var(--royal); box-shadow: 0 5px 15px rgba(26,35,126,0.05); }
        
        .btn-update { background: var(--royal); color: white; border-radius: 50px; padding: 12px 30px; font-weight: 700; border: none; transition: 0.3s; }
        .btn-update:hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(26,35,126,0.2); }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="profile-card">
            <div class="profile-header">
                <h3 class="font-weight-bold mb-0">
                    <asp:Label ID="lblHeaderName" runat="server" Text="My Profile"></asp:Label>
                    <asp:PlaceHolder ID="phBlueTick" runat="server" Visible="false">
                        <i class="fas fa-check verify-tick" title="Verified Organizer"></i>
                    </asp:PlaceHolder>
                </h3>
                <p class="opacity-75 small">Update your agency and contact information</p>
            </div>

            <div class="avatar-upload">
                <asp:Image ID="imgPrev" runat="server" ImageUrl="~/assets/img/default-user.png" CssClass="avatar-preview" ClientIDMode="Static" />
                <div class="mt-2 text-center">
                    <label for="fuProfile" style="cursor:pointer;" class="badge badge-primary p-2"><i class="fas fa-camera mr-1"></i> Change</label>
                    <asp:FileUpload ID="fuProfile" runat="server" style="display:none;" onchange="previewImage(this)" ClientIDMode="Static" />
                </div>
            </div>

            <div class="form-section">
                <asp:Label ID="lblMsg" runat="server" CssClass="d-block text-center font-weight-bold mb-4"></asp:Label>

                <div class="row">
                    <div class="col-lg-6 pr-lg-5 border-right">
                        <div class="section-title">Personal Details</div>
                        <div class="form-group">
                            <label class="small font-weight-bold">Full Name</label>
                            <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control"></asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label class="small font-weight-bold">Email Address (Login ID)</label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" ReadOnly="true" BackColor="#f8f9fa"></asp:TextBox>
                        </div>
                        <div class="form-group">
                            <label class="small font-weight-bold">Phone Number</label>
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control"></asp:TextBox>
                        </div>
                    </div>

                    <div class="col-lg-6 pl-lg-5">
                        <div class="section-title">Agency Details</div>
                        <div class="form-group">
                            <label class="small font-weight-bold">Agency Name</label>
                            <asp:TextBox ID="txtAgencyName" runat="server" CssClass="form-control"></asp:TextBox>
                        </div>
                        <div class="row">
                            <div class="col-6 form-group">
                                <label class="small font-weight-bold">Experience (Yrs)</label>
                                <asp:TextBox ID="txtExp" runat="server" CssClass="form-control" TextMode="Number"></asp:TextBox>
                            </div>
                            <div class="col-6 form-group">
                                <label class="small font-weight-bold">Base City</label>
                                <asp:TextBox ID="txtCity" runat="server" CssClass="form-control"></asp:TextBox>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="small font-weight-bold">Office Address</label>
                            <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2"></asp:TextBox>
                        </div>
                    </div>
                </div>

                <hr class="my-4" />
                <div class="text-center">
                    <asp:Button ID="btnUpdate" runat="server" Text="Save Changes 💾" CssClass="btn-update" OnClick="btnUpdate_Click" />
                </div>
            </div>
        </div>
    </div>

    <script>
        function previewImage(input) {
            if (input.files && input.files[0]) {
                var reader = new FileReader();
                reader.onload = function (e) {
                    document.getElementById('imgPrev').src = e.target.result;
                }
                reader.readAsDataURL(input.files[0]);
            }
        }
    </script>
</asp:Content>