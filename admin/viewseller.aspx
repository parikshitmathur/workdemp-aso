<%@ Page Title="Seller Intelligence | BakeLab Admin" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="viewseller.aspx.cs" Inherits="admin_viewseller" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root { --p-blue: #3b82f6; --p-dark: #0f172a; --p-emerald: #10b981; --bg-main: #f1f5f9; }
        body { background-color: var(--bg-main); font-family: 'Plus Jakarta Sans', sans-serif; color: #334155; }

        /* Floating Profile Header with Fixed Color Tone */
        .profile-hero { 
            background: linear-gradient(135deg, #1e293b 0%, #3b82f6 100%); 
            border-radius: 24px; padding: 50px 40px; margin-bottom: -60px;
            box-shadow: 0 25px 50px -12px rgba(59, 130, 246, 0.25); position: relative;
        }
        
        .img-profile-main { 
            width: 130px; height: 130px; object-fit: cover; 
            border: 6px solid rgba(255,255,255,0.3); border-radius: 35px;
            background: #fff; transition: 0.4s ease;
        }
        .img-profile-main:hover { transform: scale(1.05) rotate(-1deg); }

        /* Elegant Main Card (Glass Effect) */
        .content-card { 
            border: none; border-radius: 32px; background: rgba(255, 255, 255, 0.95); 
            backdrop-filter: blur(10px); padding: 90px 40px 40px 40px; 
            box-shadow: 0 10px 30px rgba(0,0,0,0.02); z-index: 5; position: relative;
        }

        .section-title { 
            font-weight: 800; color: var(--p-dark); font-size: 0.85rem; 
            text-transform: uppercase; letter-spacing: 2px; 
            display: flex; align-items: center; gap: 12px; margin-bottom: 25px;
        }
        .section-title i { padding: 10px; background: #eff6ff; color: var(--p-blue); border-radius: 12px; font-size: 0.9rem; }

        /* Modern Data Grid */
        .grid-box { 
            background: #f8fafc; border-radius: 18px; padding: 18px; 
            margin-bottom: 18px; border: 1px solid #edf2f7; 
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .grid-box:hover { 
            border-color: var(--p-blue); box-shadow: 0 10px 25px -5px rgba(59, 130, 246, 0.08); 
            transform: translateY(-4px); background: #fff;
        }
        .label-caps { font-size: 0.65rem; color: #94a3b8; font-weight: 800; text-transform: uppercase; margin-bottom: 5px; }
        .value-text { font-size: 0.95rem; color: var(--p-dark); font-weight: 700; word-break: break-all; }

        /* Status & Badges */
        .badge-premium { padding: 10px 20px; border-radius: 14px; font-weight: 800; font-size: 0.75rem; border: none; }
        .approved { background: #dcfce7; color: #15803d; }
        .pending { background: #fee2e2; color: #b91c1c; }
        .verified-tick { color: #38bdf8; font-size: 1.6rem; margin-left: 12px; filter: drop-shadow(0 0 8px rgba(56,189,248,0.4)); }

        /* --- FIXED: SMALL IMAGE CONTAINER --- */
        .proof-container { 
            background: #f8fafc; border: 2px dashed #cbd5e1; border-radius: 20px; 
            padding: 15px; text-align: center; margin-top: 10px; max-width: 400px; /* Small Max Width */
        }
        .img-doc { max-width: 100%; border-radius: 12px; max-height: 250px; /* Control Height */ object-fit: contain; box-shadow: 0 4px 10px rgba(0,0,0,0.05); }

        /* Mobile Optimization */
        @media (max-width: 768px) {
            .profile-hero { text-align: center; padding: 40px 20px; margin-bottom: -50px; }
            .hero-flex { flex-direction: column; gap: 20px; }
            .img-profile-main { width: 110px; height: 110px; border-radius: 30px; transform: none; }
            .img-profile-main:hover { transform: scale(1.05); }
            .content-card { padding: 80px 20px 30px 20px; margin: 0 10px; }
            .col-lg-4.border-right { border-right: none !important; border-bottom: 2px solid #f1f5f9; padding-bottom: 30px; margin-bottom: 30px; }
            .pl-lg-5 { padding-left: 15px !important; }
            .action-bar { flex-direction: column; gap: 20px; text-align: center; }
            .btn-stack { width: 100%; display: flex; flex-direction: column; gap: 10px; }
            .btn-stack .btn { width: 100%; margin: 0 !important; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container py-4">
        
        <div class="profile-hero mx-md-2">
            <div class="d-flex align-items-center hero-flex">
                <asp:Image ID="imgProfile" runat="server" CssClass="img-profile-main shadow-2xl" ImageUrl="~/uploads/profile/default.png" />
                <div class="ml-md-5 flex-grow-1">
                    <h1 class="font-weight-bold d-flex align-items-center text-white mb-2 justify-content-center justify-content-md-start" style="font-size: 2.1rem; letter-spacing: -1px; color:white;>
                        <asp:Label ID="lblFullName" runat="server" Text="Seller Name"></asp:Label>
                        <asp:Label ID="lblBlueTick" runat="server" CssClass="verified-tick" Visible="false"><i class="fa-solid fa-circle-check"></i></asp:Label>
                    </h1>
                    <div class="d-flex flex-wrap justify-content-center justify-content-md-start gap-2 mt-2">
                        <span class="badge bg-white text-dark px-3 py-2 rounded-pill shadow-sm font-weight-bold mr-2 mb-2"><i class="fa-solid fa-id-badge mr-2 text-primary"></i><asp:Label ID="lblSellerCode" runat="server"></asp:Label></span>
                        <span class="badge bg-white text-dark px-3 py-2 rounded-pill shadow-sm font-weight-bold mb-2"><i class="fa-solid fa-cake-candles mr-2 text-info"></i><asp:Label ID="lblCategory" runat="server"></asp:Label></span>
                    </div>
                </div>
                <div class="mt-3 mt-md-0">
                    <asp:Label ID="lblApprovalStatus" runat="server" CssClass="badge-premium shadow-xl"></asp:Label>
                </div>
            </div>
        </div>

        <div class="card content-card mx-md-2">
            <div class="row">
                
                <div class="col-lg-4 border-right pr-lg-5">
                    <h5 class="section-title"><i class="fa-solid fa-fingerprint"></i>Account Identity</h5>
                    <div class="grid-box"><div class="label-caps">Email Handle</div><div class="value-text"><asp:Label ID="lblEmail" runat="server"></asp:Label></div></div>
                    <div class="grid-box"><div class="label-caps">Mobile Number</div><div class="value-text"><asp:Label ID="lblPhone" runat="server"></asp:Label></div></div>
                    <div class="grid-box"><div class="label-caps">Self-Delivery Support</div><div class="value-text text-primary"><asp:Label ID="lblSelfDelivery" runat="server"></asp:Label></div></div>
                    <div class="grid-box bg-light"><div class="label-caps">Registration Date</div><div class="value-text text-muted"><asp:Label ID="lblJoinedDate" runat="server"></asp:Label></div></div>
                </div>

                <div class="col-lg-8 pl-lg-5">
                    <h5 class="section-title mt-4 mt-lg-0"><i class="fa-solid fa-store"></i>Business & GPS</h5>
                    <div class="row">
                        <div class="col-md-6"><div class="grid-box"><div class="label-caps">Trade Name</div><div class="value-text text-primary font-weight-bold"><asp:Label ID="lblShopName" runat="server"></asp:Label></div></div></div>
                        <div class="col-md-6"><div class="grid-box"><div class="label-caps">Operational City</div><div class="value-text text-capitalize"><asp:Label ID="lblCityState" runat="server"></asp:Label></div></div></div>
                        <div class="col-12"><div class="grid-box"><div class="label-caps">Registered Full Address</div><div class="value-text"><asp:Label ID="lblAddress" runat="server"></asp:Label></div></div></div>
                        <div class="col-6"><div class="grid-box"><div class="label-caps">GPS Lat</div><div class="value-text"><asp:Label ID="lblLat" runat="server"></asp:Label></div></div></div>
                        <div class="col-6"><div class="grid-box"><div class="label-caps">GPS Long</div><div class="value-text"><asp:Label ID="lblLong" runat="server"></asp:Label></div></div></div>
                    </div>

                    <h5 class="section-title mt-4"><i class="fa-solid fa-building-columns"></i>Banking & Tax</h5>
                    <div class="row">
                        <div class="col-sm-6 col-md-3"><div class="grid-box"><div class="label-caps">GSTIN</div><div class="value-text"><asp:Label ID="lblGST" runat="server"></asp:Label></div></div></div>
                        <div class="col-sm-6 col-md-3"><div class="grid-box"><div class="label-caps">PAN No</div><div class="value-text"><asp:Label ID="lblPAN" runat="server"></asp:Label></div></div></div>
                        <div class="col-sm-6 col-md-3"><div class="grid-box"><div class="label-caps">Bank A/C</div><div class="value-text"><asp:Label ID="lblBank" runat="server"></asp:Label></div></div></div>
                        <div class="col-sm-6 col-md-3"><div class="grid-box"><div class="label-caps">IFSC</div><div class="value-text"><asp:Label ID="lblIFSC" runat="server"></asp:Label></div></div></div>
                    </div>

                    <div class="mt-4">
                        <label class="label-caps text-dark mb-3">Address Proof Asset</label>
                        <div class="proof-container">
                            <asp:Image ID="imgProof" runat="server" CssClass="img-doc shadow" ImageUrl="~/uploads/proof/default-proof.png" />
                        </div>
                    </div>

                    <div class="mt-5 p-4 border rounded-3xl bg-light d-md-flex align-items-center justify-content-between action-bar" style="background: #f1f5f9; border-radius: 20px;">
                        <div>
                            <h6 class="font-weight-bold mb-1 text-dark">Account Decision</h6>
                            <asp:Label ID="lblMsg" runat="server" CssClass="small font-weight-bold mt-1 d-block"></asp:Label>
                        </div>
                        <div class="btn-stack d-flex gap-2">
                            <asp:Button ID="btnReject" runat="server" Text="Hold Account" CssClass="btn btn-outline-danger px-4 font-weight-bold" style="border-radius:12px;" OnClick="btnReject_Click" />
                            <asp:Button ID="btnApprove" runat="server" Text="Approve & Activate" CssClass="btn btn-success px-5 shadow-lg font-weight-bold" style="border-radius:12px; background: var(--p-emerald);" OnClick="btnApprove_Click" />
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>