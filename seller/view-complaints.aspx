<%@ Page Title="Manage Complaints" Language="C#" MasterPageFile="~/seller/seller.master" AutoEventWireup="true" CodeFile="view-complaints.aspx.cs" Inherits="seller_view_complaints" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .admin-card { border-radius: 15px; border: none; transition: 0.3s; }
        .admin-card:hover { transform: scale(1.005); box-shadow: 0 10px 20px rgba(0,0,0,0.1); }
        .img-admin { width: 60px; height: 60px; border-radius: 10px; object-fit: cover; border: 2px solid #eee; }
        .modal-content { border-radius: 20px; border: none; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid py-4">
        <h2 class="font-weight-bold mb-4 text-dark"><i class="fa fa-exclamation-circle text-danger mr-2"></i>Customer Issues</h2>
        
        <div class="row">
            <asp:Repeater ID="rptComplaints" runat="server" OnItemCommand="rptComplaints_ItemCommand">
                <ItemTemplate>
                    <div class="col-xl-6 col-lg-12 mb-3">
                        <div class="card admin-card p-3 shadow-sm">
                            <div class="row no-gutters">
                                <div class="col-sm-2 text-center">
                                    <a href='../assets/img/complaints/<%# Eval("ProofImage") %>' target="_blank">
                                        <img src='../assets/img/complaints/<%# Eval("ProofImage") %>' class="img-admin" onerror="this.src='https://via.placeholder.com/60?text=No+Img'" />
                                    </a>
                                </div>
                                <div class="col-sm-7 pl-3">
                                    <h6 class="font-weight-bold mb-0">Order #<%# Eval("OrderID") %> <span class="badge badge-pill badge-danger ml-2"><%# Eval("Reason") %></span></h6>
                                    <p class="small text-muted mt-1 mb-0"><%# Eval("Description") %></p>
                                    <small class="text-primary font-weight-bold"><%# Eval("CreatedAt", "{0:f}") %></small>
                                </div>
                                <div class="col-sm-3 text-right">
                                    <asp:LinkButton ID="btnResolve" runat="server" CommandName="Resolve" CommandArgument='<%# Eval("ComplaintID") %>' 
                                        CssClass="btn btn-sm btn-success btn-block rounded-pill mb-1" Visible='<%# Eval("Status").ToString() == "Pending" %>'>Resolve</asp:LinkButton>
                                    
                                    <button type="button" class="btn btn-sm btn-outline-danger btn-block rounded-pill" 
                                        onclick="openRejectModal('<%# Eval("ComplaintID") %>')" 
                                        <%# Eval("Status").ToString() != "Pending" ? "style='display:none;'" : "" %>>Reject</button>

                                    <span class="badge p-2 badge-<%# Eval("Status").ToString().ToLower() %> w-100" 
                                        <%# Eval("Status").ToString() == "Pending" ? "style='display:none;'" : "" %>><%# Eval("Status") %></span>
                                </div>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <div class="modal fade" id="rejectModal" tabindex="-1">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content shadow-lg p-3">
                    <div class="modal-header border-0">
                        <h5 class="modal-title font-weight-bold">Reject Complaint</h5>
                    </div>
                    <div class="modal-body">
                        <asp:HiddenField ID="hfComplaintID" runat="server" />
                        <p class="text-muted small">Customer ko rejection ka reason batao:</p>
                        <asp:TextBox ID="txtRejectReason" runat="server" CssClass="form-control rounded-pill px-3" placeholder="Ex: Proof unclear or Fake complaint"></asp:TextBox>
                    </div>
                    <div class="modal-footer border-0">
                        <button type="button" class="btn btn-light" data-dismiss="modal">Close</button>
                        <asp:Button ID="btnConfirmReject" runat="server" Text="Confirm Reject" CssClass="btn btn-danger rounded-pill px-4" OnClick="btnConfirmReject_Click" />
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        function openRejectModal(id) {
            document.getElementById('<%= hfComplaintID.ClientID %>').value = id;
            $('#rejectModal').modal('show');
        }
    </script>
</asp:Content>