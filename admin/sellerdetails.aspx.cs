using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class admin_sellerdetails : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            // Pehli baar aane par saare sellers dikhao
            LoadSellers("");
        }
    }

    // Is function me filter wala logic fix kar diya hai
    void LoadSellers(string searchKeyword)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            // Search string ke basis par filter chalega
            string query = @"
                SELECT s.SellerID, 
                       s.UniqueSellerCode, 
                       s.FullName, 
                       s.Email, 
                       s.Phone, 
                       s.Category, 
                       ISNULL(d.CompletionPercent, 0) AS CompletionPercent, 
                       ISNULL(d.IsProfileComplete, 0) AS IsProfileComplete
                FROM Sellers s
                LEFT JOIN SellerDetails d ON s.SellerID = d.SellerID
                WHERE s.FullName LIKE @search 
                   OR s.Email LIKE @search 
                   OR s.UniqueSellerCode LIKE @search
                ORDER BY s.SellerID DESC";

            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                // SQL Injection se bachne ke liye parameter use kiya
                cmd.Parameters.AddWithValue("@search", "%" + searchKeyword + "%");
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvSellers.DataSource = dt;
                    gvSellers.DataBind();
                }
            }
        }
    }

    // Search button click hone par
    protected void btnSearch_Click(object sender, EventArgs e)
    {
        LoadSellers(txtSearch.Text.Trim());
    }

    // Clear filter
    protected void btnClear_Click(object sender, EventArgs e)
    {
        txtSearch.Text = "";
        LoadSellers("");
    }

    // Gridview ke buttons ka logic (View / Delete)
    protected void gvSellers_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
    {
        // Agar CommandArgument me ID hai, toh usko pehle nikal lo
        if (e.CommandName == "ViewSeller" || e.CommandName == "DeleteSeller")
        {
            int sellerId = Convert.ToInt32(e.CommandArgument);

            if (e.CommandName == "DeleteSeller")
            {
                using (SqlConnection con = new SqlConnection(cs))
                {
                    con.Open();

                    // Pehle SellerDetails (Child) udaana padega, warna FK Error dega
                    SqlCommand del1 = new SqlCommand("DELETE FROM SellerDetails WHERE SellerID=@id", con);
                    del1.Parameters.AddWithValue("@id", sellerId);
                    del1.ExecuteNonQuery();

                    // Phir Main Seller uda do
                    SqlCommand del2 = new SqlCommand("DELETE FROM Sellers WHERE SellerID=@id", con);
                    del2.Parameters.AddWithValue("@id", sellerId);
                    del2.ExecuteNonQuery();
                }

                // Delete hone ke baad list ko update karo (current search ke hisaab se)
                LoadSellers(txtSearch.Text.Trim());
            }
            else if (e.CommandName == "ViewSeller")
            {
                // Seedha dashboard wale premium page par bhej do
                Response.Redirect("viewseller.aspx?id=" + sellerId);
            }
        }
    }
}