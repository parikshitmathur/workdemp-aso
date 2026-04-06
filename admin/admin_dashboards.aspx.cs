using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
using System.Web.Script.Serialization;

public partial class admin_dashboards : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    // JS mein chart render karne ke liye variables
    public string ChartLabels = "[]";
    public string ChartData = "[]";

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            // Admin Check Yahan Laga Lena agar Login Page hai toh (e.g. Session Check)

            // First time page load pe filter ka data load karega
            LoadDashboardData();
        }
    }

    // Dropdown (Filter) change hone pe ye call hoga
    protected void ddlDateFilter_SelectedIndexChanged(object sender, EventArgs e)
    {
        if (ddlDateFilter.SelectedValue == "Custom")
        {
            pnlCustomDate.Visible = true; // Agar user Custom Date select kare toh TextBox dikhao
        }
        else
        {
            pnlCustomDate.Visible = false; // Baki filters mein textboxes chupado
            LoadDashboardData();
        }
    }

    // Custom Dates daal kar Apply Button dabane pe
    protected void btnFilter_Click(object sender, EventArgs e)
    {
        LoadDashboardData();
    }

    // Main Function jo filter ke hisab se StartDate aur EndDate nikalega
    private void LoadDashboardData()
    {
        DateTime startDate = new DateTime(2000, 1, 1);
        DateTime endDate = DateTime.Now.AddDays(1); // Future buffer for accurate time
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
                // YAHAN FIX KIYA HAI: Variables ko TryParse se pehle declare kar diya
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

        // Sab jagah Dates bhej do data lane ke liye
        FetchAdminStats(startDate, endDate);
        LoadTopSellers(startDate, endDate);
        LoadAllPortalOrders(startDate, endDate);
        PrepareCircleChartData(startDate, endDate);
    }

    // 1. 4 Bade Dabbe (Top Stats) - with date parameters
    private void FetchAdminStats(DateTime startDate, DateTime endDate)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
                -- Total Revenue (Sirf Delivered Orders ka paisa us date range me)
                SELECT ISNULL(SUM(FinalGrandTotal),0) FROM Orders WHERE OrderStatus = 'Delivered' AND CreatedAt >= @StartDate AND CreatedAt <= @EndDate;
                
                -- Total Orders
                SELECT COUNT(*) FROM Orders WHERE CreatedAt >= @StartDate AND CreatedAt <= @EndDate;
                
                -- Active Sellers (Ye fix rahega, overall kitne active sellers hain portal pe)
                SELECT COUNT(*) FROM Sellers WHERE IsApproved = 1;
                
                -- Cancelled Orders
                SELECT COUNT(*) FROM Orders WHERE OrderStatus = 'Cancelled' AND CreatedAt >= @StartDate AND CreatedAt <= @EndDate;
            ";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@StartDate", startDate);
            cmd.Parameters.AddWithValue("@EndDate", endDate);

            con.Open();
            using (SqlDataReader dr = cmd.ExecuteReader())
            {
                if (dr.Read()) lblRevenue.Text = Convert.ToDecimal(dr[0]).ToString("N0");

                dr.NextResult();
                if (dr.Read()) lblTotalOrders.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblActiveSellers.Text = dr[0].ToString();

                dr.NextResult();
                if (dr.Read()) lblCancelled.Text = dr[0].ToString();
            }
        }
    }

    // 2. Kis Bakery ne kitna becha aur kitne cancel kiye
    private void LoadTopSellers(DateTime startDate, DateTime endDate)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"
                SELECT TOP 10 
                    ISNULL(sd.ShopName, 'Unknown Bakery') as ShopName, 
                    COUNT(DISTINCT o.OrderID) as TotalOrders,
                    SUM(CASE WHEN o.OrderStatus = 'Delivered' THEN (oi.Price * oi.Quantity) ELSE 0 END) as Revenue,
                    SUM(CASE WHEN o.OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) as CancelledCount
                FROM Orders o
                INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                LEFT JOIN SellerDetails sd ON oi.SellerID = sd.SellerID
                WHERE o.CreatedAt >= @StartDate AND o.CreatedAt <= @EndDate
                GROUP BY sd.ShopName
                ORDER BY Revenue DESC, TotalOrders DESC
            ";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@StartDate", startDate);
            cmd.Parameters.AddWithValue("@EndDate", endDate);

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvTopSellers.DataSource = dt;
            gvTopSellers.DataBind();
        }
    }

    // 3. Poore portal ke orders (Bakery name ke sath)
    private void LoadAllPortalOrders(DateTime startDate, DateTime endDate)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"
                SELECT TOP 15 
                    o.OrderID, 
                    o.CustomerName, 
                    o.FinalGrandTotal, 
                    o.OrderStatus,
                    ISNULL((SELECT TOP 1 ShopName FROM SellerDetails sd INNER JOIN OrderItems oi ON sd.SellerID = oi.SellerID WHERE oi.OrderID = o.OrderID), 'Mixed/Unknown') as ShopName
                FROM Orders o
                WHERE o.CreatedAt >= @StartDate AND o.CreatedAt <= @EndDate
                ORDER BY o.CreatedAt DESC
            ";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@StartDate", startDate);
            cmd.Parameters.AddWithValue("@EndDate", endDate);

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvAllOrders.DataSource = dt;
            gvAllOrders.DataBind();
        }
    }

    // 4. Circle Chart ka Data 
    private void PrepareCircleChartData(DateTime startDate, DateTime endDate)
    {
        List<string> labels = new List<string>();
        List<int> data = new List<int>();

        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"
                SELECT OrderStatus, COUNT(*) as StatusCount 
                FROM Orders 
                WHERE CreatedAt >= @StartDate AND CreatedAt <= @EndDate
                GROUP BY OrderStatus
                ORDER BY StatusCount DESC
            ";

            SqlCommand cmd = new SqlCommand(q, con);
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

    // UI Helper: Status Badges
    protected string GetStatusBadge(string status)
    {
        if (string.IsNullOrEmpty(status)) return "<span class='bky-status-badge'>Unknown</span>";
        string s = status.ToLower();

        if (s == "placed") return "<span class='bky-status-badge bky-status-placed'>New Order</span>";
        if (s == "cancelled") return "<span class='bky-status-badge bky-status-cancelled'>Cancelled</span>";
        if (s == "delivered") return "<span class='bky-status-badge bky-status-delivered'>Delivered</span>";

        // Preparing, Accepted, Out for delivery
        return "<span class='bky-status-badge bky-status-pending'>" + status + "</span>";
    }

    // UI Helper: Name Initials
    protected string GetInitials(string name)
    {
        if (string.IsNullOrWhiteSpace(name)) return "U";
        var parts = name.Trim().Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
        if (parts.Length == 1) return parts[0].Substring(0, 1).ToUpper();
        return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpper();
    }
}