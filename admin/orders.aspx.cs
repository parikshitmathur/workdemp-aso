using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_Orders : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindOrders();
        }
    }

    private void BindOrders()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string sql = @"SELECT OrderID, CustomerName, CustomerPhone, FinalGrandTotal, 
                           ServiceMode, OrderStatus, CreatedAt FROM Orders WHERE 1=1";

            if (ddlStatus.SelectedValue != "All")
                sql += " AND OrderStatus = @status";

            if (!string.IsNullOrEmpty(txtSearch.Text))
                sql += " AND (CustomerName LIKE @s OR CAST(OrderID AS VARCHAR) LIKE @s)";

            sql += " ORDER BY CreatedAt DESC";

            SqlCommand cmd = new SqlCommand(sql, con);

            if (ddlStatus.SelectedValue != "All")
                cmd.Parameters.AddWithValue("@status", ddlStatus.SelectedValue);

            cmd.Parameters.AddWithValue("@s", "%" + txtSearch.Text.Trim() + "%");

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            rptOrders.DataSource = dt;
            rptOrders.DataBind();

            divEmpty.Visible = (dt.Rows.Count == 0);
        }
    }

    protected void btnView_Click(object sender, EventArgs e)
    {
        int oid = Convert.ToInt32((sender as LinkButton).CommandArgument);

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            // Combined Query for Order and Bakery Details
            SqlCommand cmd = new SqlCommand(@"
                SELECT O.OrderID, O.DeliveryAddress, O.City, O.FinalGrandTotal, O.OrderStatus, 
                       O.CancelReason, O.CancelNote, SD.ShopName 
                FROM Orders O
                LEFT JOIN OrderItems OI ON O.OrderID = OI.OrderID
                LEFT JOIN SellerDetails SD ON OI.SellerID = SD.SellerID
                WHERE O.OrderID=@oid", con);

            cmd.Parameters.AddWithValue("@oid", oid);
            SqlDataReader dr = cmd.ExecuteReader();

            if (dr.Read())
            {
                litOrderID.Text = dr["OrderID"].ToString();
                litFullAddr.Text = dr["DeliveryAddress"] + ", " + dr["City"];
                litBakeryName.Text = dr["ShopName"] != DBNull.Value ? dr["ShopName"].ToString() : "Home Baker";
                litTotal.Text = dr["FinalGrandTotal"].ToString();

                if (dr["OrderStatus"].ToString().Contains("Cancel"))
                {
                    pnlCancel.Visible = true;
                    litCancelReason.Text = dr["CancelReason"] + " (" + dr["CancelNote"] + ")";
                }
                else pnlCancel.Visible = false;
            }
            dr.Close();

            // Load Items
            SqlDataAdapter da = new SqlDataAdapter(
                "SELECT ProductName, Quantity, ItemTotal FROM OrderItems WHERE OrderID=@oid", con);
            da.SelectCommand.Parameters.AddWithValue("@oid", oid);
            DataTable dt = new DataTable();
            da.Fill(dt);
            rptItems.DataSource = dt;
            rptItems.DataBind();
        }

        // REQUIRED: Update the modal panel and trigger JS
        upModal.Update();
        ScriptManager.RegisterStartupScript(this, GetType(), "pop", "showOrderModal();", true);
    }

    protected void txtSearch_TextChanged(object sender, EventArgs e)
    {
        BindOrders();
    }

    protected void ddlStatus_SelectedIndexChanged(object sender, EventArgs e)
    {
        BindOrders();
    }
}