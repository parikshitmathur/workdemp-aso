using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;
using System.Web.UI.WebControls;

public partial class bakery_complaint : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["BakeUID"] == null) Response.Redirect("bakejoin.aspx");
        if (!IsPostBack)
        {
            if (Request.QueryString["oid"] != null) litOrderID.Text = Request.QueryString["oid"];
            BindMyComplaints();
        }
    }

    private void BindMyComplaints()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT * FROM Complaints WHERE UserID = @uid ORDER BY CreatedAt DESC";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@uid", Session["BakeUID"]);
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);
            rptMyComplaints.DataSource = dt;
            rptMyComplaints.DataBind();
        }
    }

    protected void btnSubmit_Click(object sender, EventArgs e)
    {
        string oid = litOrderID.Text;
        string reason = ddlReason.SelectedValue;
        string desc = txtDescription.Text.Trim();
        string fileName = "no-image.png";

        if (string.IsNullOrEmpty(reason) || string.IsNullOrEmpty(desc)) return;

        if (fuProof.HasFile)
        {
            fileName = Guid.NewGuid().ToString() + Path.GetExtension(fuProof.FileName);
            fuProof.SaveAs(Server.MapPath("~/assets/img/complaints/") + fileName);
        }

        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"INSERT INTO Complaints (OrderID, UserID, SellerID, Reason, Description, ProofImage, Status, CreatedAt) 
                         SELECT DISTINCT @oid, @uid, SellerID, @reason, @desc, @img, 'Pending', GETDATE() 
                         FROM OrderItems WHERE OrderID = @oid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@oid", oid);
            cmd.Parameters.AddWithValue("@uid", Session["BakeUID"]);
            cmd.Parameters.AddWithValue("@reason", reason);
            cmd.Parameters.AddWithValue("@desc", desc);
            cmd.Parameters.AddWithValue("@img", fileName);
            con.Open();
            cmd.ExecuteNonQuery();
        }
        BindMyComplaints();
    }

    protected void rptMyComplaints_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "CancelComp")
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = "DELETE FROM Complaints WHERE ComplaintID = @cid AND Status = 'Pending'";
                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@cid", e.CommandArgument);
                con.Open();
                cmd.ExecuteNonQuery();
            }
            BindMyComplaints();
        }
    }
}