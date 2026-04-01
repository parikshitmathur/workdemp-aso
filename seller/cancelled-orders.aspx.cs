using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class seller_cancelled_orders : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null) Response.Redirect("sellerauth.aspx");

        if (!IsPostBack)
        {
            // By default aaj ki date set kardo taaki purana kachra na dikhe
            txtFilterDate.Text = DateTime.Now.ToString("yyyy-MM-dd");
            BindCancelledOrders(DateTime.Now.ToString("yyyy-MM-dd"));
        }
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        BindCancelledOrders(txtFilterDate.Text);
    }

    private void BindCancelledOrders(string selectedDate)
    {
        int sid = Convert.ToInt32(Session["SellerID"]);
        litDisplayDate.Text = "Orders for: " + Convert.ToDateTime(selectedDate).ToString("dd MMM yyyy");

        using (SqlConnection con = new SqlConnection(cs))
        {
            // Logic: OrderStatus='Cancelled' ho aur CreatedAt selected date se match kare
            string q = @"SELECT DISTINCT O.OrderID, O.CustomerName, O.CancelReason, O.CancelNote, O.CreatedAt
                         FROM Orders O
                         INNER JOIN OrderItems OI ON O.OrderID = OI.OrderID
                         WHERE OI.SellerID = @sid 
                         AND O.OrderStatus = 'Cancelled' 
                         AND CAST(O.CreatedAt AS DATE) = @date
                         ORDER BY O.CreatedAt DESC";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@sid", sid);
            cmd.Parameters.AddWithValue("@date", selectedDate);

            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            if (dt.Rows.Count > 0)
            {
                rptCancelledOrders.DataSource = dt;
                rptCancelledOrders.DataBind();
                litCount.Text = dt.Rows.Count.ToString();
                pnlNoData.Visible = false;
                rptCancelledOrders.Visible = true;
            }
            else
            {
                pnlNoData.Visible = true;
                rptCancelledOrders.Visible = false;
                litCount.Text = "0";
            }
        }
    }
}