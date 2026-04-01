<%@ Page Title="Track Order | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="order-status.aspx.cs" Inherits="bakery_order_status" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        :root { --p-red: #ff4d6d; --p-green: #00b894; }
        .glass-card { background: #fff; border-radius: 25px; padding: 40px; box-shadow: 0 20px 50px rgba(0,0,0,0.05); max-width: 650px; margin: auto; border: 1px solid #f1f1f1; text-align: center; }
        .stepper { display: flex; justify-content: space-between; position: relative; margin: 40px 0; }
        .stepper::before { content: ""; position: absolute; top: 25px; left: 10%; right: 10%; height: 4px; background: #eee; z-index: 1; }
        .step { z-index: 2; text-align: center; width: 33.33%; position: relative; }
        .step-icon { width: 55px; height: 55px; border-radius: 50%; background: #fff; border: 4px solid #eee; display: flex; align-items: center; justify-content: center; margin: 0 auto 10px; transition: 0.4s; color: #ccc; font-size: 20px; }
        .step.active .step-icon { border-color: var(--p-red); color: var(--p-red); background: #fff0f3; animation: pulse-red 2s infinite; }
        .step.completed .step-icon { background: var(--p-green); border-color: var(--p-green); color: white; }
        .step-text { font-size: 12px; font-weight: 700; color: #999; text-transform: uppercase; }
        .custom-progress { height: 10px; background: #eee; border-radius: 20px; overflow: hidden; margin: 20px 0; }
        .progress-fill { height: 100%; background: linear-gradient(90deg, var(--p-red), #ff758c); width: 0%; transition: 0.5s ease-in-out; }
        .btn-home { background: var(--p-red); color: white !important; border-radius: 50px; padding: 12px 30px; font-weight: 700; border: none; text-decoration: none; display: inline-block; transition: 0.3s; }
        .btn-cancel { background: #fff; color: #dc3545 !important; border: 2px solid #dc3545; border-radius: 50px; padding: 11px 25px; font-weight: 700; text-decoration: none; display: inline-block; }
        @keyframes pulse-red { 0% { box-shadow: 0 0 0 0px rgba(255, 77, 109, 0.4); } 100% { box-shadow: 0 0 0 15px rgba(255, 77, 109, 0); } }
    </style>

    <div class="container py-5">
        <asp:UpdatePanel ID="upTracking" runat="server">
            <ContentTemplate>
                <asp:Timer ID="Timer1" runat="server" Interval="1000" OnTick="Timer1_Tick"></asp:Timer>

                <asp:Panel ID="pnlTracking" runat="server">
                    <div class="glass-card">
                        <h2 class="font-weight-bold">Track Your Delight</h2>
                        <p class="text-muted small">Order ID: #<asp:Literal ID="litTrackingOID" runat="server"></asp:Literal></p>
                        
                        <div class="stepper">
                            <div id="step1" runat="server" class="step">
                                <div id="icon1" runat="server" class="step-icon"><i class="fa fa-shopping-bag"></i></div>
                                <div class="step-text">Placed</div>
                            </div>
                            <div id="step2" runat="server" class="step">
                                <div id="icon2" runat="server" class="step-icon"><i class="fa fa-fire"></i></div>
                                <div class="step-text">Baking</div>
                            </div>
                            <div id="step3" runat="server" class="step">
                                <div id="icon3" runat="server" class="step-icon"><i class="fa fa-motorcycle"></i></div>
                                <div class="step-text"><asp:Label ID="lblStep3Text" runat="server" Text="Arrived"></asp:Label></div>
                            </div>
                        </div>

                        <div class="custom-progress">
                            <div id="progressBar" runat="server" class="progress-fill"></div>
                        </div>

                        <div class="alert bg-light border-0 rounded-pill py-3 px-4 mb-4">
                            <h5 class="mb-1 text-danger font-weight-bold"><asp:Label ID="lblStatus" runat="server"></asp:Label></h5>
                            <asp:Label ID="lblMsg" runat="server" CssClass="text-muted small"></asp:Label>
                        </div>

                        <div class="mt-4">
                            <a href="index.aspx" class="btn-home mx-1">Home</a>
                            
                            <asp:HyperLink ID="lnkCancelOrder" runat="server" CssClass="btn-cancel mx-1" Visible="false">
                                <i class="fa fa-times-circle"></i> Cancel Order
                            </asp:HyperLink>
                            
                            <asp:HyperLink ID="lnkComplaint" runat="server" CssClass="btn-home bg-secondary mx-1" Visible="false">
                                <i class="fa fa-headset"></i> Raise Complaint
                            </asp:HyperLink>
                        </div>
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlDelivered" runat="server" Visible="false">
                    <div class="glass-card">
                        <i class="fa-solid fa-circle-check text-success mb-4" style="font-size: 70px;"></i>
                        <h2 class="font-weight-bold text-success">Order Delivered!</h2>
                        <p class="text-muted">Hope you enjoy your treats.</p>
                        <div class="mt-4">
                            <a href="index.aspx" class="btn-home px-5 mb-2">Order Again</a><br />
                            <asp:HyperLink ID="lnkComplaintFinal" runat="server" CssClass="text-danger font-weight-bold small">Issue with order? Complaint here</asp:HyperLink>
                        </div>
                    </div>
                </asp:Panel>

            </ContentTemplate>
        </asp:UpdatePanel>
    </div>
</asp:Content>