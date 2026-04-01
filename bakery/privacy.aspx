<%@ Page Title="Privacy Policy | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="privacy.aspx.cs" Inherits="bakery_privacy" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        /* Premium Background & Layout */
        .policy-wrapper { padding: 50px 0; background: #f8fafc; min-height: 80vh; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
        .policy-container { background: white; border-radius: 20px; box-shadow: 0 10px 30px rgba(0,0,0,0.03); padding: 40px 50px; border: 1px solid #f1f5f9; max-width: 900px; margin: 0 auto; }
        
        /* Typography */
        .policy-header { text-align: center; margin-bottom: 40px; border-bottom: 2px dashed #f1f5f9; padding-bottom: 20px; }
        .policy-header h1 { font-weight: 800; color: #1e293b; font-size: 2.5rem; margin-bottom: 10px; }
        .policy-header p { color: #64748b; font-size: 1rem; }
        
        .section-title { font-weight: 700; color: #1e293b; font-size: 1.3rem; margin-top: 35px; margin-bottom: 15px; display: flex; align-items: center; gap: 10px; }
        .section-title i { color: #ff4d6d; font-size: 1.2rem; }
        
        .policy-text { color: #475569; line-height: 1.8; font-size: 1rem; margin-bottom: 15px; }
        
        .policy-list { list-style: none; padding-left: 0; margin-bottom: 20px; }
        .policy-list li { position: relative; padding-left: 25px; margin-bottom: 10px; color: #475569; line-height: 1.6; }
        .policy-list li::before { content: '✓'; position: absolute; left: 0; color: #ff4d6d; font-weight: bold; }

        .highlight-box { background: #fff0f3; border-left: 4px solid #ff4d6d; padding: 15px 20px; border-radius: 0 10px 10px 0; margin: 20px 0; color: #1e293b; font-weight: 600; }

        /* Responsive */
        @media (max-width: 768px) {
            .policy-wrapper { padding: 20px 15px; }
            .policy-container { padding: 25px 20px; }
            .policy-header h1 { font-size: 2rem; }
            .section-title { font-size: 1.15rem; }
            .policy-text, .policy-list li { font-size: 0.95rem; }
        }
    </style>

    <div class="policy-wrapper">
        <div class="policy-container">
            <div class="policy-header">
                <h1>Privacy Policy 🛡️</h1>
                <p>Last Updated: <%= DateTime.Now.ToString("dd MMMM yyyy") %></p>
            </div>

            <p class="policy-text">
                Welcome to <strong>BakeLab</strong>. We value your trust and respect your privacy. This Privacy Policy explains how we collect, use, share, and protect your personal information when you use our website to order cakes, book event organizers, or chat with our sellers.
            </p>

            <h3 class="section-title"><i class="fa fa-user-circle"></i> 1. Information We Collect</h3>
            <p class="policy-text">To provide you with the best bakery and event experience, we collect the following types of information:</p>
            <ul class="policy-list">
                <li><strong>Personal Details:</strong> Name, Email Address, and Phone Number when you register or place an order.</li>
                <li><strong>Delivery Information:</strong> Physical addresses, City, Pincode, and GPS Location (if you use our auto-fill feature) to ensure accurate delivery.</li>
                <li><strong>Chat & Media Data:</strong> Messages, custom cake descriptions, and reference images shared in the "My Chats" section between you and our Bakers/Organizers.</li>
                <li><strong>Device & Usage Data:</strong> IP address, browser type, and cookies to improve website performance.</li>
            </ul>

            <h3 class="section-title"><i class="fa fa-cogs"></i> 2. How We Use Your Information</h3>
            <p class="policy-text">We use the collected data strictly to enhance your experience on BakeLab:</p>
            <ul class="policy-list">
                <li>To process and fulfill your cake orders and event bookings.</li>
                <li>To facilitate real-time communication between you and the assigned Seller or Event Organizer.</li>
                <li>To calculate accurate delivery charges based on your location and the seller's delivery radius.</li>
                <li>To send order updates, invoices, and security alerts.</li>
            </ul>

            <h3 class="section-title"><i class="fa fa-handshake"></i> 3. Information Sharing & Third Parties</h3>
            <div class="highlight-box">
                We DO NOT sell, rent, or trade your personal information to third-party marketing companies.
            </div>
            <p class="policy-text">We only share your information in the following necessary scenarios:</p>
            <ul class="policy-list">
                <li><strong>With Sellers & Organizers:</strong> Your Name, Delivery Address, and Phone Number are shared with the specific Baker or Organizer you place an order with, so they can fulfill and deliver your request.</li>
                <li><strong>Payment Processors:</strong> If you choose online payment, secure payment gateways process your data. (Currently, we support secure COD/Pay at Shop options).</li>
                <li><strong>Legal Compliance:</strong> If required by law, court order, or government regulations.</li>
            </ul>

            <h3 class="section-title"><i class="fa fa-lock"></i> 4. Data Security</h3>
            <p class="policy-text">
                We implement robust security measures to protect your data. Your passwords are encrypted, and our chat databases are secured. However, please remember that no method of transmission over the internet is 100% secure, and we cannot guarantee absolute security.
            </p>

            <h3 class="section-title"><i class="fa fa-user-shield"></i> 5. Your Privacy Rights</h3>
            <p class="policy-text">As a BakeLab user, you have the right to:</p>
            <ul class="policy-list">
                <li>Review and edit your profile information at any time.</li>
                <li>Delete items from your cart or cancel custom requests before confirmation.</li>
                <li>Request the deletion of your account and personal data by contacting our support team.</li>
            </ul>

            <h3 class="section-title"><i class="fa fa-envelope"></i> 6. Contact Us</h3>
            <p class="policy-text">
                If you have any questions, concerns, or feedback regarding this Privacy Policy or how your data is handled, please reach out to us at:
            </p>
            <p class="policy-text">
                📧 <strong>Email:</strong> privacy@bakelab.com <br />
                📞 <strong>Phone:</strong> +91-9876543210 <br />
                📍 <strong>Address:</strong> BakeLab HQ, Jaipur, Rajasthan, India
            </p>
        </div>
    </div>
</asp:Content>