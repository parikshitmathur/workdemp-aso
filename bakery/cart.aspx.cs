using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;
public partial class bakery_cart : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            LoadCart();
        }
    }

    void LoadCart()
    {
        if (Session["BakeUID"] == null)
        {
            Response.Redirect("bakejoin.aspx");
            return;
        }

        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = "SELECT * FROM View_CartItems WHERE BakeUID=@uid";

            SqlDataAdapter da = new SqlDataAdapter(query, con);
            da.SelectCommand.Parameters.AddWithValue("@uid", Session["BakeUID"]);

            DataTable dt = new DataTable();
            da.Fill(dt);

            rptCart.DataSource = dt;
            rptCart.DataBind();

            decimal total = 0;

            foreach (DataRow row in dt.Rows)
            {
                total += Convert.ToDecimal(row["ItemTotal"]);
            }

            lblTotal.Text = total.ToString("0.00");
        }
    }

    protected void rptCart_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
    {
        int cartID = Convert.ToInt32(e.CommandArgument);

        TextBox txtQty = (TextBox)e.Item.FindControl("txtQty");
        int qty = Convert.ToInt32(txtQty.Text);

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();

            if (e.CommandName == "update")
            {
                string q = "UPDATE BakeryUserCart SET Qty=@qty, UpdatedAt=GETDATE() WHERE CartID=@id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@qty", qty);
                cmd.Parameters.AddWithValue("@id", cartID);
                cmd.ExecuteNonQuery();
            }
            else if (e.CommandName == "delete")
            {
                string q = "DELETE FROM BakeryUserCart WHERE CartID=@id";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@id", cartID);
                cmd.ExecuteNonQuery();
            }
        }

        LoadCart();
    }

    protected void btnCheckout_Click(object sender, EventArgs e)
    {
        Response.Redirect("checkout.aspx");
    }
}