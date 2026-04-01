<%@ Page Title="Admin | Manage Organizers" Language="C#" AutoEventWireup="true" CodeFile="adminorganizers.aspx.cs" Inherits="admin_adminorganizers" %>

<!DOCTYPE html>
<html>
<head id="Head1" runat="server">
    <title>Admin - Verify Organizers</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
    <style>
        body { background: #f4f7f6; font-family: 'Plus Jakarta Sans', sans-serif; }
        .admin-card { background: #fff; border-radius: 15px; box-shadow: 0 5px 20px rgba(0,0,0,0.05); padding: 25px; margin-top: 30px; }
        .table img { width: 45px; height: 45px; border-radius: 50%; object-fit: cover; cursor: pointer; border: 2px solid #eee; }
        
        .status-badge { padding: 6px 15px; border-radius: 50px; font-size: 11px; font-weight: 700; text-transform: uppercase; }
        .status-Pending { background: #fff3cd; color: #856404; border: 1px solid #ffeeba; }
        .status-Approved { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
        .status-Rejected { background: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }
        
        .header-panel { background: linear-gradient(135deg, #1a237e 0%, #3949ab 100%); color: white; padding: 25px; border-radius: 15px; }
        .btn-action { border-radius: 8px; font-weight: 600; padding: 6px 15px; transition: 0.3s; font-size: 13px; }
        
        /* Table Styling */
        .table td { vertical-align: middle !important; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="container-fluid p-5">
            <div class="header-panel d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h2 class="mb-0 font-weight-bold"><i class="fas fa-user-check mr-2"></i> Verification Control Center</h2>
                    <p class="mb-0 opacity-75 small">Approve, Reject or Change Status of Organizers anytime.</p>
                </div>
                <a href="dashboard.aspx" class="btn btn-outline-light btn-sm rounded-pill px-4">Admin Dashboard</a>
            </div>

            <div class="admin-card">
                <asp:Label ID="lblMsg" runat="server" CssClass="d-block mb-3 font-weight-bold text-center"></asp:Label>
                
                <div class="table-responsive">
                    <asp:GridView ID="gvOrganizers" runat="server" AutoGenerateColumns="False" CssClass="table table-hover border-0" 
                        DataKeyNames="OrgID" OnRowCommand="gvOrganizers_RowCommand" GridLines="None">
                        <Columns>
                            <asp:TemplateField HeaderText="Profile">
                                <ItemTemplate>
                                    <img src='<%# Eval("OrgProfileImg") != DBNull.Value ? "../" + Eval("OrgProfileImg") : "../assets/default-user.png" %>' 
                                         onclick="window.open(this.src)" title="View Full Photo" />
                                </ItemTemplate>
                            </asp:TemplateField>
                            
                            <asp:TemplateField HeaderText="Organizer Details">
                                <ItemTemplate>
                                    <div class="font-weight-bold"><%# Eval("OrgFullName") %></div>
                                    <div class="small text-muted"><%# Eval("OrgEmail") %></div>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:BoundField DataField="OrgAgencyName" HeaderText="Agency" />
                            
                            <asp:TemplateField HeaderText="Verification Docs">
                                <ItemTemplate>
                                    <a href='<%# "../" + Eval("OrgAadharFront") %>' target="_blank" class="btn btn-sm btn-light border text-primary font-weight-bold px-3">
                                        <i class="fas fa-id-card mr-1"></i> View ID
                                    </a>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Current Status">
                                <ItemTemplate>
                                    <span class='status-badge status-<%# Eval("OrgStatus") %>'>
                                        <%# Eval("OrgStatus") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>

                            <asp:TemplateField HeaderText="Toggle Actions">
                                <ItemTemplate>
                                    <div class="d-flex">
                                        <asp:LinkButton ID="btnApprove" runat="server" CommandName="Approve" CommandArgument='<%# Eval("OrgID") %>' 
                                            CssClass='<%# Eval("OrgStatus").ToString() == "Approved" ? "btn btn-success btn-sm btn-action mr-2" : "btn btn-outline-success btn-sm btn-action mr-2" %>'>
                                            <i class="fas fa-check-circle"></i> Approve
                                        </asp:LinkButton>
                                        
                                        <asp:LinkButton ID="btnReject" runat="server" CommandName="Reject" CommandArgument='<%# Eval("OrgID") %>' 
                                            CssClass='<%# Eval("OrgStatus").ToString() == "Rejected" ? "btn btn-danger btn-sm btn-action" : "btn btn-outline-danger btn-sm btn-action" %>'>
                                            <i class="fas fa-ban"></i> Reject
                                        </asp:LinkButton>
                                    </div>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </form>
</body>
</html>