using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

public partial class seller_organizer_orgdashboard : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    // Seller ID nikaalne ka safe tareeka (.NET 4.0 compatible)
    private int SellerID
    {
        get { return Session["SellerID"] != null ? Convert.ToInt32(Session["SellerID"]) : 0; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        // 1. Security Check (Fixed Null Check for .NET 4.0)
        if (Session["SellerID"] == null || Session["UserType"] == null || Session["UserType"].ToString() != "Organizer")
        {
            Response.Redirect("~/seller/organizer/orglogin.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadOrganizerInfo();
            LoadDashboardStats();
            LoadRecentBookings();
        }
    }

    private void LoadOrganizerInfo()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = "SELECT FullName FROM Sellers WHERE SellerID = @Sid";
            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@Sid", SellerID);
            con.Open();
            object name = cmd.ExecuteScalar();
            if (name != null) lblOrgName.Text = name.ToString();
        }
        lblDate.Text = DateTime.Now.ToString("ddd, dd MMM yyyy");
    }

    private void LoadDashboardStats()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
                SELECT 
                (SELECT COUNT(*) FROM CustomCakeRequests WHERE SellerID = @Sid AND Status = 'Pending') AS NewInquiries,
                (SELECT COUNT(*) FROM CustomCakeRequests WHERE SellerID = @Sid AND Status = 'Confirmed') AS ActiveEvents,
                (SELECT COUNT(*) FROM Orders o INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID WHERE oi.SellerID = @Sid AND o.OrderStatus IN ('Placed', 'Pending')) AS PendingTasks,
                (SELECT ISNULL(SUM(o.FinalGrandTotal), 0) FROM Orders o INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID WHERE oi.SellerID = @Sid AND o.OrderStatus = 'Delivered') AS Revenue";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@Sid", SellerID);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();

            if (dr.Read())
            {
                lblNewInquiries.Text = dr["NewInquiries"].ToString();
                lblActiveEvents.Text = dr["ActiveEvents"].ToString();
                lblPendingTasks.Text = dr["PendingTasks"].ToString();

                decimal rev = Convert.ToDecimal(dr["Revenue"]);
                lblTotalRevenue.Text = rev.ToString("N0");
            }
            dr.Close();
        }
    }

    private void LoadRecentBookings()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            // Yahan 'RequestType AS EventType' likhna zaroori hai 
            // aur 'sd.City AS EventLocation' bhi add karna hai
            string query = @"
            SELECT TOP 5 
                c.RequestID, 
                c.RequestType AS EventType, 
                c.CustomerName, 
                c.Status, 
                c.CreatedAt AS EventDate,
                ISNULL(sd.City, 'N/A') AS EventLocation
            FROM CustomCakeRequests c
            LEFT JOIN SellerDetails sd ON c.SellerID = sd.SellerID
            WHERE c.SellerID = @Sid 
            ORDER BY c.CreatedAt DESC";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@Sid", SellerID);

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvRecentBookings.DataSource = dt;
            gvRecentBookings.DataBind();
        }
    }

    // 🔹 Fixes the CS1061 Error (RowDataBound Event)
    protected void gvRecentBookings_RowDataBound(object sender, GridViewRowEventArgs e)
    {
        if (e.Row.RowType == DataControlRowType.DataRow)
        {
            // Adding dynamic hover effects
            e.Row.Attributes["onmouseover"] = "this.style.backgroundColor='#f8fafc'; this.style.cursor='pointer';";
            e.Row.Attributes["onmouseout"] = "this.style.backgroundColor='';";
        }
    }

    // 🔹 Status Badge Logic
    protected string GetStatusPill(string status)
    {
        if (string.IsNullOrEmpty(status)) return "<span class='status-badge bg-secondary'>Unknown</span>";
        string s = status.ToLower();
        string cssClass = "bg-secondary";

        if (s == "pending") cssClass = "status-pending";
        else if (s == "confirmed" || s == "placed" || s == "accepted") cssClass = "status-placed";
        else if (s == "cancelled" || s == "rejected") cssClass = "status-cancelled";

        return string.Format("<span class='status-badge {0}'>{1}</span>", cssClass, status);
    }

    // 🔹 Initials Logic (Fixes the CS0103 Error)
    protected string GetInitials(object nameObj)
    {
        string name = (nameObj != null && nameObj != DBNull.Value) ? nameObj.ToString() : "U";
        if (string.IsNullOrWhiteSpace(name)) return "U";

        string[] parts = name.Trim().Split(new char[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
        if (parts.Length == 1) return parts[0].Substring(0, 1).ToUpper();

        return (parts[0][0].ToString() + parts[parts.Length - 1][0].ToString()).ToUpper();
    }
}