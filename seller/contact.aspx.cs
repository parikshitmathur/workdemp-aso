using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;

public partial class seller_Contact : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
        {
            Response.Redirect("~/login.aspx");
        }

        if (!IsPostBack)
        {
            LoadBusinessDetails();
        }
    }

    private void LoadBusinessDetails()
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);

        using (SqlConnection con = new SqlConnection(cs))
        {
            // Sellers aur SellerDetails ko join karke data fetch kar rahe hain
            string query = @"SELECT * FROM SellerDetails WHERE SellerID = @ID";
            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@ID", sellerId);

            con.Open();
            SqlDataReader rdr = cmd.ExecuteReader();
            if (rdr.Read())
            {
                txtShopName.Text = rdr["ShopName"].ToString();
                txtGST.Text = rdr["GSTNumber"].ToString();
                txtTagline.Text = rdr["Tagline"].ToString();
                txtExperience.Text = rdr["YearsExperience"].ToString();
                txtDesc.Text = rdr["BusinessDescription"].ToString();
                txtInsta.Text = rdr["InstagramHandle"].ToString();
                txtWhatsapp.Text = rdr["WhatsAppNumber"].ToString();

                chkDelivery.Checked = rdr["HasFreeDelivery"] != DBNull.Value && Convert.ToBoolean(rdr["HasFreeDelivery"]);
                chkEggless.Checked = rdr["IsEggless"] != DBNull.Value && Convert.ToBoolean(rdr["IsEggless"]);
                chkMidnight.Checked = rdr["HasMidnightDelivery"] != DBNull.Value && Convert.ToBoolean(rdr["HasMidnightDelivery"]);
                chkCustom.Checked = rdr["HasCustomCakes"] != DBNull.Value && Convert.ToBoolean(rdr["HasCustomCakes"]);
            }
        }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);

        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"UPDATE SellerDetails SET 
                            ShopName = @Name, GSTNumber = @GST, Tagline = @Tag, 
                            YearsExperience = @Exp, BusinessDescription = @Desc,
                            HasFreeDelivery = @Del, IsEggless = @Egg, 
                            HasMidnightDelivery = @Mid, HasCustomCakes = @Custom,
                            InstagramHandle = @Insta, WhatsAppNumber = @WA
                            WHERE SellerID = @ID";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@Name", txtShopName.Text.Trim());
            cmd.Parameters.AddWithValue("@GST", txtGST.Text.Trim());
            cmd.Parameters.AddWithValue("@Tag", txtTagline.Text.Trim());
            cmd.Parameters.AddWithValue("@Exp", txtExperience.Text.Trim());
            cmd.Parameters.AddWithValue("@Desc", txtDesc.Text.Trim());
            cmd.Parameters.AddWithValue("@Del", chkDelivery.Checked);
            cmd.Parameters.AddWithValue("@Egg", chkEggless.Checked);
            cmd.Parameters.AddWithValue("@Mid", chkMidnight.Checked);
            cmd.Parameters.AddWithValue("@Custom", chkCustom.Checked);
            cmd.Parameters.AddWithValue("@Insta", txtInsta.Text.Trim());
            cmd.Parameters.AddWithValue("@WA", txtWhatsapp.Text.Trim());
            cmd.Parameters.AddWithValue("@ID", sellerId);

            con.Open();
            int rows = cmd.ExecuteNonQuery();

            if (rows > 0)
            {
                // JavaScript Alert for Success
                ScriptManager.RegisterStartupScript(this, GetType(), "showalert", "alert('Business Identity Updated Successfully!');", true);
            }
        }
    }
}