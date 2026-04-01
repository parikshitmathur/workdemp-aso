using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
// --- YE 3 LINE ADD KARNA ZAROORI HAI ---
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class deliverysettings : System.Web.UI.Page
{
    // Connection string ko define bhi karna padega
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
        {
            Response.Redirect("sellerauth.aspx"); // Seller login check
        }
    }

    protected void btnSaveSettings_Click(object sender, EventArgs e)
    {
        try
        {
            int sid = Convert.ToInt32(Session["SellerID"]);
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = "UPDATE SellerDetails SET IsDeliveryActive=@act, DeliveryRadius=@rad, DeliveryCharge=@chg WHERE SellerID=@sid";
                SqlCommand cmd = new SqlCommand(q, con);

                // Data conversion aur Parameters
                cmd.Parameters.AddWithValue("@act", ddlStatus.SelectedValue);
                cmd.Parameters.AddWithValue("@rad", string.IsNullOrEmpty(txtRadius.Text) ? "0" : txtRadius.Text);
                cmd.Parameters.AddWithValue("@chg", string.IsNullOrEmpty(txtCharge.Text) ? "0" : txtCharge.Text);
                cmd.Parameters.AddWithValue("@sid", sid);

                con.Open();
                cmd.ExecuteNonQuery();

                lblMsg.Text = "Settings Updated Successfully! ✅";
                lblMsg.ForeColor = System.Drawing.Color.Green;
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Error: " + ex.Message;
            lblMsg.ForeColor = System.Drawing.Color.Red;
        }
    }
}