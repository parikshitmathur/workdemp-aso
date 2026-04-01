<%@ Page Title="Support | BakeLab" Language="C#" MasterPageFile="~/bakery/MasterPage.master" AutoEventWireup="true" CodeFile="complaint.aspx.cs" Inherits="bakery_complaint" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        body { background-color: #f8f9fa; }
        .card { border: none; border-radius: 15px; box-shadow: 0 4px 12px rgba(0,0,0,0.05); }
        .btn-primary { background: #ff4d6d; border: none; border-radius: 10px; padding: 10px; transition: 0.3s; }
        .btn-primary:hover { background: #ff758f; transform: translateY(-2px); }
        .complaint-item { border-left: 5px solid #ff4d6d; transition: 0.3s; }
        .complaint-item:hover { background: #fff1f3; }
        .badge-pending { background: #fff3cd; color: #856404; }
        .badge-resolved { background: #d4edda; color: #155724; }
        .badge-rejected { background: #f8d7da; color: #721c24; }
        .img-preview { width: 50px; height: 50px; object-fit: cover; border-radius: 5px; }
    </style>

    <div class="container py-5">
        <div class="row">
            <div class="col-lg-5 mb-4">
                <div class="card p-4">
                    <div class="text-center">
                        <div class="display-4 text-danger mb-2"><i class="fa fa-comment-dots"></i></div>
                        <h3 class="font-weight-bold">Raise a Complaint</h3>
                        <p class="text-muted small">Order ID: #<asp:Literal ID="litOrderID" runat="server"></asp:Literal></p>
                    </div>
                    <hr />
                    <div class="form-group">
                        <label class="font-weight-bold small">ISSUE TYPE</label>
                        <asp:DropDownList ID="ddlReason" runat="server" CssClass="form-control form-control-lg border-0 bg-light">
                            <asp:ListItem Text="Select Issue" Value=""></asp:ListItem>
                            <asp:ListItem Text="Damaged Cake" Value="Damaged"></asp:ListItem>
                            <asp:ListItem Text="Wrong Item" Value="Wrong Item"></asp:ListItem>
                            <asp:ListItem Text="Late Delivery" Value="Late"></asp:ListItem>
                            <asp:ListItem Text="Quality Issue" Value="Quality"></asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="form-group mt-3">
                        <label class="font-weight-bold small">DESCRIPTION</label>
                        <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control border-0 bg-light" placeholder="Details mein batao..."></asp:TextBox>
                    </div>
                    <div class="form-group mt-3">
                        <label class="font-weight-bold small">PHOTO PROOF</label>
                        <asp:FileUpload ID="fuProof" runat="server" CssClass="form-control-file p-2 bg-light rounded w-100" />
                    </div>
                    <asp:Button ID="btnSubmit" runat="server" Text="Send Complaint" CssClass="btn btn-primary btn-block mt-4 font-weight-bold" OnClick="btnSubmit_Click" />
                </div>
            </div>

            <div class="col-lg-7">
                <h4 class="font-weight-bold mb-4 ml-2">Complaint History</h4>
                <asp:Repeater ID="rptMyComplaints" runat="server" OnItemCommand="rptMyComplaints_ItemCommand">
                    <ItemTemplate>
                        <div class="card mb-3 complaint-item p-3">
                            <div class="d-flex justify-content-between align-items-start">
                                <div>
                                    <h6 class="font-weight-bold mb-0">Order #<%# Eval("OrderID") %></h6>
                                    <span class="small text-muted"><i class="fa fa-clock mr-1"></i><%# Eval("CreatedAt", "{0:dd MMM, hh:mm tt}") %></span>
                                </div>
                                <span class='badge p-2 badge-<%# Eval("Status").ToString().ToLower() %>'><%# Eval("Status") %></span>
                            </div>
                            <div class="mt-2 p-2 bg-light rounded small">
                                <strong>You:</strong> <%# Eval("Description") %>
                                <asp:Panel ID="Panel1" runat="server" Visible='<%# !string.IsNullOrEmpty(Eval("SellerNote").ToString()) %>' CssClass="mt-2 pt-2 border-top text-danger">
                                    <strong>Bakery:</strong> <%# Eval("SellerNote") %>
                                </asp:Panel>
                            </div>
                            <div class="mt-2 text-right">
                                <asp:LinkButton ID="btnCancel" runat="server" CommandName="CancelComp" CommandArgument='<%# Eval("ComplaintID") %>' 
                                    Visible='<%# Eval("Status").ToString() == "Pending" %>' CssClass="btn btn-sm btn-link text-danger p-0"
                                    OnClientClick="return confirm('Complaint wapas leni hai?');">Cancel Complaint</asp:LinkButton>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:PlaceHolder ID="phNoData" runat="server" Visible="false">
                    <div class="text-center py-5 text-muted">Bhai, koi shikayat nahi hai!</div>
                </asp:PlaceHolder>
            </div>
        </div>
    </div>
</asp:Content>