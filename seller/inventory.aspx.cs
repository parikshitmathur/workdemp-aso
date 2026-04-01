using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Collections.Generic;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class seller_inventory : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
            Response.Redirect("sellerauth.aspx");

        if (!IsPostBack)
            LoadLiveInventory();
    }

    private void LoadLiveInventory()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            // Query for specific seller
            string sql = "SELECT ProductID, ProductName, Price, Quantity, (Price * Quantity) as TotalValue FROM SellerProducts WHERE SellerID = @sid ORDER BY Quantity ASC, ProductID DESC";

            SqlCommand cmd = new SqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@sid", Session["SellerID"]);

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            gvLiveInventory.DataSource = dt;
            gvLiveInventory.DataBind();

            decimal totalStockValue = 0;
            List<string> stockAlerts = new List<string>();

            foreach (DataRow r in dt.Rows)
            {
                totalStockValue += Convert.ToDecimal(r["TotalValue"]);
                int qty = Convert.ToInt32(r["Quantity"]);

                // Inventory Alert Logic
                if (qty <= 0)
                    stockAlerts.Add("🔴 OUT OF STOCK: " + r["ProductName"].ToString());
                else if (qty < 10)
                    stockAlerts.Add("🟠 LOW STOCK (" + qty + "): " + r["ProductName"].ToString());
            }

            lblGrandTotal.Text = "Inventory Value: ₹" + totalStockValue.ToString("N0");

            // Popup alerts only on first load
            if (!IsPostBack && stockAlerts.Count > 0)
            {
                string alertMsg = "STOCK UPDATE REQUIRED!\\n" + string.Join("\\n", stockAlerts);
                ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('" + alertMsg + "');", true);
            }
        }
    }

    protected void btnManualAdd_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(txtManualName.Text) || string.IsNullOrWhiteSpace(txtManualPrice.Text)) return;

        decimal price = Convert.ToDecimal(txtManualPrice.Text);
        int qty = Convert.ToInt32(txtManualQty.Text);

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            // Check if exists
            SqlCommand check = new SqlCommand("SELECT COUNT(*) FROM SellerProducts WHERE SellerID=@sid AND ProductName=@n", con);
            check.Parameters.AddWithValue("@sid", Session["SellerID"]);
            check.Parameters.AddWithValue("@n", txtManualName.Text.Trim());

            if ((int)check.ExecuteScalar() > 0)
            {
                SqlCommand up = new SqlCommand("UPDATE SellerProducts SET Quantity=Quantity+@q, Price=@p WHERE SellerID=@sid AND ProductName=@n", con);
                up.Parameters.AddWithValue("@q", qty);
                up.Parameters.AddWithValue("@p", price);
                up.Parameters.AddWithValue("@sid", Session["SellerID"]);
                up.Parameters.AddWithValue("@n", txtManualName.Text.Trim());
                up.ExecuteNonQuery();
            }
            else
            {
                SqlCommand ins = new SqlCommand("INSERT INTO SellerProducts (SellerID, CategoryID, ProductName, Price, Quantity, IsVeg) VALUES (@sid, 1, @n, @p, @q, 1)", con);
                ins.Parameters.AddWithValue("@sid", Session["SellerID"]);
                ins.Parameters.AddWithValue("@n", txtManualName.Text.Trim());
                ins.Parameters.AddWithValue("@p", price);
                ins.Parameters.AddWithValue("@q", qty);
                ins.ExecuteNonQuery();
            }
        }

        // Reset and Reload
        txtManualName.Text = ""; txtManualPrice.Text = ""; txtManualQty.Text = "1";
        LoadLiveInventory();
    }

    // Gridview Events (Update/Delete/Edit)
    protected void gvLiveInventory_RowEditing(object sender, GridViewEditEventArgs e)
    {
        gvLiveInventory.EditIndex = e.NewEditIndex;
        LoadLiveInventory();
    }

    protected void gvLiveInventory_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
    {
        gvLiveInventory.EditIndex = -1;
        LoadLiveInventory();
    }

    protected void gvLiveInventory_RowUpdating(object sender, GridViewUpdateEventArgs e)
    {
        int pid = Convert.ToInt32(gvLiveInventory.DataKeys[e.RowIndex].Value);
        GridViewRow row = gvLiveInventory.Rows[e.RowIndex];

        string name = ((TextBox)row.FindControl("txtEditName")).Text;
        decimal price = Convert.ToDecimal(((TextBox)row.FindControl("txtEditPrice")).Text);
        int qty = Convert.ToInt32(((TextBox)row.FindControl("txtEditQty")).Text);

        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlCommand cmd = new SqlCommand("UPDATE SellerProducts SET ProductName=@n, Price=@p, Quantity=@q WHERE ProductID=@pid", con);
            cmd.Parameters.AddWithValue("@n", name);
            cmd.Parameters.AddWithValue("@p", price);
            cmd.Parameters.AddWithValue("@q", qty);
            cmd.Parameters.AddWithValue("@pid", pid);
            con.Open();
            cmd.ExecuteNonQuery();
        }
        gvLiveInventory.EditIndex = -1;
        LoadLiveInventory();
    }

    protected void gvLiveInventory_RowDeleting(object sender, GridViewDeleteEventArgs e)
    {
        int pid = Convert.ToInt32(gvLiveInventory.DataKeys[e.RowIndex].Value);
        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlCommand cmd = new SqlCommand("DELETE FROM SellerProducts WHERE ProductID=@pid", con);
            cmd.Parameters.AddWithValue("@pid", pid);
            con.Open();
            cmd.ExecuteNonQuery();
        }
        LoadLiveInventory();
    }
}