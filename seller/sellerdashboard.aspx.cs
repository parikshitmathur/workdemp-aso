using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
using System.Web.Script.Serialization;

public partial class seller_sellerdashboard : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    // JS mein chart render karne ke liye variables
    public string ChartLabels = "[]";
    public string ChartData = "[]";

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
            // Pehli baar load hone pe "Today" ka data dikhayega
            LoadDashboardData();
        }
    }

    // Dropdown change hone pe
    protected void ddlDateFilter_SelectedIndexChanged(object sender, EventArgs e)
    {
        if (ddlDateFilter.SelectedValue == "Custom")
        {
            pnlCustomDate.Visible = true;
        }
        else
        {
            pnlCustomDate.Visible = false;
            LoadDashboardData();
        }
    }

    // Custom Apply filter
    protected void btnFilter_Click(object sender, EventArgs e)
    {
        LoadDashboardData();
    }

    // Main function to calculate dates
    private void LoadDashboardData()
    {
        DateTime startDate = new DateTime(2000, 1, 1);
        DateTime endDate = DateTime.Now.AddDays(1);
        DateTime now = DateTime.Now;

        switch (ddlDateFilter.SelectedValue)
        {
            case "Today":
                startDate = now.Date;
                endDate = now.Date.AddDays(1).AddSeconds(-1);
                break;
            case "Yesterday":
                startDate = now.Date.AddDays(-1);
                endDate = startDate.AddDays(1).AddSeconds(-1);
                break;
            case "ThisWeek":
                int diff = (7 + (now.DayOfWeek - DayOfWeek.Monday)) % 7;
                startDate = now.AddDays(-1 * diff).Date;
                endDate = now.Date.AddDays(1).AddSeconds(-1);
                break;
            case "ThisMonth":
                startDate = new DateTime(now.Year, now.Month, 1);
                endDate = startDate.AddMonths(1).AddSeconds(-1);
                break;
            case "Custom":
                DateTime fd;
                DateTime td;

                if (DateTime.TryParse(txtFromDate.Text, out fd) && DateTime.TryParse(txtToDate.Text, out td))
                {
                    startDate = fd.Date;
                    endDate = td.Date.AddDays(1).AddSeconds(-1);
                }
                break;
            case "AllTime":
            default:
                startDate = new DateTime(2000, 1, 1);
                endDate = now.AddDays(1);
                break;
        }

        LoadDashboardStats(startDate, endDate);
        LoadRecentOrders(startDate, endDate);
        PrepareCircleChartData(startDate, endDate);
    }

    private void LoadDashboardStats(DateTime startDate, DateTime endDate)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
                -- 1. Total Products (All-time inventory, no date filter needed)
                SELECT COUNT(*) FROM SellerProducts WHERE SellerID = @Sid;
                
                -- 2. New Orders (Placed) within Date Range
                SELECT COUNT(*) FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.OrderStatus = 'Placed' AND o.CreatedAt >= @StartDate AND o.CreatedAt <= @EndDate;
                
                -- 3. Pending Orders (Accepted, Preparing, Out for Delivery)
                SELECT COUNT(*) FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.OrderStatus IN ('Accepted', 'Preparing', 'Out for Delivery') AND o.CreatedAt >= @StartDate AND o.CreatedAt <= @EndDate;
                
                -- 4. Delivered Orders
                SELECT COUNT(*) FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.OrderStatus = 'Delivered' AND o.CreatedAt >= @StartDate AND o.CreatedAt <= @EndDate;

                -- 5. Cancelled Orders
                SELECT COUNT(*) FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.OrderStatus = 'Cancelled' AND o.CreatedAt >= @StartDate AND o.CreatedAt <= @EndDate;

                -- 6. Inventory Value (Current Stock, All-Time)
                SELECT ISNULL(SUM(Price * Quantity), 0) FROM SellerProducts WHERE SellerID = @Sid;

                -- 7. Avg Rating (Overall Rating, All-Time)
                SELECT ISNULL(CAST(AVG(CAST(Rating AS FLOAT)) AS DECIMAL(2,1)), 0.0) 
                FROM ProductReviews pr
                INNER JOIN SellerProducts sp ON pr.ProductID = sp.ProductID
                WHERE sp.SellerID = @Sid;
            ";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@Sid", SellerID);
            cmd.Parameters.AddWithValue("@StartDate", startDate);
            cmd.Parameters.AddWithValue("@EndDate", endDate);
            con.Open();

            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                if (dr.Read()) lblTotalProducts.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblNewOrders.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblPendingOrders.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblDeliveredOrders.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblCancelledOrders.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblTotalValue.Text = Convert.ToDecimal(dr[0]).ToString("N0");

                dr.NextResult();
                if (dr.Read()) lblAvgRating.Text = Convert.ToDecimal(dr[0]).ToString("0.0");
            }
        }
    }

    private void LoadRecentOrders(DateTime startDate, DateTime endDate)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"
                SELECT TOP 10 o.OrderID, o.CustomerName, (oi.Price * oi.Quantity) as FinalGrandTotal, o.OrderStatus, o.CreatedAt
                FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.CreatedAt >= @StartDate AND o.CreatedAt <= @EndDate
                ORDER BY o.OrderID DESC
            ";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@Sid", SellerID);
            cmd.Parameters.AddWithValue("@StartDate", startDate);
            cmd.Parameters.AddWithValue("@EndDate", endDate);

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvRecentOrders.DataSource = dt;
            gvRecentOrders.DataBind();
        }
    }

    private void PrepareCircleChartData(DateTime startDate, DateTime endDate)
    {
        List<string> labels = new List<string>();
        List<int> data = new List<int>();

        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"
                SELECT o.OrderStatus, COUNT(*) as StatusCount 
                FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                WHERE oi.SellerID = @Sid AND o.CreatedAt >= @StartDate AND o.CreatedAt <= @EndDate
                GROUP BY o.OrderStatus
                ORDER BY StatusCount DESC
            ";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@Sid", SellerID);
            cmd.Parameters.AddWithValue("@StartDate", startDate);
            cmd.Parameters.AddWithValue("@EndDate", endDate);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();

            while (dr.Read())
            {
                labels.Add(dr["OrderStatus"].ToString());
                data.Add(Convert.ToInt32(dr["StatusCount"]));
            }
        }

        JavaScriptSerializer js = new JavaScriptSerializer();
        ChartLabels = js.Serialize(labels);
        ChartData = js.Serialize(data);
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