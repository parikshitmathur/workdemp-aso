<%@ Page Title="Event Chat | BakeLab" Language="C#" MasterPageFile="~/seller/organizer/organizer.master" AutoEventWireup="true" CodeFile="orgchat.aspx.cs" Inherits="seller_organizer_orgchat" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .chat-container { height: 78vh; background: #fff; border-radius: 20px; overflow: hidden; display: flex; box-shadow: 0 10px 30px rgba(0,0,0,0.05); border: 1px solid #eee; }
        .info-panel { width: 320px; border-right: 1px solid #eee; background: #f8f9fa; padding: 20px; }
        .chat-panel { flex: 1; display: flex; flex-direction: column; background: #fff; }
        .chat-header { background: #fff; border-bottom: 1px solid #eee; padding: 15px 25px; }
        .chat-body { flex: 1; padding: 20px; overflow-y: auto; background: #f0f2f5; display: flex; flex-direction: column; gap: 12px; }
        
        /* Message Bubbles */
        .msg { max-width: 75%; padding: 12px 18px; border-radius: 18px; font-size: 14px; line-height: 1.4; position: relative; box-shadow: 0 2px 5px rgba(0,0,0,0.02); }
        .msg.customer { align-self: flex-start; background: #fff; color: #333; border-bottom-left-radius: 2px; }
        .msg.organizer { align-self: flex-end; background: #1a237e; color: #fff; border-bottom-right-radius: 2px; }
        
        .chat-footer { padding: 15px 25px; background: #fff; border-top: 1px solid #eee; display: flex; gap: 12px; align-items: center; }
        .msg-input { border-radius: 50px; padding: 12px 20px; border: 1px solid #e0e0e0; flex: 1; outline: none; background: #f9f9f9; transition: 0.3s; }
        .msg-input:focus { border-color: #1a237e; background: #fff; }
        .btn-send { width: 48px; height: 48px; border-radius: 50%; background: #1a237e; color: #fff; border: none; display: flex; align-items: center; justify-content: center; transition: 0.3s; cursor: pointer; text-decoration: none; }
        .btn-send:hover { transform: scale(1.05); background: #0d1440; color: #fff; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="chat-container">
        <div class="info-panel">
            <h6 class="font-weight-bold text-uppercase small text-muted mb-4">Customer Details</h6>
            <div class="text-center mb-4">
                <asp:Image ID="imgRef" runat="server" CssClass="img-fluid rounded-lg shadow-sm mb-3" style="max-height:160px; width:100%; object-fit:cover;" onerror="this.src='../../assets/no-image.png';" />
                <h5 class="font-weight-bold mb-1"><asp:Label ID="lblCustName" runat="server" Text="Customer Name"></asp:Label></h5>
                <div class="badge badge-pill badge-primary px-3 py-2"><asp:Label ID="lblEventType" runat="server" Text="Inquiry #000"></asp:Label></div>
            </div>
            <hr />
            <div class="mb-4">
                <p class="small text-muted font-weight-bold mb-2"><i class="fas fa-file-alt mr-2"></i> INQUIRY DETAILS:</p>
                <div class="bg-white p-3 rounded border small" style="max-height: 220px; overflow-y: auto; color: #555;">
                    <asp:Literal ID="litDetails" runat="server"></asp:Literal>
                </div>
            </div>
        </div>

        <div class="chat-panel">
            <div class="chat-header d-flex justify-content-between align-items-center">
                <div>
                    <h6 class="mb-0 font-weight-bold">Live Discussion</h6>
                    <small class="text-success"><i class="fas fa-circle mr-1" style="font-size:8px;"></i> Active Session</small>
                </div>
                <div class="btn-group">
                    <asp:LinkButton ID="btnConfirm" runat="server" CssClass="btn btn-sm btn-success rounded-pill px-3 mr-2" OnClick="btnConfirm_Click" OnClientClick="return confirm('Confirm this event booking?');">
                        <i class="fas fa-check-circle mr-1"></i> Confirm Booking
                    </asp:LinkButton>
                    <asp:LinkButton ID="btnCancel" runat="server" CssClass="btn btn-sm btn-outline-danger rounded-pill px-3" OnClick="btnCancel_Click" OnClientClick="return confirm('Are you sure you want to cancel this inquiry?');">
                        <i class="fas fa-times-circle mr-1"></i> Cancel
                    </asp:LinkButton>
                </div>
            </div>

            <div class="chat-body" id="chatBox">
                <asp:Repeater ID="rptChat" runat="server">
                    <ItemTemplate>
                        <div class='<%# "msg " + (Eval("SenderType").ToString() == "Customer" ? "customer" : "organizer") %>'>
                            <%# Eval("MessageText") %>
                            <div class="small mt-1" style="font-size: 9px; opacity: 0.6; text-align: right;">
                                <%# Eval("CreatedAt", "{0:hh:mm tt}") %>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <div class="chat-footer">
                <asp:TextBox ID="txtMsg" runat="server" CssClass="msg-input" placeholder="Type your message here..." autoComplete="off"></asp:TextBox>
                <asp:LinkButton ID="btnSend" runat="server" CssClass="btn-send" OnClick="btnSend_Click">
                    <i class="fas fa-paper-plane"></i>
                </asp:LinkButton>
            </div>
        </div>
    </div>

    <script>
        // Auto Scroll to Bottom on Page Load/Update
        window.onload = function () {
            var objDiv = document.getElementById("chatBox");
            objDiv.scrollTop = objDiv.scrollHeight;
        };
    </script>
</asp:Content>