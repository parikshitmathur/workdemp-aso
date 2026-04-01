<%@ Page Title="" Language="C#" MasterPageFile="~/admin/admin.master" AutoEventWireup="true" CodeFile="liveupdate.aspx.cs" Inherits="admin_liveupdate" %>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">

<style>
.admin-wrapper{ padding:20px; }

.seller-card{
    background:#fff;
    border-radius:15px;
    padding:20px;
    margin-bottom:25px;
    box-shadow:0 8px 25px rgba(0,0,0,0.1);
}

.status{
    padding:4px 10px;
    border-radius:20px;
    font-size:12px;
    font-weight:600;
}

.online{ background:#e6f9ec; color:#1ca64c; }
.offline{ background:#fdeaea; color:#d63031; }

.info-row{
    display:flex;
    flex-wrap:wrap;
    gap:15px;
    margin-top:10px;
}

.info-box{ flex:1 1 200px; font-size:14px; }

iframe{
    width:100%;
    height:250px;
    border-radius:10px;
    margin-top:15px;
    border:0;
}

@media(max-width:768px){
    .info-row{ flex-direction:column; }
}
</style>

<div class="admin-wrapper">

<asp:Repeater ID="rptSellers" runat="server">
<ItemTemplate>

<div class="seller-card">

    <h4><%# Eval("FullName") %></h4>

    <span class='<%# GetStatusClass(Eval("LastUpdated")) %>'>
        <%# GetStatusText(Eval("LastUpdated")) %>
    </span>

    <div class="info-row">

        <div class="info-box">
            <strong>City:</strong> <%# Eval("City") ?? "N/A" %>
        </div>

        <div class="info-box">
            <strong>Latitude:</strong> <%# Eval("Latitude") ?? "N/A" %>
        </div>

        <div class="info-box">
            <strong>Longitude:</strong> <%# Eval("Longitude") ?? "N/A" %>
        </div>

        <div class="info-box">
            <strong>Last Updated:</strong> <%# Eval("LastUpdated") ?? "Never" %>
        </div>

        <div class="info-box">
            <strong>Distance:</strong>
            <%# GetSafeDistance(Eval("Latitude"), Eval("Longitude")) %>
        </div>

    </div>

    <%# ShowMap(Eval("Latitude"), Eval("Longitude")) %>

</div>

</ItemTemplate>
</asp:Repeater>

</div>

</asp:Content>