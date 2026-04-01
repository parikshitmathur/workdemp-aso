<%@ Page Title="My Chats | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="chat.aspx.cs" Inherits="bakery_chat" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="Server">
    <style>
        :root { --p-red: #ff4d6d; --chat-bg: #e5ddd5; }
        body { background: #f0f2f5; overflow: hidden; }

        .main-wrapper { height: calc(100vh - 120px); max-width: 1200px; margin: 15px auto; background: #fff; border-radius: 15px; display: flex; overflow: hidden; box-shadow: 0 5px 25px rgba(0,0,0,0.1); }

        /* Sidebar */
        .chat-sidebar { width: 350px; border-right: 1px solid #f0f0f0; display: flex; flex-direction: column; background: #fff; }
        .sidebar-header { padding: 20px; border-bottom: 1px solid #f0f0f0; }
        .chat-list { flex: 1; overflow-y: auto; }
        .chat-item { padding: 15px; border-bottom: 1px solid #f9f9f9; cursor: pointer; display: flex; align-items: center; gap: 12px; transition: 0.3s; }
        .chat-item:hover { background: #f8f9fa; }
        .chat-item.active { background: #fff0f3; border-left: 4px solid var(--p-red); }
        .chat-item img { width: 50px; height: 50px; border-radius: 50%; object-fit: cover; border: 1px solid #eee; }

        /* Main Chat Area */
        .chat-main { flex: 1; display: flex; flex-direction: column; background: #fff; position: relative; }
        .chat-header { padding: 10px 20px; border-bottom: 1px solid #f0f0f0; display: flex; align-items: center; gap: 15px; height: 70px; }
        .chat-header img { width: 45px; height: 45px; border-radius: 50%; object-fit: cover; }
        
        .chat-messages { flex: 1; padding: 20px; background: var(--chat-bg); background-image: url('https://user-images.githubusercontent.com/15075759/28719144-86dc0f70-73b1-11e7-911d-60d70fcded21.png'); overflow-y: auto; display: flex; flex-direction: column; gap: 10px; }
        
        .msg-box { max-width: 75%; padding: 8px 15px; border-radius: 12px; font-size: 14px; position: relative; box-shadow: 0 1px 2px rgba(0,0,0,0.1); }
        .msg-customer { align-self: flex-end; background: #dcf8c6; border-top-right-radius: 2px; }
        .msg-seller { align-self: flex-start; background: #fff; border-top-left-radius: 2px; }
        .msg-time { font-size: 10px; color: #888; display: block; text-align: right; margin-top: 4px; }

        .chat-footer { padding: 15px; background: #f0f2f5; display: flex; align-items: center; gap: 10px; }
        .input-box { flex: 1; background: #fff; border-radius: 30px; padding: 5px 20px; border: 1px solid #ddd; }
        .input-box input { border: none !important; width: 100%; height: 40px; outline: none; background: transparent; }
        .btn-send { width: 45px; height: 45px; border-radius: 50%; background: var(--p-red); color: #fff; border: none; display: flex; align-items: center; justify-content: center; text-decoration: none; }

        @media (max-width: 991px) {
            .chat-sidebar { width: 100%; }
            .chat-main { display: none; }
            body.chat-open .chat-sidebar { display: none; }
            body.chat-open .chat-main { display: flex; position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: 1000; }
        }
    </style>

    <div class="main-wrapper">
        <div class="chat-sidebar">
            <div class="sidebar-header"><h5 class="fw-bold mb-0">My Chats</h5></div>
            <div class="chat-list">
                <asp:Repeater ID="rptChatList" runat="server">
                    <ItemTemplate>
                        <div class='<%# "chat-item " + (Request.QueryString["rid"] == Eval("RequestID").ToString() ? "active" : "") %>' 
                             onclick='<%# "window.location.href=\"chat.aspx?rid=" + Eval("RequestID") + "\"" %>'>
                            <img src='<%# ResolveUrl("~/" + Eval("DisplayImage")) %>' onerror="this.src='../images/no-image.png';" />
                            <div class="flex-grow-1">
                                <div class="d-flex justify-content-between">
                                    <span class="fw-bold text-dark" style="font-size:14px;"><%# Eval("PartyName") %></span>
                                    <small class="text-muted" style="font-size:10px;"><%# Eval("CreatedAt", "{0:t}") %></small>
                                </div>
                                <p class="mb-0 text-muted text-truncate" style="font-size:12px; max-width:180px;"><%# Eval("DisplayName") %></p>
                            </div>
                            <span class="badge badge-pill badge-light text-muted border" style="font-size:9px;"><%# Eval("Status") %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <div class="chat-main">
            <asp:Panel ID="pnlChatWindow" runat="server" Visible="false" CssClass="h-100 d-flex flex-column">
                <div class="chat-header">
                    <a href="chat.aspx" class="d-lg-none text-danger"><i class="fa fa-arrow-left fa-lg"></i></a>
                    <img id="imgTopBaker" runat="server" />
                    <div class="flex-grow-1">
                        <h6 class="fw-bold mb-0"><asp:Literal ID="litTopBakerName" runat="server"></asp:Literal></h6>
                        <small class="text-success">● Online</small>
                    </div>
                </div>

                <asp:UpdatePanel ID="upChat" runat="server" UpdateMode="Conditional" class="flex-grow-1 d-flex flex-column">
                    <ContentTemplate>
                        <asp:Timer ID="tmrChat" runat="server" Interval="4000" OnTick="tmrChat_Tick"></asp:Timer>
                        <div class="chat-messages" id="msgPanel">
                            <asp:Repeater ID="rptMessages" runat="server">
                                <ItemTemplate>
                                    <div class='<%# "msg-box " + (Eval("SenderType").ToString() == "Customer" ? "msg-customer" : "msg-seller") %>'>
                                        <%# Eval("MessageText") %>
                                        <small class="msg-time"><%# Eval("CreatedAt", "{0:t}") %></small>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>
                        <div class="chat-footer">
                            <div class="input-box">
                                <asp:TextBox ID="txtUserMsg" runat="server" placeholder="Type a message..." ClientIDMode="Static"></asp:TextBox>
                            </div>
                            <asp:LinkButton ID="btnSend" runat="server" CssClass="btn-send" OnClick="btnSend_Click">
                                <i class="fa fa-paper-plane"></i>
                            </asp:LinkButton>
                        </div>
                    </ContentTemplate>
                </asp:UpdatePanel>
            </asp:Panel>

            <asp:Panel ID="pnlNoSelection" runat="server" CssClass="h-100 d-flex align-items-center justify-content-center text-center">
                <div>
                    <img src="https://cdn-icons-png.flaticon.com/512/9376/9376361.png" style="width:100px; opacity:0.1;" />
                    <h5 class="text-muted mt-3">Select a chat to view messages</h5>
                </div>
            </asp:Panel>
        </div>
    </div>

    <script>
        if (window.location.search.indexOf('rid=') > -1) document.body.classList.add('chat-open');
        function scrollChat() { var o = document.getElementById("msgPanel"); if (o) o.scrollTop = o.scrollHeight; }
        var prm = Sys.WebForms.PageRequestManager.getInstance();
        prm.add_endRequest(function () { scrollChat(); });
        window.onload = scrollChat;
    </script>
</asp:Content>