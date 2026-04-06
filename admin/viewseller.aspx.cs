using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Drawing;

public partial class admin_viewseller : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Request.QueryString["id"] == null)
        {
            Response.Redirect("sellerdetails.aspx");
            return;
        }

        if (!IsPostBack)
        {
            int sellerId = 0;
            if (int.TryParse(Request.QueryString["id"], out sellerId))
            {
                LoadSellerFullData(sellerId);
            }
            else
            {
                Response.Redirect("sellerdetails.aspx");
            }
        }
    }

    private void LoadSellerFullData(int id)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"SELECT s.*, d.* FROM Sellers s LEFT JOIN SellerDetails d ON s.SellerID = d.SellerID WHERE s.SellerID = @id";
            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@id", id);

            try
            {
                con.Open();
                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    // Basic Details
                    lblFullName.Text = dr["FullName"].ToString();
                    lblEmail.Text = dr["Email"].ToString();
                    lblPhone.Text = dr["Phone"].ToString();
                    lblSellerCode.Text = dr["UniqueSellerCode"].ToString();
                    lblCategory.Text = dr["Category"].ToString();
                    lblJoinedDate.Text = dr["CreatedAt"] != DBNull.Value ? Convert.ToDateTime(dr["CreatedAt"]).ToString("dd MMM yyyy") : "N/A";

                    // Custom Deliver Check
                    bool selfDel = dr["CanSelfDeliver"] != DBNull.Value && Convert.ToBoolean(dr["CanSelfDeliver"]);
                    lblSelfDelivery.Text = selfDel ? "YES (Own Delivery)" : "NO (Portal Help Needed)";
                    lblSelfDelivery.ForeColor = selfDel ? Color.Green : Color.Red;

                    // Approval Status Check
                    bool isApproved = dr["IsApproved"] != DBNull.Value && Convert.ToBoolean(dr["IsApproved"]);
                    lblApprovalStatus.Text = isApproved ? "<i class='fas fa-check-circle'></i> APPROVED" : "<i class='fas fa-clock'></i> PENDING";
                    lblApprovalStatus.CssClass = isApproved ? "status-hero-badge badge-approved" : "status-hero-badge badge-pending";
                    lblBlueTick.Visible = isApproved;

                    // Address & Business
                    lblShopName.Text = dr["ShopName"] != DBNull.Value ? dr["ShopName"].ToString() : "Not Provided";
                    lblAddress.Text = dr["AddressLine"] != DBNull.Value ? dr["AddressLine"].ToString() : "Not Provided";
                    lblCityState.Text = dr["City"] != DBNull.Value ? dr["City"].ToString() : "Not Provided";

                    // Bank & Tax
                    lblGST.Text = dr["GSTNumber"] != DBNull.Value ? dr["GSTNumber"].ToString() : "N/A";
                    lblPAN.Text = dr["PANNumber"] != DBNull.Value ? dr["PANNumber"].ToString() : "N/A";
                    lblBank.Text = dr["BankAccount"] != DBNull.Value ? dr["BankAccount"].ToString() : "N/A";
                    lblIFSC.Text = dr["IFSC"] != DBNull.Value ? dr["IFSC"].ToString() : "N/A";

                    // Images
                    if (dr["ProfileImage"] != DBNull.Value && dr["ProfileImage"].ToString() != "")
                        imgProfile.ImageUrl = "~/" + dr["ProfileImage"].ToString();

                    if (dr["AddressProofImage"] != DBNull.Value && dr["AddressProofImage"].ToString() != "")
                        imgProof.ImageUrl = "~/" + dr["AddressProofImage"].ToString();
                }
                else
                {
                    Response.Redirect("sellerdetails.aspx");
                }
            }
            catch (Exception ex)
            {
                lblMsg.Text = "Error loading data: " + ex.Message;
                lblMsg.ForeColor = Color.Red;
            }
        }
    }

    protected void btnApprove_Click(object sender, EventArgs e)
    {
        UpdateStatus(1, "Seller account has been successfully approved and activated!", Color.Green);
    }

    protected void btnReject_Click(object sender, EventArgs e)
    {
        UpdateStatus(0, "Seller account is now marked as Pending / On Hold.", Color.Red);
    }

    private void UpdateStatus(int status, string msg, Color color)
    {
        int id = 0;
        if (int.TryParse(Request.QueryString["id"], out id))
        {
            try
            {
                using (SqlConnection con = new SqlConnection(cs))
                {
                    SqlCommand cmd = new SqlCommand("UPDATE Sellers SET IsApproved=@s WHERE SellerID=@id", con);
                    cmd.Parameters.AddWithValue("@s", status);
                    cmd.Parameters.AddWithValue("@id", id);
                    con.Open();
                    cmd.ExecuteNonQuery();
                }
                lblMsg.Text = msg;
                lblMsg.ForeColor = color;

                // Refresh the data on screen
                LoadSellerFullData(id);
            }
            catch (Exception ex)
            {
                lblMsg.Text = "Failed to update status: " + ex.Message;
                lblMsg.ForeColor = Color.Red;
            }
        }
    }
}