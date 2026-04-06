using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class admin_sellerdetails : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) { LoadSellers(""); }
    }

    void LoadSellers(string searchKeyword)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
            SELECT s.SellerID, ISNULL(s.UniqueSellerCode, 'N/A') AS UniqueSellerCode, s.FullName, s.Email, s.Phone, s.Category, 
                   ISNULL(s.IsApproved, 0) AS IsApproved, ISNULL(d.ShopName, 'Not Set') AS ShopName, ISNULL(d.IsProfileComplete, 0) AS IsProfileComplete,
                   CAST(CASE WHEN ISNULL(d.IsProfileComplete, 0) = 1 THEN 100 WHEN d.ShopName IS NOT NULL AND d.GSTNumber IS NOT NULL THEN 80 WHEN d.ShopName IS NOT NULL THEN 50 WHEN d.SellerID IS NOT NULL THEN 20 ELSE 10 END AS INT) AS CompletionPercent
            FROM Sellers s
            LEFT JOIN SellerDetails d ON s.SellerID = d.SellerID
            WHERE s.FullName LIKE @search OR s.Email LIKE @search OR ISNULL(s.UniqueSellerCode, '') LIKE @search OR s.Phone LIKE @search
            ORDER BY s.SellerID DESC";

            using (SqlCommand cmd = new SqlCommand(query, con))
            {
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

    protected void btnSearch_Click(object sender, EventArgs e) { LoadSellers(txtSearch.Text.Trim()); }
    protected void btnClear_Click(object sender, EventArgs e) { txtSearch.Text = ""; LoadSellers(""); }

    protected void gvSellers_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
    {
        if (e.CommandName == "ViewSeller" || e.CommandName == "DeleteSeller")
        {
            int sellerId = Convert.ToInt32(e.CommandArgument);
            if (e.CommandName == "DeleteSeller")
            {
                using (SqlConnection con = new SqlConnection(cs))
                {
                    con.Open();
                    new SqlCommand("DELETE FROM SellerDetails WHERE SellerID=" + sellerId, con).ExecuteNonQuery();
                    new SqlCommand("DELETE FROM Sellers WHERE SellerID=" + sellerId, con).ExecuteNonQuery();
                }
                LoadSellers(txtSearch.Text.Trim());
            }
            else if (e.CommandName == "ViewSeller")
            {
                // YAHAN SE REDIRECT HOTA HAI PREMIUM PAGE PAR
                Response.Redirect("viewseller.aspx?id=" + sellerId);
            }
        }
        else if (e.CommandName == "ToggleApproval")
        {
            string[] args = e.CommandArgument.ToString().Split('|');
            int sellerId = Convert.ToInt32(args[0]);
            bool currentStatus = Convert.ToBoolean(args[1]);
            bool newStatus = !currentStatus;

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlCommand cmd = new SqlCommand("UPDATE Sellers SET IsApproved = @status WHERE SellerID = @id", con);
                cmd.Parameters.AddWithValue("@status", newStatus);
                cmd.Parameters.AddWithValue("@id", sellerId);
                cmd.ExecuteNonQuery();
            }
            LoadSellers(txtSearch.Text.Trim());
        }
    }
}