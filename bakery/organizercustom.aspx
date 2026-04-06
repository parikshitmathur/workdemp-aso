<%@ Page Title="Customize Your Event | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="organizercustom.aspx.cs" Inherits="bakery_organizercustom" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="Server">
    <style>
        :root { --event-blue: #1a237e; --p-red: #ff4d6d; }
        body { background: #f4f7f9; }
        .event-card { background: #fff; border-radius: 25px; border: none; box-shadow: 0 15px 35px rgba(0,0,0,0.05); }
        .header-gradient { background: linear-gradient(135deg, var(--event-blue), #3949ab); color: white; padding: 40px; border-radius: 25px 25px 0 0; }
        .option-box { border: 2px solid #f1f5f9; border-radius: 15px; padding: 15px; cursor: pointer; transition: 0.3s; height: 100%; text-align: center; }
        .option-box:hover { border-color: var(--p-red); background: #fff5f6; }
        .step-num { width: 35px; height: 35px; background: var(--event-blue); color: white; border-radius: 50%; display: inline-flex; align-items: center; justify-content: center; font-weight: bold; margin-right: 10px; }
        .upload-area { border: 2px dashed #cbd5e0; border-radius: 20px; padding: 40px; text-align: center; background: #fafafa; cursor: pointer; }
        .upload-area:hover { background: #f0f4ff; border-color: var(--event-blue); }
        .btn-submit-event { background: var(--event-blue); color: white; border-radius: 50px; padding: 15px 40px; font-weight: 700; border: none; font-size: 18px; width: 100%; transition: 0.3s; }
        .btn-submit-event:hover { background: #0d1440; transform: translateY(-3px); box-shadow: 0 10px 20px rgba(26, 35, 126, 0.3); }
        .preview-img { width: 100%; max-height: 250px; object-fit: cover; border-radius: 15px; display: none; margin-top: 15px; border: 3px solid #fff; box-shadow: 0 5px 15px rgba(0,0,0,0.1); }
    </style>

    <div class="container py-5">
        <div class="event-card">
            <div class="header-gradient text-center">
                <h2 class="font-weight-bold mb-2">Customize Your Event 🎊</h2>
                <p class="mb-0 opacity-75">Tell us your vision, and our organizers will make it a reality!</p>
            </div>

            <div class="p-4 p-md-5">
                <div class="mb-5">
                    <h5 class="font-weight-bold mb-4"><span class="step-num">1</span> What's the Occasion?</h5>
                    <div class="row g-3">
                        <div class="col-md-3 col-6 mb-3">
                            <div class="option-box" onclick="setEventType('Birthday')">
                                <i class="fas fa-cake-candles fa-2x mb-2 text-primary"></i>
                                <h6 class="mb-0 font-weight-bold">Birthday</h6>
                            </div>
                        </div>
                        <div class="col-md-3 col-6 mb-3">
                            <div class="option-box" onclick="setEventType('Wedding')">
                                <i class="fas fa-rings-wedding fa-2x mb-2 text-danger"></i>
                                <h6 class="mb-0 font-weight-bold">Wedding</h6>
                            </div>
                        </div>
                        <div class="col-md-3 col-6 mb-3">
                            <div class="option-box" onclick="setEventType('Anniversary')">
                                <i class="fas fa-heart fa-2x mb-2 text-warning"></i>
                                <h6 class="mb-0 font-weight-bold">Anniversary</h6>
                            </div>
                        </div>
                        <div class="col-md-3 col-6 mb-3">
                            <div class="option-box" onclick="setEventType('Other')">
                                <i class="fas fa-stars fa-2x mb-2 text-success"></i>
                                <h6 class="mb-0 font-weight-bold">Other Party</h6>
                            </div>
                        </div>
                    </div>
                    <asp:HiddenField ID="hdnEventType" runat="server" Value="Birthday" />
                </div>

                <div class="row">
                    <div class="col-lg-6 mb-5">
                        <h5 class="font-weight-bold mb-4"><span class="step-num">2</span> Upload Reference Theme</h5>
                        <div class="upload-area" onclick="document.getElementById('<%= fuTheme.ClientID %>').click()">
                            <i class="fas fa-images fa-3x text-muted mb-3"></i>
                            <p class="font-weight-bold mb-1">Click to upload inspiration photo</p>
                            <small class="text-muted">Show us the design you loved on Pinterest/Instagram</small>
                            <asp:FileUpload ID="fuTheme" runat="server" onchange="previewImage(this)" style="display:none;" />
                            <img id="imgPreview" class="preview-img" src="#" alt="Theme Preview" />
                        </div>
                    </div>
             <div class="col-lg-6 mb-5">
    <h5 class="font-weight-bold mb-4"><span class="step-num">3</span> Event Details</h5>
    
    <div class="mb-3">
        <label class="small font-weight-bold text-muted">ESTIMATED GUESTS</label>
        <asp:TextBox ID="txtGuests" runat="server" CssClass="form-control rounded-pill" 
            placeholder="e.g. 50" TextMode="Number" min="1" required="required">
        </asp:TextBox>
    </div>
    
    <div class="mb-3">
        <label class="small font-weight-bold text-muted">EVENT DATE</label>
        <asp:TextBox ID="txtDate" runat="server" ClientIDMode="Static" 
            CssClass="form-control rounded-pill" TextMode="Date" required="required">
        </asp:TextBox>
    </div>
    
    <div class="mb-3">
        <label class="small font-weight-bold text-muted">VENUE ADDRESS</label>
        <asp:TextBox ID="txtVenue" runat="server" CssClass="form-control rounded-pill" 
            placeholder="Enter venue location" required="required">
        </asp:TextBox>
    </div>
</div>

<script>
    window.onload = function() {
        var dateInput = document.getElementById('txtDate');
        // Aaj ki date nikal rahe hain YYYY-MM-DD format mein
        var today = new Date().toISOString().split('T')[0];
        // 'min' attribute set kar diya, ab calendar purani date lene se mana kar dega
        dateInput.setAttribute('min', today);
    };
</script>
                </div>

                <div class="mb-5">
                    <h5 class="font-weight-bold mb-4"><span class="step-num">4</span> Any Special Requests?</h5>
                    <asp:TextBox ID="txtSpecs" runat="server" TextMode="MultiLine" Rows="4" CssClass="form-control" style="border-radius:15px;" placeholder="Describe colors, specific decorations, entry style, lighting, etc..."></asp:TextBox>
                </div>

                <div class="text-center">
                    <asp:Button ID="btnSubmitEvent" runat="server" Text="Send Inquiry to Organizers 🚀" CssClass="btn-submit-event" OnClick="btnSubmitEvent_Click" />
                    <p class="text-muted small mt-3">After sending, check your <b>Chats</b> to discuss pricing with the organizer.</p>
                </div>
            </div>
        </div>
    </div>

    <script>
        function setEventType(val) {
            document.getElementById('<%= hdnEventType.ClientID %>').value = val;
            // Visual feedback for selection
            document.querySelectorAll('.option-box').forEach(el => el.style.borderColor = '#f1f5f9');
            event.currentTarget.style.borderColor = '#ff4d6d';
        }

        function previewImage(input) {
            if (input.files && input.files[0]) {
                var reader = new FileReader();
                reader.onload = function (e) {
                    var img = document.getElementById('imgPreview');
                    img.src = e.target.result;
                    img.style.display = 'block';
                };
                reader.readAsDataURL(input.files[0]);
            }
        }
    </script>
</asp:Content>