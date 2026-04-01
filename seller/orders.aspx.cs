using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class seller_orders : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
            Response.Redirect("sellerauth.aspx");

        if (!IsPostBack)
        {
            BindOrders();
        }
    }

    // 🔥 MAIN BIND FUNCTION (SEARCH + FILTER + AUTO REFRESH)
    // 🔥 MAIN BIND FUNCTION
    private void BindOrders()
    {
        int sid = Convert.ToInt32(Session["SellerID"]);

        using (SqlConnection con = new SqlConnection(cs))
        {
            // 🚨 UPDATE: Yahan pe maine 'oi.ItemTotal' add kiya hai.
            // Agar aapke DB mein ItemTotal column nahi hai, toh (oi.Price * oi.Quantity) as ItemTotal use kar lena.
            string q = @"SELECT o.OrderID, o.CustomerName, o.CustomerPhone, o.DeliveryAddress,
                                oi.ProductName, oi.Quantity, oi.Price, 
                                (oi.Price * oi.Quantity) as GrandTotal, 
                                o.OrderStatus as Status
                         FROM Orders o
                         INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
                         WHERE oi.SellerID = @sid";

            // 🔍 SEARCH FILTER
            if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
            {
                q += " AND (o.CustomerName LIKE @search OR o.OrderID LIKE @search)";
            }

            // 🎯 STATUS FILTER
            if (ddlStatus.SelectedValue != "All")
            {
                q += " AND o.OrderStatus = @status";
            }

            q += " ORDER BY o.OrderID DESC";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@sid", sid);

            if (!string.IsNullOrEmpty(txtSearch.Text.Trim()))
            {
                cmd.Parameters.AddWithValue("@search", "%" + txtSearch.Text.Trim() + "%");
            }

            if (ddlStatus.SelectedValue != "All")
            {
                cmd.Parameters.AddWithValue("@status", ddlStatus.SelectedValue);
            }

            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            // 🔊 SOUND ALERT
            int currentCount = dt.Rows.Count;
            int previousCount = Convert.ToInt32(hfOrderCount.Value);
            if (currentCount > previousCount && previousCount != 0)
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "sound", "playOrderSound();", true);
            }
            hfOrderCount.Value = currentCount.ToString();

            // 📦 BIND DATA
            if (dt.Rows.Count > 0)
            {
                rptOrders.DataSource = dt;
                rptOrders.DataBind();
                pnlNoOrders.Visible = false;
            }
            else
            {
                rptOrders.DataSource = null;
                rptOrders.DataBind();
                pnlNoOrders.Visible = true;
            }
        }
    }

    // 🔥 TIMER AUTO REFRESH
    protected void Timer1_Tick(object sender, EventArgs e)
    {
        BindOrders();
    }

    // 🔍 SEARCH EVENT
    protected void txtSearch_TextChanged(object sender, EventArgs e)
    {
        BindOrders();
    }

    // 🎯 FILTER EVENT
    protected void ddlStatus_SelectedIndexChanged(object sender, EventArgs e)
    {
        BindOrders();
    }

    // 🔄 STATUS UPDATE BUTTONS
    protected void rptOrders_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        int oid = Convert.ToInt32(e.CommandArgument);
        string newStatus = "";

        if (e.CommandName == "Accept") newStatus = "Accepted";
        else if (e.CommandName == "Dispatch") newStatus = "Out for Delivery";
        else if (e.CommandName == "Deliver") newStatus = "Delivered";
        else if (e.CommandName == "CancelOrder") newStatus = "Cancelled";

        if (!string.IsNullOrEmpty(newStatus))
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlTransaction trans = con.BeginTransaction();
                try
                {
                    // 🔥 AGAR CANCEL HUA TOH STOCK WAPAS KAREIN
                    if (newStatus == "Cancelled")
                    {
                        // 1. Order ke items fetch karein
                        string qItems = "SELECT ProductID, Quantity FROM OrderItems WHERE OrderID = @oid";
                        SqlCommand cmdItems = new SqlCommand(qItems, con, trans);
                        cmdItems.Parameters.AddWithValue("@oid", oid);

                        DataTable dtItems = new DataTable();
                        using (SqlDataAdapter da = new SqlDataAdapter(cmdItems))
                        {
                            da.Fill(dtItems);
                        }

                        // 2. Har item ka stock wapas PLUS (+) karein
                        foreach (DataRow row in dtItems.Rows)
                        {
                            string qRestore = "UPDATE SellerProducts SET Quantity = Quantity + @qty WHERE ProductID = @pid";
                            SqlCommand cmdRestore = new SqlCommand(qRestore, con, trans);
                            cmdRestore.Parameters.AddWithValue("@qty", row["Quantity"]);
                            cmdRestore.Parameters.AddWithValue("@pid", row["ProductID"]);
                            cmdRestore.ExecuteNonQuery();
                        }
                    }

                    // 3. Order ka Status Update karein
                    string qStatus = "UPDATE Orders SET OrderStatus=@status WHERE OrderID=@oid";
                    SqlCommand cmdStatus = new SqlCommand(qStatus, con, trans);
                    cmdStatus.Parameters.AddWithValue("@status", newStatus);
                    cmdStatus.Parameters.AddWithValue("@oid", oid);
                    cmdStatus.ExecuteNonQuery();

                    trans.Commit();
                    ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Order Status Updated Successfully!');", true);
                }
                catch (Exception ex)
                {
                    trans.Rollback();
                    ScriptManager.RegisterStartupScript(this, GetType(), "err", "alert('Error: " + ex.Message.Replace("'", "") + "');", true);
                }
            }
            BindOrders();
        }
    }
}