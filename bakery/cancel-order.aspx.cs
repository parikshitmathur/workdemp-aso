using System;
using System.Data.SqlClient;
using System.Configuration;

public partial class bakery_cancel_order : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void btnConfirm_Click(object sender, EventArgs e)
    {
        string oid = Request.QueryString["oid"];
        if (string.IsNullOrEmpty(ddlReason.SelectedValue)) return;

        using (SqlConnection con = new SqlConnection(cs))
        {
            // Security: Status check 'Placed' is mandatory here
            string q = "UPDATE Orders SET OrderStatus='Cancelled', CancelReason=@r, CancelNote=@n WHERE OrderID=@id AND OrderStatus='Placed'";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@r", ddlReason.SelectedValue);
            cmd.Parameters.AddWithValue("@n", txtNote.Text);
            cmd.Parameters.AddWithValue("@id", oid);

            con.Open();
            int rows = cmd.ExecuteNonQuery();
            con.Close();

            if (rows > 0)
            {
                Response.Write("<script>alert('Order Cancelled successfully!'); window.location='index.aspx';</script>");
            }
            else
            {
                Response.Write("<script>alert('Error: Bakery ne order accept kar liya hai, ab cancel nahi ho sakta!'); window.location='order-status.aspx?oid=" + oid + "';</script>");
            }
        }
    }
}