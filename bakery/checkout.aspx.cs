using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;

public partial class bakery_checkout : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["BakeUID"] == null) Response.Redirect("login.aspx");
        if (!IsPostBack) { FillUserDetails(); BindSummary(); }
    }

    private void FillUserDetails()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT BakeFullName, BakePhone FROM BakeUsers WHERE BakeUID = @uid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@uid", Session["BakeUID"]);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                txtName.Text = dr["BakeFullName"].ToString();
                txtPhone.Text = dr["BakePhone"].ToString();
            }
        }
    }

    private void BindSummary()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlDataAdapter da = new SqlDataAdapter("SELECT * FROM View_CartItems WHERE BakeUID=@uid", con);
            da.SelectCommand.Parameters.AddWithValue("@uid", Session["BakeUID"]);
            DataTable dt = new DataTable();
            da.Fill(dt);
            if (dt.Rows.Count == 0) { Response.Redirect("cart.aspx"); return; }

            rptSummary.DataSource = dt;
            rptSummary.DataBind();

            decimal subtotal = 0;
            foreach (DataRow row in dt.Rows) subtotal += Convert.ToDecimal(row["ItemTotal"]);

            con.Open();
            SqlCommand cmd = new SqlCommand("SELECT TOP 1 SD.DeliveryCharge FROM SellerDetails SD JOIN SellerProducts SP ON SD.SellerID = SP.SellerID WHERE SP.ProductID = @pid", con);
            cmd.Parameters.AddWithValue("@pid", dt.Rows[0]["ProductID"]);
            object res = cmd.ExecuteScalar();
            decimal dCharge = res != null ? Convert.ToDecimal(res) : 0;

            litSubtotal.Text = subtotal.ToString("0.00");
            litDeliveryCharge.Text = dCharge.ToString("0.00");
            litGrandTotal.Text = (subtotal + dCharge).ToString("0.00");
        }
    }

    protected void btnPlaceOrder_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrEmpty(txtAddress.Text)) { lblError.Text = "Bhai, address toh bhar do!"; return; }

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            SqlTransaction trans = con.BeginTransaction();
            try
            {
                // 1. Cart ka fresh data nikalna
                DataTable dt = new DataTable();
                SqlDataAdapter da = new SqlDataAdapter("SELECT * FROM View_CartItems WHERE BakeUID=@uid", con);
                da.SelectCommand.Parameters.AddWithValue("@uid", Session["BakeUID"]);
                da.SelectCommand.Transaction = trans;
                da.Fill(dt);

                // 🔥 STEP 2: FINAL STOCK CHECK (LOOP SE PEHLE)
                // Order place karne se pehle check karo ki kya sab items available hain
                foreach (DataRow row in dt.Rows)
                {
                    int pid = Convert.ToInt32(row["ProductID"]);
                    int qtyOrdered = Convert.ToInt32(row["Qty"]);
                    string pName = row["ProductName"].ToString();

                    SqlCommand cmdCheck = new SqlCommand("SELECT Quantity FROM SellerProducts WHERE ProductID = @p", con, trans);
                    cmdCheck.Parameters.AddWithValue("@p", pid);
                    int availableStock = Convert.ToInt32(cmdCheck.ExecuteScalar());

                    if (qtyOrdered > availableStock)
                    {
                        // Agar stock kam hai toh yahin se rok do aur Transaction cancel kar do
                        lblError.Text = "Sorry! " + pName + " ka stock sirf " + availableStock + " bacha hai. Please cart update karein.";
                        trans.Rollback();
                        return;
                    }
                }

                decimal sub = Convert.ToDecimal(litSubtotal.Text);
                decimal grand = Convert.ToDecimal(litGrandTotal.Text);

                // 3. Insert Main Order (Stock sahi hai, ab order save karo)
                string q = @"INSERT INTO Orders (BakeUID, TotalAmount, FinalGrandTotal, CustomerName, CustomerPhone, DeliveryAddress, City, Pincode, ServiceMode, PaymentMode, OrderStatus) 
                         OUTPUT INSERTED.OrderID 
                         VALUES (@uid, @sub, @grand, @name, @ph, @adr, @ct, @pin, 'Delivery', 'COD', 'Placed')";

                SqlCommand cmd = new SqlCommand(q, con, trans);
                cmd.Parameters.AddWithValue("@uid", Session["BakeUID"]);
                cmd.Parameters.AddWithValue("@sub", sub);
                cmd.Parameters.AddWithValue("@grand", grand);
                cmd.Parameters.AddWithValue("@name", txtName.Text.Trim());
                cmd.Parameters.AddWithValue("@ph", txtPhone.Text.Trim());
                cmd.Parameters.AddWithValue("@adr", txtAddress.Text.Trim());
                cmd.Parameters.AddWithValue("@ct", txtCity.Text.Trim());
                cmd.Parameters.AddWithValue("@pin", txtPincode.Text.Trim());

                int orderID = (int)cmd.ExecuteScalar();

                // 4. Loop Items: Item Save + STOCK MINUS
                foreach (DataRow row in dt.Rows)
                {
                    int pid = Convert.ToInt32(row["ProductID"]);
                    int qtyBuy = Convert.ToInt32(row["Qty"]);

                    // Inventory Update (Minus)
                    SqlCommand cmdStock = new SqlCommand("UPDATE SellerProducts SET Quantity = Quantity - @q WHERE ProductID = @p", con, trans);
                    cmdStock.Parameters.AddWithValue("@q", qtyBuy);
                    cmdStock.Parameters.AddWithValue("@p", pid);
                    cmdStock.ExecuteNonQuery();

                    // Get Seller ID
                    SqlCommand cmdSid = new SqlCommand("SELECT SellerID FROM SellerProducts WHERE ProductID=@p", con, trans);
                    cmdSid.Parameters.AddWithValue("@p", pid);
                    int sid = Convert.ToInt32(cmdSid.ExecuteScalar());

                    // Insert Order Items details
                    SqlCommand cmdI = new SqlCommand(@"INSERT INTO OrderItems (OrderID, ProductID, SellerID, ProductName, Price, Quantity, ItemTotal) 
                                                   VALUES (@oid, @pid, @sid, @pname, @pr, @qty, @itotal)", con, trans);
                    cmdI.Parameters.AddWithValue("@oid", orderID);
                    cmdI.Parameters.AddWithValue("@pid", pid);
                    cmdI.Parameters.AddWithValue("@sid", sid);
                    cmdI.Parameters.AddWithValue("@pname", row["ProductName"]);
                    cmdI.Parameters.AddWithValue("@pr", row["Price"]);
                    cmdI.Parameters.AddWithValue("@qty", qtyBuy);
                    cmdI.Parameters.AddWithValue("@itotal", row["ItemTotal"]);
                    cmdI.ExecuteNonQuery();
                }

                // 5. Clear Cart
                new SqlCommand("DELETE FROM BakeryUserCart WHERE BakeUID=" + Session["BakeUID"], con, trans).ExecuteNonQuery();

                trans.Commit();
                ScriptManager.RegisterStartupScript(this, GetType(), "success", "showSuccessPopup(" + orderID + ");", true);
            }
            catch (Exception ex)
            {
                if (trans != null) trans.Rollback();
                lblError.Text = "Error: " + ex.Message;
            }
        }
    }
}