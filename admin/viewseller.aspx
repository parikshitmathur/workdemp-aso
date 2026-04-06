<%@ Page Title="Seller Intelligence | BakeLab Admin" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="viewseller.aspx.cs" Inherits="admin_viewseller" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root { --p-blue: #3b82f6; --p-dark: #0f172a; --p-emerald: #10b981; --bg-main: #f1f5f9; }
        body { background-color: var(--bg-main); font-family: 'Plus Jakarta Sans', sans-serif; color: #334155; }

        /* Floating Profile Hero */
        .profile-hero { 
            background: linear-gradient(135deg, #0f172a 0%, #3b82f6 100%); 
            border-radius: 24px; padding: 45px 40px; margin-bottom: -50px;
            box-shadow: 0 20px 40px -10px rgba(59, 130, 246, 0.3); position: relative; z-index: 1;
        }
        .img-profile-main { 
            width: 120px; height: 120px; object-fit: cover; 
            border: 5px solid rgba(255,255,255,0.2); border-radius: 30px;
            background: #fff; transition: 0.4s ease; box-shadow: 0 10px 20px rgba(0,0,0,0.2);
        }
        .img-profile-main:hover { transform: scale(1.05) rotate(-2deg); }

        .hero-title { font-size: 2rem; font-weight: 800; color: white; letter-spacing: -0.5px; margin: 0; display: flex; align-items: center; }
        .verified-tick { color: #38bdf8; font-size: 1.4rem; margin-left: 10px; filter: drop-shadow(0 0 5px rgba(56,189,248,0.5)); }

        .hero-badge { background: rgba(255,255,255,0.15); backdrop-filter: blur(5px); color: white; padding: 8px 15px; border-radius: 50px; font-weight: 700; font-size: 0.85rem; border: 1px solid rgba(255,255,255,0.2); display: inline-flex; align-items: center; gap: 8px; }

        /* Status Badge in Hero */
        .status-hero-badge { padding: 10px 20px; border-radius: 12px; font-weight: 800; font-size: 0.8rem; letter-spacing: 1px; text-transform: uppercase; box-shadow: 0 10px 20px rgba(0,0,0,0.1); }
        .badge-approved { background: #10b981; color: #ffffff; }
        .badge-pending { background: #f59e0b; color: #ffffff; }

        /* Main Content Card */
        .content-card { 
            border: none; border-radius: 24px; background: #ffffff; 
            padding: 80px 40px 40px 40px; box-shadow: 0 10px 30px rgba(0,0,0,0.03); 
            position: relative; z-index: 5; margin-top: 20px;
        }

        .section-title { font-weight: 800; color: var(--p-dark); font-size: 0.9rem; text-transform: uppercase; letter-spacing: 1.5px; display: flex; align-items: center; gap: 12px; margin-bottom: 25px; margin-top: 30px; }
        .section-title i { padding: 10px; background: #f1f5f9; color: var(--p-blue); border-radius: 10px; font-size: 1rem; }
        .section-title:first-child { margin-top: 0; }

        /* Data Grids */
        .grid-box { background: #f8fafc; border-radius: 16px; padding: 20px; margin-bottom: 20px; border: 1px solid #e2e8f0; transition: all 0.3s; }
        .grid-box:hover { border-color: var(--p-blue); box-shadow: 0 8px 20px rgba(59, 130, 246, 0.08); transform: translateY(-3px); background: #ffffff; }
        .label-caps { font-size: 0.7rem; color: #64748b; font-weight: 800; text-transform: uppercase; margin-bottom: 6px; letter-spacing: 0.5px; }
        .value-text { font-size: 1rem; color: var(--p-dark); font-weight: 700; word-break: break-word; }

        /* Document Proof Container */
        .proof-container { background: #f8fafc; border: 2px dashed #cbd5e1; border-radius: 20px; padding: 10px; text-align: center; max-width: 100%; transition: 0.3s; }
        .proof-container:hover { border-color: var(--p-blue); background: #f0f9ff; }
        .img-doc { width: 100%; max-height: 200px; object-fit: contain; border-radius: 12px; }

        /* Bottom Action Bar */
        .action-bar { background: #f8fafc; border-radius: 20px; padding: 25px 30px; border: 1px solid #e2e8f0; margin-top: 40px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 20px; }
        
        .btn-action { padding: 12px 24px; border-radius: 14px; font-weight: 800; font-size: 0.9rem; transition: 0.3s; border: none; letter-spacing: 0.5px; }
        .btn-approve-action { background: var(--p-emerald); color: white; box-shadow: 0 8px 20px rgba(16, 185, 129, 0.2); }
        .btn-approve-action:hover { background: #059669; transform: translateY(-3px); box-shadow: 0 12px 25px rgba(16, 185, 129, 0.3); color: white; }
        
        .btn-reject-action { background: white; color: #ef4444; border: 2px solid #fee2e2; }
        .btn-reject-action:hover { background: #ef4444; color: white; border-color: #ef4444; transform: translateY(-3px); box-shadow: 0 10px 20px rgba(239, 68, 68, 0.2); }

        @media (max-width: 768px) {
            .profile-hero { text-align: center; padding: 30px 20px; margin-bottom: -40px; flex-direction: column; gap: 20px; }
            .hero-title { justify-content: center; font-size: 1.5rem; }
            .img-profile-main { margin: 0 auto; }
            .content-card { padding: 70px 20px 30px 20px; }
            .border-right { border-right: none !important; border-bottom: 2px solid #f1f5f9; padding-bottom: 20px; margin-bottom: 20px; }
            .action-bar { flex-direction: column; text-align: center; }
            .btn-action { width: 100%; margin-bottom: 10px; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid py-4" style="max-width: 1400px;">
        
        <a href="sellerdetails.aspx" class="btn btn-light rounded-pill font-weight-bold shadow-sm mb-4" style="color: var(--p-dark);">
            <i class="fas fa-arrow-left mr-2"></i>Back to List
        </a>

        <div class="profile-hero d-md-flex align-items-center justify-content-between">
            <div class="d-md-flex align-items-center gap-4 text-center text-md-left">
                <asp:Image ID="imgProfile" runat="server" CssClass="img-profile-main" ImageUrl="~/uploads/profile/default.png" />
                <div class="mt-3 mt-md-0 ml-md-4">
                    <h1 class="hero-title">
                        <asp:Label ID="lblFullName" runat="server" Text="Seller Name"></asp:Label>
                        <asp:Label ID="lblBlueTick" runat="server" CssClass="verified-tick" Visible="false"><i class="fa-solid fa-circle-check"></i></asp:Label>
                    </h1>
                    <div class="mt-3">
                        <span class="hero-badge mr-2"><i class="fa-solid fa-id-badge text-info"></i> <asp:Label ID="lblSellerCode" runat="server"></asp:Label></span>
                        <span class="hero-badge"><i class="fa-solid fa-store text-warning"></i> <asp:Label ID="lblCategory" runat="server"></asp:Label></span>
                    </div>
                </div>
            </div>
            <div class="mt-4 mt-md-0 text-center">
                <asp:Label ID="lblApprovalStatus" runat="server" CssClass="status-hero-badge"></asp:Label>
            </div>
        </div>

        <div class="card content-card">
            <div class="row">
                
                <div class="col-lg-4 border-right pr-lg-4">
                    <h5 class="section-title"><i class="fa-solid fa-fingerprint"></i> Account Identity</h5>
                    <div class="grid-box"><div class="label-caps">Email Address</div><div class="value-text"><asp:Label ID="lblEmail" runat="server"></asp:Label></div></div>
                    <div class="grid-box"><div class="label-caps">Mobile Number</div><div class="value-text"><asp:Label ID="lblPhone" runat="server"></asp:Label></div></div>
                    <div class="grid-box"><div class="label-caps">Delivery Mode</div><div class="value-text"><asp:Label ID="lblSelfDelivery" runat="server"></asp:Label></div></div>
                    <div class="grid-box" style="background:#eff6ff; border-color:#bfdbfe;"><div class="label-caps text-primary">Joined On</div><div class="value-text text-primary"><asp:Label ID="lblJoinedDate" runat="server"></asp:Label></div></div>
                </div>

                <div class="col-lg-8 pl-lg-4">
                    <h5 class="section-title"><i class="fa-solid fa-map-location-dot"></i> Business Location</h5>
                    <div class="row">
                        <div class="col-md-6"><div class="grid-box"><div class="label-caps">Trade Name / Shop</div><div class="value-text text-primary"><asp:Label ID="lblShopName" runat="server"></asp:Label></div></div></div>
                        <div class="col-md-6"><div class="grid-box"><div class="label-caps">City & State</div><div class="value-text"><asp:Label ID="lblCityState" runat="server"></asp:Label></div></div></div>
                        <div class="col-12"><div class="grid-box"><div class="label-caps">Complete Address</div><div class="value-text"><asp:Label ID="lblAddress" runat="server"></asp:Label></div></div></div>
                    </div>

                    <div class="row mt-2">
                        <div class="col-md-7">
                            <h5 class="section-title"><i class="fa-solid fa-building-columns"></i> Tax & Banking</h5>
                            <div class="row">
                                <div class="col-6"><div class="grid-box"><div class="label-caps">GSTIN</div><div class="value-text"><asp:Label ID="lblGST" runat="server"></asp:Label></div></div></div>
                                <div class="col-6"><div class="grid-box"><div class="label-caps">PAN Card</div><div class="value-text"><asp:Label ID="lblPAN" runat="server"></asp:Label></div></div></div>
                                <div class="col-12"><div class="grid-box"><div class="label-caps">Bank Account</div><div class="value-text"><asp:Label ID="lblBank" runat="server"></asp:Label></div></div></div>
                                <div class="col-12"><div class="grid-box"><div class="label-caps">IFSC Code</div><div class="value-text"><asp:Label ID="lblIFSC" runat="server"></asp:Label></div></div></div>
                            </div>
                        </div>
                        <div class="col-md-5">
                            <h5 class="section-title"><i class="fa-solid fa-id-card"></i> Address Proof</h5>
                            <div class="proof-container">
                                <asp:Image ID="imgProof" runat="server" CssClass="img-doc shadow-sm" ImageUrl="~/uploads/proof/default-proof.png" />
                            </div>
                        </div>
                    </div>

                    <div class="action-bar shadow-sm">
                        <div>
                            <h5 class="font-weight-bold mb-1" style="color:var(--p-dark);">Administrative Decision</h5>
                            <p class="small text-muted mb-0">Approve or Hold this seller account.</p>
                            <asp:Label ID="lblMsg" runat="server" CssClass="font-weight-bold d-block mt-2"></asp:Label>
                        </div>
                        <div class="d-flex gap-3 flex-wrap justify-content-center">
                            <asp:Button ID="btnReject" runat="server" Text="Hold / Block Account" CssClass="btn-action btn-reject-action" OnClick="btnReject_Click" OnClientClick="return confirm('Kya aap sure hain ki is account ko Pending/Hold pe daalna hai?');" />
                            <asp:Button ID="btnApprove" runat="server" Text="Approve & Activate" CssClass="btn-action btn-approve-action" OnClick="btnApprove_Click" OnClientClick="return confirm('Is account ko permanently approve karna chahte hain?');" />
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>