<%@ Page Title="My Profile | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="profile.aspx.cs" Inherits="bakery_profile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
    
    <style>
        :root { --p-pink: #ff4d6d; --p-dark: #1e293b; --p-bg: #f8fafc; }
        body { background-color: var(--p-bg); }
        
        .profile-container { padding: 40px 0; }
        .glass-card { 
            background: white; border-radius: 20px; 
            box-shadow: 0 10px 30px rgba(0,0,0,0.05); 
            border: 1px solid #f1f5f9; overflow: hidden; 
        }

        /* Sidebar Design */
        .profile-sidebar { background: #fff; text-align: center; padding: 40px 20px; height: 100%; }
        .avatar-upload { position: relative; max-width: 150px; margin: 0 auto 20px; }
        .profile-img-container {
            width: 150px; height: 150px; border-radius: 50%;
            border: 5px solid #fff; box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            overflow: hidden; cursor: pointer; position: relative;
        }
        .profile-img-container img { width: 100%; height: 100%; object-fit: cover; transition: 0.3s; }
        .profile-img-container:hover img { transform: scale(1.1); filter: brightness(70%); }
        .camera-icon {
            position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%);
            color: white; font-size: 24px; opacity: 0; transition: 0.3s; pointer-events: none;
        }
        .profile-img-container:hover .camera-icon { opacity: 1; }

        /* Stats Design */
        .stats-row { display: flex; gap: 15px; margin-top: 30px; justify-content: center; }
        .stat-card { 
            background: #f8fafc; padding: 15px; border-radius: 15px; 
            flex: 1; border: 1px solid #e2e8f0; 
        }
        .stat-card h6 { font-size: 12px; color: #64748b; margin-bottom: 5px; text-transform: uppercase; }
        .stat-card span { font-size: 20px; font-weight: 800; color: var(--p-dark); }

        /* Form Design */
        .profile-content { padding: 40px; }
        .form-group label { font-weight: 600; color: #64748b; font-size: 14px; margin-bottom: 8px; }
        .custom-input { 
            border-radius: 12px; border: 1px solid #e2e8f0; padding: 12px 15px; 
            transition: 0.3s; font-weight: 500; 
        }
        .custom-input:focus { border-color: var(--p-pink); box-shadow: 0 0 0 4px rgba(255, 77, 109, 0.1); outline: none; }
        
        .btn-update { 
            background: var(--p-pink); color: white; border: none; padding: 15px 30px; 
            border-radius: 12px; font-weight: 700; width: 100%; 
            margin-top: 20px; transition: 0.3s; 
        }
        .btn-update:hover { background: #ff3355; transform: translateY(-2px); box-shadow: 0 5px 15px rgba(255, 77, 109, 0.3); }

        /* Dark Mode Support */
        body.dark-mode { background: #0f172a; }
        .dark-mode .glass-card, .dark-mode .profile-sidebar { background: #1e293b; color: white; border-color: #334155; }
        .dark-mode .custom-input { background: #334155; border-color: #475569; color: white; }
        .dark-mode .stat-card { background: #334155; border-color: #475569; }
        .dark-mode .stat-card span { color: white; }
    </style>

    <div class="profile-container container">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2 class="fw-bold m-0">Account Settings</h2>
            <button type="button" onclick="toggleDarkMode()" class="btn btn-outline-secondary rounded-pill">
                <i class="fas fa-moon me-2"></i> Dark Mode
            </button>
        </div>

        <div class="row glass-card g-0">
            <div class="col-lg-4 border-end">
                <div class="profile-sidebar">
                    <div class="avatar-upload">
                        <div class="profile-img-container" onclick="document.getElementById('<%= fileProfile.ClientID %>').click()">
                            <img id="imgPreview" runat="server" src="/images/default-user.png" />
                            <div class="camera-icon"><i class="fas fa-camera"></i></div>
                        </div>
                        <asp:FileUpload ID="fileProfile" runat="server" Style="display:none" onchange="previewImage(this)" />
                        <p class="mt-3 text-muted small">Allowed JPG, PNG. Max 2MB</p>
                    </div>

                    <h4 class="fw-bold mb-1"><asp:Literal ID="litDisplayName" runat="server" /></h4>
                    <p class="text-muted"><asp:Literal ID="litDisplayEmail" runat="server" /></p>

                    <div class="stats-row">
                        <div class="stat-card">
                            <h6>Orders</h6>
                            <span><asp:Literal ID="litTotalOrders" runat="server" /></span>
                        </div>
                        <div class="stat-card">
                            <h6>Cart</h6>
                            <span><asp:Literal ID="litCartItems" runat="server" /></span>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-lg-8">
                <div class="profile-content">
                    <h5 class="fw-bold mb-4">Personal Information</h5>
                    
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <div class="form-group">
                                <label>Full Name</label>
                                <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control custom-input" placeholder="Enter your name" />
                            </div>
                        </div>
                        <div class="col-md-6 mb-3">
                            <div class="form-group">
                                <label>Phone Number</label>
                                <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control custom-input" placeholder="Mobile number" />
                            </div>
                        </div>
                        <div class="col-md-12 mb-3">
                            <div class="form-group">
                                <label>Email Address (Cannot be changed)</label>
                                <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control custom-input" ReadOnly="true" BackColor="#f8fafc" />
                            </div>
                        </div>
                    </div>

                    <div class="alert alert-info mt-3 rounded-3 border-0" style="background: #eff6ff; color: #1e40af;">
                        <i class="fas fa-info-circle me-2"></i> Your email is linked to your account and cannot be updated for security reasons.
                    </div>

                    <asp:Button ID="btnUpdateProfile" runat="server" Text="Save Changes" CssClass="btn-update" OnClick="btnUpdateProfile_Click"/>
                </div>
            </div>
        </div>
    </div>

    <script>
        function toggleDarkMode() {
            document.body.classList.toggle("dark-mode");
        }

        function previewImage(input) {
            if (input.files && input.files[0]) {
                var reader = new FileReader();
                reader.onload = function (e) {
                    document.getElementById('<%= imgPreview.ClientID %>').src = e.target.result;
                }
                reader.readAsDataURL(input.files[0]);
                }
            }
    </script>
</asp:Content>