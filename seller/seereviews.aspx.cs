using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class seller_seereviews : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
        {
            Response.Redirect("~/sellerauth.aspx"); // Redirect to your login page
            return;
        }

        if (!IsPostBack)
        {
            LoadSellerReviews();
        }
    }

    private void LoadSellerReviews()
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);

        using (SqlConnection con = new SqlConnection(cs))
        {
            // JOIN query: Reviews table se data aur Products table se Name uthao
            string query = @"SELECT r.*, p.ProductName 
                            FROM ProductReviews r
                            INNER JOIN SellerProducts p ON r.ProductID = p.ProductID
                            WHERE p.SellerID = @SID
                            ORDER BY r.CreatedAt DESC";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@SID", sellerId);

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            rptReviews.DataSource = dt;
            rptReviews.DataBind();

            // Stats calculate karo summary card ke liye
            if (dt.Rows.Count > 0)
            {
                lblTotalReviews.Text = dt.Rows.Count.ToString();
                // Compute average rating
                double avg = Convert.ToDouble(dt.Compute("AVG(Rating)", ""));
                lblAvgRating.Text = avg.ToString("0.0");
            }
            else
            {
                lblTotalReviews.Text = "0";
                lblAvgRating.Text = "0.0";
            }
        }
    }

    public string GetStars(object rating)
    {
        int r = Convert.ToInt32(rating);
        string html = "";
        for (int i = 1; i <= 5; i++)
        {
            html += (i <= r)
                ? "<i class='fas fa-star star-active'></i>"
                : "<i class='fas fa-star star-inactive'></i>";
        }
        return html;
    }
}