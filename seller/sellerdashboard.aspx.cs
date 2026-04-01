using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
using System.Web.Services;

public partial class seller_sellerdashboard : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    private int SellerID
    {
        get { return Session["SellerID"] != null ? Convert.ToInt32(Session["SellerID"]) : 0; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
        {
            Response.Redirect("~/seller/sellerauth.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadDashboardStats();
            LoadRecentOrders();
        }
    }

    // 🔥 DYNAMIC STATS LOADER (New, Pending, Delivered & Cancelled)
    private void LoadDashboardStats()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
                SELECT COUNT(*) FROM SellerProducts WHERE SellerID = @Sid;
                
                SELECT COUNT(*) FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.OrderStatus = 'Placed';
                
                SELECT COUNT(*) FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.OrderStatus IN ('Accepted', 'Preparing', 'Out for Delivery');
                
                SELECT COUNT(*) FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.OrderStatus = 'Delivered';

                -- 🔥 NAYA LOGIC: Cancelled Orders ka count nikalne ke liye
                SELECT COUNT(*) FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.OrderStatus = 'Cancelled';

                SELECT ISNULL(SUM(Price * Quantity), 0) FROM SellerProducts WHERE SellerID = @Sid;

                SELECT ISNULL(CAST(AVG(CAST(Rating AS FLOAT)) AS DECIMAL(2,1)), 0.0) 
                FROM ProductReviews pr
                INNER JOIN SellerProducts sp ON pr.ProductID = sp.ProductID
                WHERE sp.SellerID = @Sid;
            ";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@Sid", SellerID);
            con.Open();

            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                if (dr.Read()) lblTotalProducts.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblNewOrders.Text = dr[0].ToString(); // Placed

                dr.NextResult();
                if (dr.Read()) lblPendingOrders.Text = dr[0].ToString(); // Accepted/Preparing

                dr.NextResult();
                if (dr.Read()) lblDeliveredOrders.Text = dr[0].ToString(); // Delivered

                // 🔥 NAYA LABEL: Cancelled Orders yahan bind hoga
                dr.NextResult();
                if (dr.Read()) lblCancelledOrders.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblTotalValue.Text = Convert.ToDecimal(dr[0]).ToString("N0");

                dr.NextResult();
                if (dr.Read()) lblAvgRating.Text = Convert.ToDecimal(dr[0]).ToString("0.0");
            }
        }
    }

    private void LoadRecentOrders()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"
                SELECT TOP 5 o.OrderID, o.CustomerName, (oi.Price * oi.Quantity) as FinalGrandTotal, o.OrderStatus, o.CreatedAt
                FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid
                ORDER BY o.OrderID DESC
            ";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@Sid", SellerID);

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvRecentOrders.DataSource = dt;
            gvRecentOrders.DataBind();
        }
    }

    // API for Chart... (Keep your existing GetOrderChartData method here)
    // 🔹 AJAX WebMethod for CIRCLE Chart Data
    [WebMethod]
    public static object GetOrderChartData(int days = 7)
    {
        var result = new { labels = new List<string>(), data = new List<int>() };
        string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

        int sellerId = 0;
        if (System.Web.HttpContext.Current.Session["SellerID"] != null)
        {
            sellerId = Convert.ToInt32(System.Web.HttpContext.Current.Session["SellerID"]);
        }

        if (sellerId == 0) return result;

        using (SqlConnection con = new SqlConnection(cs))
        {
            // 🔥 NAYA QUERY: Ab hum Status ke hisaab se order gin rahe hain (% nikalne ke liye)
            string query = @"
                SELECT o.OrderStatus as StatusLabel, COUNT(*) as OrderCount
                FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid 
                AND o.CreatedAt >= DATEADD(day, -@Days, GETDATE())
                GROUP BY o.OrderStatus
                ORDER BY OrderCount DESC
            ";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@Sid", sellerId);
            cmd.Parameters.AddWithValue("@Days", days);
            con.Open();

            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                result.labels.Add(dr["StatusLabel"].ToString());
                result.data.Add(Convert.ToInt32(dr["OrderCount"]));
            }
        }
        return result;
    }

    // UI Helpers
    protected string GetStatusChip(string status)
    {
        if (string.IsNullOrEmpty(status)) return "<span class='slr-status-chip'>Unknown</span>";
        string s = status.ToLower();
        string cssClass = "";

        if (s == "placed") cssClass = "slr-status-placed";
        else if (s == "accepted" || s == "preparing" || s == "out for delivery") cssClass = "slr-status-pending";
        else if (s == "delivered") cssClass = "slr-status-delivered";
        else if (s == "cancelled") cssClass = "slr-status-cancelled";

        return "<span class='slr-status-chip " + cssClass + "'>" + status + "</span>";
    }

    protected string GetInitials(object nameObj)
    {
        string name = nameObj != null ? nameObj.ToString() : "U";
        if (string.IsNullOrWhiteSpace(name)) return "U";
        string[] parts = name.Trim().Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
        if (parts.Length == 1) return parts[0].Substring(0, 1).ToUpper();
        return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpper();
    }
}