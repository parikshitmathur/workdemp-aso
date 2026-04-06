using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

public partial class seller_organizer_orgdashboard : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    // ✅ FIXED: OrgID use karo
    private int OrgID
    {
        get { return Session["OrgID"] != null ? Convert.ToInt32(Session["OrgID"]) : 0; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        // ✅ SECURITY FIX
        if (Session["OrgID"] == null || Session["UserType"] == null || Session["UserType"].ToString() != "Organizer")
        {
            Response.Redirect("~/seller/organizer/orglogin.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadOrganizerInfo();
            LoadDashboardData();
        }
    }

    // ✅ ORGANIZER NAME FIX
    private void LoadOrganizerInfo()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = "SELECT OrgFullName FROM BakeOrganizers WHERE OrgID = @id";
            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@id", OrgID);

            con.Open();
            object name = cmd.ExecuteScalar();

            if (name != null)
                lblOrgName.Text = name.ToString();
        }

        lblDate.Text = DateTime.Now.ToString("dd MMM yyyy");
    }

    protected void ddlDateFilter_SelectedIndexChanged(object sender, EventArgs e)
    {
        pnlCustomDate.Visible = ddlDateFilter.SelectedValue == "Custom";
        if (!pnlCustomDate.Visible)
            LoadDashboardData();
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        LoadDashboardData();
    }

    private void LoadDashboardData()
    {
        DateTime startDate = new DateTime(2000, 1, 1);
        DateTime endDate = DateTime.Now;
        DateTime now = DateTime.Now;

        switch (ddlDateFilter.SelectedValue)
        {
            case "Today":
                startDate = now.Date;
                endDate = now.Date.AddDays(1);
                break;

            case "Yesterday":
                startDate = now.Date.AddDays(-1);
                endDate = now.Date;
                break;

            case "ThisWeek":
                int diff = (7 + (now.DayOfWeek - DayOfWeek.Monday)) % 7;
                startDate = now.AddDays(-diff).Date;
                endDate = now;
                break;

            case "ThisMonth":
                startDate = new DateTime(now.Year, now.Month, 1);
                endDate = now;
                break;

            case "Custom":
                DateTime fd, td;
                if (DateTime.TryParse(txtFromDate.Text, out fd) && DateTime.TryParse(txtToDate.Text, out td))
                {
                    startDate = fd;
                    endDate = td;
                }
                break;
        }

        LoadDashboardStats(startDate, endDate);
        LoadRecentBookings(startDate, endDate);
    }

    // ✅ STATS FIX
    private void LoadDashboardStats(DateTime startDate, DateTime endDate)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
            SELECT 
            (SELECT COUNT(*) FROM CustomCakeRequests WHERE SellerID=@id AND Status='Pending') AS NewInquiries,
            (SELECT COUNT(*) FROM CustomCakeRequests WHERE SellerID=@id AND Status='Confirmed') AS ActiveEvents,
            (SELECT COUNT(*) FROM Orders o INNER JOIN OrderItems oi ON o.OrderID=oi.OrderID WHERE oi.SellerID=@id) AS PendingTasks,
            (SELECT ISNULL(SUM(o.FinalGrandTotal),0) FROM Orders o INNER JOIN OrderItems oi ON o.OrderID=oi.OrderID WHERE oi.SellerID=@id) AS Revenue";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@id", OrgID);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();

            if (dr.Read())
            {
                lblNewInquiries.Text = dr["NewInquiries"].ToString();
                lblActiveEvents.Text = dr["ActiveEvents"].ToString();
                lblPendingTasks.Text = dr["PendingTasks"].ToString();
                lblTotalRevenue.Text = Convert.ToDecimal(dr["Revenue"]).ToString("N0");
            }
        }
    }

    // ✅ BOOKINGS FIX
    private void LoadRecentBookings(DateTime startDate, DateTime endDate)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
            SELECT TOP 10 
                RequestID,
                RequestType AS EventType,
                CustomerName,
                Status,
                CreatedAt AS EventDate
            FROM CustomCakeRequests
            WHERE SellerID=@id
            ORDER BY CreatedAt DESC";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@id", OrgID);

            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            gvRecentBookings.DataSource = dt;
            gvRecentBookings.DataBind();
        }
    }

    protected void gvRecentBookings_RowDataBound(object sender, GridViewRowEventArgs e)
    {
    }

    protected string GetStatusPill(string status)
    {
        if (string.IsNullOrEmpty(status))
            return "<span class='org-status-pill'>Unknown</span>";

        string s = status.ToLower();

        if (s == "pending")
            return "<span class='org-status-pill status-pending'>Pending</span>";
        else if (s == "confirmed")
            return "<span class='org-status-pill status-confirmed'>Confirmed</span>";
        else
            return "<span class='org-status-pill status-cancelled'>Cancelled</span>";
    }

    protected string GetInitials(object nameObj)
    {
        string name = nameObj != null ? nameObj.ToString() : "U";

        string[] parts = name.Split(' ');
        if (parts.Length == 1) return parts[0][0].ToString().ToUpper();

        return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpper();
    }
}