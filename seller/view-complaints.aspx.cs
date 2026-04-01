using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

public partial class seller_view_complaints : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null) Response.Redirect("sellerauth.aspx");
        if (!IsPostBack) BindComplaints();
    }

    private void BindComplaints()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT * FROM Complaints WHERE SellerID = @sid ORDER BY CreatedAt DESC";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@sid", Session["SellerID"]);
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);
            rptComplaints.DataSource = dt;
            rptComplaints.DataBind();
        }
    }

    protected void rptComplaints_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "Resolve")
        {
            UpdateStatus(e.CommandArgument.ToString(), "Resolved", "Problem fixed by bakery.");
        }
    }

    protected void btnConfirmReject_Click(object sender, EventArgs e)
    {
        UpdateStatus(hfComplaintID.Value, "Rejected", txtRejectReason.Text.Trim());
    }

    private void UpdateStatus(string cid, string status, string note)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "UPDATE Complaints SET Status = @status, SellerNote = @note WHERE ComplaintID = @cid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@status", status);
            cmd.Parameters.AddWithValue("@note", note);
            cmd.Parameters.AddWithValue("@cid", cid);
            con.Open();
            cmd.ExecuteNonQuery();
        }
        BindComplaints();
    }
}