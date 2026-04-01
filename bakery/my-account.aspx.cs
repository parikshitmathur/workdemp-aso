using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class bakery_my_account : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["BakeUID"] == null) Response.Redirect("login.aspx");
        if (!IsPostBack) LoadOrders();
    }

    void LoadOrders()
    {
        string uid = Session["BakeUID"].ToString();
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT * FROM Orders WHERE BakeUID=@uid ORDER BY CreatedAt DESC";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@uid", uid);
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            litTotalOrders.Text = dt.Rows.Count.ToString();

            // Filter Live
            DataView dvLive = new DataView(dt);
            dvLive.RowFilter = "OrderStatus <> 'Delivered' AND OrderStatus <> 'Cancelled'";
            rptLiveOrders.DataSource = dvLive;
            rptLiveOrders.DataBind();

            // Filter History
            DataView dvHistory = new DataView(dt);
            dvHistory.RowFilter = "OrderStatus = 'Delivered' OR OrderStatus = 'Cancelled'";
            rptHistory.DataSource = dvHistory;
            rptHistory.DataBind();
        }
    }

    public bool CanShowComplaint(object orderID)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT COUNT(*) FROM Complaints WHERE OrderID = @oid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@oid", orderID);
            con.Open();
            int count = (int)cmd.ExecuteScalar();
            return count == 0; // Show if not exists
        }
    }

    public bool CanShowReview(object orderID, object status)
    {
        if (status.ToString() != "Delivered") return false;

        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT COUNT(*) FROM ProductReviews WHERE OrderID = @oid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@oid", orderID);
            con.Open();
            int count = (int)cmd.ExecuteScalar();
            return count == 0; // Show if not exists
        }
    }
}