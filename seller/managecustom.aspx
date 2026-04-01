<%@ Page Title="Manage Custom Requests" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="managecustom.aspx.cs" Inherits="seller_managecustom" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        :root { --p-pink: #ff4d6d; --chat-bg: #e5ddd5; }
        body { background: #f0f2f5; font-family: 'Plus Jakarta Sans', sans-serif; }
        .request-list { height: 80vh; overflow-y: auto; background: #fff; border-radius: 15px; border-right: 1px solid #ddd; }
        .req-item { padding: 15px; border-bottom: 1px solid #f0f0f0; cursor: pointer; transition: 0.2s; position: relative; }
        .req-item:hover { background: #f5f6f6; }
        .req-item.active { background: #ebebeb; border-left: 5px solid var(--p-pink); }
        .main-chat-window { background: #fff; border-radius: 15px; height: 80vh; display: flex; flex-direction: column; overflow: hidden; }
        .detail-overlay { background: #ededed; padding: 10px 20px; display: flex; align-items: center; border-bottom: 1px solid #ddd; }
        .ref-img-mini { width: 45px; height: 45px; border-radius: 50%; object-fit: cover; margin-right: 15px; }
        .chat-body { flex: 1; padding: 20px; background-color: var(--chat-bg); background-image: url('https://user-images.githubusercontent.com/15075759/28719144-86dc0f70-73b1-11e7-911d-60d70fcded21.png'); overflow-y: auto; display: flex; flex-direction: column; gap: 8px; }
        .msg-wrapper { display: flex; margin-bottom: 4px; max-width: 65%; position: relative; }
        .msg-customer { align-self: flex-start; }
        .msg-seller { align-self: flex-end; }
        .bubble { padding: 8px 12px; border-radius: 8px; font-size: 14px; box-shadow: 0 1px 1px rgba(0,0,0,0.1); position: relative; }
        .msg-customer .bubble { background: #fff; }
        .msg-seller .bubble { background: #dcf8c6; }
        .msg-actions { font-size: 10px; margin-top: 5px; display: flex; gap: 10px; opacity: 0; transition: 0.2s; }
        .bubble:hover .msg-actions { opacity: 1; }
        .action-link { color: #888; text-decoration: none; cursor: pointer; margin-right: 5px; }
        .chat-footer { background: #f0f2f5; padding: 10px 15px; display: flex; align-items: center; gap: 10px; }
        .chat-input-box { background: #fff; border-radius: 20px; flex: 1; padding: 5px 15px; }
        .chat-input-box input { border: none !important; width: 100%; outline: none; background: transparent; }
        .btn-send-main { background: var(--p-pink); color: #fff; width: 40px; height: 40px; border-radius: 50%; border: none; cursor: pointer; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <asp:ScriptManager ID="sm1" runat="server" />
    <div class="container-fluid py-3">
        <div class="row g-0 shadow-sm" style="border-radius:15px; overflow:hidden; background: #fff;">
            <div class="col-lg-4 bg-white border-right">
                <div class="p-3 border-bottom d-flex justify-content-between align-items-center">
                    <h5 class="fw-bold mb-0">Chats (<asp:Literal ID="litCount" runat="server">0</asp:Literal>)</h5>
                </div>
                <div class="request-list">
                    <asp:Repeater ID="rptRequestList" runat="server">
                        <ItemTemplate>
                            <div class='<%# "req-item " + (Request.QueryString["rid"] == Eval("RequestID").ToString() ? "active" : "") %>' 
                                 onclick='<%# "window.location.href=\"managecustom.aspx?rid=" + Eval("RequestID") + "\"" %>'
                                 style="display: flex; align-items: center; gap: 12px; padding: 12px; border-bottom: 1px solid #f0f0f0;">
                                <img src='<%# ResolveUrl("~/" + Eval("ProductImage")) %>' style="width: 50px; height: 50px; border-radius: 8px; object-fit: cover; border: 1px solid #eee;" />
                                <div style="flex-grow: 1;">
                                    <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                                        <h6 class="fw-bold mb-0" style="font-size: 14px;"><%# Eval("CustomerName") %></h6>
                                        <small class="text-muted" style="font-size: 10px;"><%# Eval("CreatedAt", "{0:t}") %></small>
                                    </div>
                                    <p class="mb-0 text-danger fw-bold" style="font-size: 12px;">🎂 <%# Eval("ProductName") %></p>
                                    <small class="text-muted" style="font-size: 10px;">ID: <%# Eval("BakeUID") %></small>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>

            <div class="col-lg-8" style="background: #f0f2f5;">
                <asp:Panel ID="pnlDetails" runat="server" Visible="false">
                    <div class="main-chat-window">
                        <div class="detail-overlay">
                            <img id="imgRef" runat="server" class="ref-img-mini" />
                            <div class="flex-fill">
                                <h6 class="fw-bold mb-0"><asp:Literal ID="litProdName" runat="server"></asp:Literal></h6>
                                <small class="text-success fw-bold">Online</small>
                            </div>
                            <asp:LinkButton ID="btnClearChat" runat="server" CssClass="text-danger small me-3 text-decoration-none" OnClick="btnClearChat_Click" OnClientClick="return confirm('Poori chat clear kar du?');">Clear Chat</asp:LinkButton>
                            <asp:Button ID="btnMarkDone" runat="server" Text="Accept" CssClass="btn btn-success btn-sm rounded-pill px-3" OnClick="btnMarkDone_Click" />
                        </div>

                        <asp:UpdatePanel ID="upSellerChat" runat="server" UpdateMode="Conditional">
                            <ContentTemplate>
                                <asp:Timer ID="tmrChat" runat="server" Interval="4000" OnTick="tmrChat_Tick"></asp:Timer>
                                <div class="chat-body" id="sellerChatWin">
                                    <asp:Repeater ID="rptChatMsgs" runat="server" OnItemCommand="rptChatMsgs_ItemCommand">
                                        <ItemTemplate>
                                            <div class='<%# "msg-wrapper " + (Eval("SenderType").ToString() == "Seller" ? "msg-seller" : "msg-customer") %>'>
                                                <div class="bubble">
                                                    <span><%# Eval("MessageText") %></span>
                                                    <div class="msg-actions">
                                                        <asp:LinkButton ID="lnkEdit" runat="server" CommandName="EditMsg" CommandArgument='<%# Eval("MsgID") %>' CssClass="action-link">Edit</asp:LinkButton>
                                                        <asp:LinkButton ID="lnkDel" runat="server" CommandName="DeleteMsg" CommandArgument='<%# Eval("MsgID") %>' CssClass="action-link text-danger" OnClientClick="return confirm('Delete?');">Delete</asp:LinkButton>
                                                    </div>
                                                    <small class="d-block text-end" style="font-size:9px; color:#888;"><%# Eval("CreatedAt", "{0:t}") %></small>
                                                </div>
                                            </div>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </div>
                                <div class="chat-footer">
                                    <div class="chat-input-box">
                                        <asp:TextBox ID="txtSellerMsg" runat="server" placeholder="Type a message..." AutoCompleteType="Disabled" ClientIDMode="Static"></asp:TextBox>
                                    </div>
                                    <asp:HiddenField ID="hdnEditID" runat="server" Value="0" />
                                    <asp:LinkButton ID="btnSend" runat="server" CssClass="btn-send-main d-flex align-items-center justify-content-center text-decoration-none" OnClick="btnSend_Click" ClientIDMode="Static">
                                        <i class="fas fa-paper-plane"></i>
                                    </asp:LinkButton>
                                </div>
                            </ContentTemplate>
                        </asp:UpdatePanel>
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlNoSelection" runat="server" CssClass="text-center h-100 d-flex flex-column justify-content-center bg-white" Visible="true">
                    <div class="py-5">
                        <i class="fas fa-comments fa-4x text-light mb-3"></i>
                        <h5 class="text-muted fw-bold">Select a chat to start conversation</h5>
                        <p class="text-muted small">Bhai, kisi customer ki request pe click toh karo!</p>
                    </div>
                </asp:Panel>
            </div>
        </div>
    </div>

    <script>
        function scrollChat() {
            var o = document.getElementById("sellerChatWin");
            if (o) o.scrollTop = o.scrollHeight;
        }

        function maintainFocus() {
            var input = document.getElementById("txtSellerMsg");
            if (input) {
                input.focus();
                // Cursor ko aakhir mein le jaane ke liye
                var val = input.value;
                input.value = "";
                input.value = val;
            }
        }

        var prm = Sys.WebForms.PageRequestManager.getInstance();
        prm.add_endRequest(function () {
            scrollChat();
            maintainFocus();
        });

        window.onload = function () {
            scrollChat();
            maintainFocus();
        };
    </script>
</asp:Content>