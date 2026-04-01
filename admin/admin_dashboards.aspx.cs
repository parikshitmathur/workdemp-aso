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
            // Admin Check Yahan Laga Lena agar Login Page hai toh

            FetchAdminStats();
            LoadTopSellers();
            LoadAllPortalOrders();
            PrepareCircleChartData();
        }
    }

    // 1. 4 Bade Dabbe (Top Stats)
    private void FetchAdminStats()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
                -- Total Revenue (Sirf Delivered Orders ka paisa)
                SELECT ISNULL(SUM(FinalGrandTotal),0) FROM Orders WHERE OrderStatus = 'Delivered';
                
                -- Total Orders
                SELECT COUNT(*) FROM Orders;
                
                -- Active Sellers (Jo block nahi hain)
                SELECT COUNT(*) FROM Sellers WHERE IsApproved = 1;
                
                -- Cancelled Orders
                SELECT COUNT(*) FROM Orders WHERE OrderStatus = 'Cancelled';
            ";

            SqlCommand cmd = new SqlCommand(query, con);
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
    private void LoadTopSellers()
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
                GROUP BY sd.ShopName
                ORDER BY Revenue DESC, TotalOrders DESC
            ";

            SqlDataAdapter sda = new SqlDataAdapter(q, con);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvTopSellers.DataSource = dt;
            gvTopSellers.DataBind();
        }
    }

    // 3. Poore portal ke recent orders (Bakery name ke sath)
    private void LoadAllPortalOrders()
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
                ORDER BY o.CreatedAt DESC
            ";

            SqlDataAdapter sda = new SqlDataAdapter(q, con);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvAllOrders.DataSource = dt;
            gvAllOrders.DataBind();
        }
    }

    // 4. Circle Chart ka Data (Percentage ke liye Status Grouping)
    private void PrepareCircleChartData()
    {
        List<string> labels = new List<string>();
        List<int> data = new List<int>();

        using (SqlConnection con = new SqlConnection(cs))
        {
            // Pura Data Status ke hisaab se count karega
            string q = @"
                SELECT OrderStatus, COUNT(*) as StatusCount 
                FROM Orders 
                GROUP BY OrderStatus
                ORDER BY StatusCount DESC
            ";

            SqlCommand cmd = new SqlCommand(q, con);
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