using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class admin_reports : System.Web.UI.Page
{
    string connStr = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
  

        if (!IsPostBack)
        {
            BindBakeryStats();
            BindProductStats();
        }
    }

    private void BindBakeryStats()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            // Joins Seller and Reviews to find performance
            string query = @"SELECT sd.ShopName, 
                             ISNULL(AVG(CAST(r.Rating AS FLOAT)), 0) as AvgRating, 
                             COUNT(r.ReviewID) as TotalReviews
                             FROM SellerDetails sd
                             LEFT JOIN SellerProducts p ON sd.SellerID = p.SellerID
                             LEFT JOIN ProductReviews r ON p.ProductID = r.ProductID
                             GROUP BY sd.ShopName
                             ORDER BY AvgRating DESC";

            SqlDataAdapter sda = new SqlDataAdapter(query, conn);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvBakeries.DataSource = dt;
            gvBakeries.DataBind();
        }
    }

    private void BindProductStats()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            // Best Products by customer feedback
            string query = @"SELECT p.ProductName, sd.ShopName, 
                             ISNULL(AVG(CAST(r.Rating AS FLOAT)), 0) as Rating
                             FROM SellerProducts p
                             INNER JOIN SellerDetails sd ON p.SellerID = sd.SellerID
                             LEFT JOIN ProductReviews r ON p.ProductID = r.ProductID
                             GROUP BY p.ProductName, sd.ShopName
                             ORDER BY Rating DESC";

            SqlDataAdapter sda = new SqlDataAdapter(query, conn);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvProducts.DataSource = dt;
            gvProducts.DataBind();
        }
    }
}