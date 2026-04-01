using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

public partial class admin_Reviews : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindReviews(null, null);
    }

    public void BindReviews(object sender, EventArgs e)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"SELECT PR.*, SP.ProductName, SP.ProductImage, SD.ShopName 
                             FROM ProductReviews PR
                             INNER JOIN SellerProducts SP ON PR.ProductID = SP.ProductID
                             LEFT JOIN SellerDetails SD ON SP.SellerID = SD.SellerID
                             WHERE 1=1";

            if (!string.IsNullOrEmpty(txtSearch.Text))
                query += " AND (SP.ProductName LIKE @s OR SD.ShopName LIKE @s)";

            if (ddlRating.SelectedValue != "0")
                query += " AND PR.Rating = @r";

            query += " ORDER BY PR.CreatedAt DESC";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@s", "%" + txtSearch.Text + "%");
            cmd.Parameters.AddWithValue("@r", ddlRating.SelectedValue);

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);
            rptReviews.DataSource = dt;
            rptReviews.DataBind();
            divEmpty.Visible = (dt.Rows.Count == 0);
        }
    }

    // IMAGE PATH FIX:
    public string GetImageUrl(object imgName)
    {
        if (imgName != DBNull.Value && !string.IsNullOrEmpty(imgName.ToString()))
        {
            // ResolveUrl will handle the path relative to the root
            return ResolveUrl("~/photo/" + imgName.ToString());
        }
        return ResolveUrl("~/assets/img/default-cake.png"); // Placeholder image
    }

    public string GetStars(object rating)
    {
        int r = Convert.ToInt32(rating);
        string stars = "";
        for (int i = 1; i <= 5; i++)
        {
            stars += (i <= r) ? "<i class='fas fa-star star-filled'></i>" : "<i class='far fa-star star-empty'></i>";
        }
        return stars;
    }
}