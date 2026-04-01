using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Drawing;

public partial class admin_viewseller : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Request.QueryString["id"] == null) { Response.Redirect("sellerdetails.aspx"); return; }
        if (!IsPostBack) LoadSellerFullData(Convert.ToInt32(Request.QueryString["id"]));
    }

    private void LoadSellerFullData(int id)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"SELECT s.*, d.* FROM Sellers s LEFT JOIN SellerDetails d ON s.SellerID = d.SellerID WHERE s.SellerID = @id";
            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@id", id);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();

            if (dr.Read())
            {
                // Basic
                lblFullName.Text = dr["FullName"].ToString();
                lblEmail.Text = dr["Email"].ToString();
                lblPhone.Text = dr["Phone"].ToString();
                lblSellerCode.Text = dr["UniqueSellerCode"].ToString();
                lblCategory.Text = dr["Category"].ToString();
                lblJoinedDate.Text = Convert.ToDateTime(dr["CreatedAt"]).ToString("dd MMM yyyy");

                // New Logic
                bool selfDel = dr["CanSelfDeliver"] != DBNull.Value && Convert.ToBoolean(dr["CanSelfDeliver"]);
                lblSelfDelivery.Text = selfDel ? "YES (Self)" : "NO (Need Help)";
                lblSelfDelivery.ForeColor = selfDel ? Color.Green : Color.Red;

                bool isApproved = dr["IsApproved"] != DBNull.Value && Convert.ToBoolean(dr["IsApproved"]);
                lblApprovalStatus.Text = isApproved ? "APPROVED" : "PENDING";
                lblApprovalStatus.CssClass = isApproved ? "status-pill pill-approved" : "status-pill pill-pending";
                lblBlueTick.Visible = isApproved;

                // GPS & Docs
                lblLat.Text = dr["Latitude"].ToString();
                lblLong.Text = dr["Longitude"].ToString();
                lblShopName.Text = dr["ShopName"].ToString();
                lblAddress.Text = dr["AddressLine"].ToString();
                lblCityState.Text = dr["City"].ToString();
                lblGST.Text = dr["GSTNumber"].ToString();
                lblPAN.Text = dr["PANNumber"].ToString();
                lblBank.Text = dr["BankAccount"].ToString();
                lblIFSC.Text = dr["IFSC"].ToString(); // Error fixed!

                if (dr["ProfileImage"] != DBNull.Value) imgProfile.ImageUrl = "~/" + dr["ProfileImage"].ToString();
                if (dr["AddressProofImage"] != DBNull.Value) imgProof.ImageUrl = "~/" + dr["AddressProofImage"].ToString();
            }
        }
    }

    protected void btnApprove_Click(object sender, EventArgs e) { UpdateStatus(1, "Seller Approved!"); }
    protected void btnReject_Click(object sender, EventArgs e) { UpdateStatus(0, "Marked Pending."); }

    private void UpdateStatus(int status, string msg)
    {
        int id = Convert.ToInt32(Request.QueryString["id"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlCommand cmd = new SqlCommand("UPDATE Sellers SET IsApproved=@s WHERE SellerID=@id", con);
            cmd.Parameters.AddWithValue("@s", status);
            cmd.Parameters.AddWithValue("@id", id);
            con.Open(); cmd.ExecuteNonQuery();
        }
        lblMsg.Text = msg; LoadSellerFullData(id);
    }
}