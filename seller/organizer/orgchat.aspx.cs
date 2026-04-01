using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class seller_organizer_orgchat : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        // Session & QueryString Validations
        if (Session["OrgID"] == null) { Response.Redirect("~/seller/organizer/orglogin.aspx"); return; }
        if (Request.QueryString["rid"] == null) { Response.Redirect("OrgInquiries.aspx"); return; }

        if (!IsPostBack)
        {
            LoadEventDetails();
            LoadChat();
        }
    }

    private void LoadEventDetails()
    {
        int rid = Convert.ToInt32(Request.QueryString["rid"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlCommand cmd = new SqlCommand("SELECT * FROM CustomCakeRequests WHERE RequestID=@rid", con);
            cmd.Parameters.AddWithValue("@rid", rid);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                lblCustName.Text = dr["CustomerName"].ToString();
                litDetails.Text = dr["CustomDescription"].ToString().Replace("\n", "<br/>");
                imgRef.ImageUrl = "../../" + dr["ReferenceImage"].ToString();
                lblEventType.Text = "EVENT INQUIRY #" + rid;
            }
        }
    }

    private void LoadChat()
    {
        int rid = Convert.ToInt32(Request.QueryString["rid"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT * FROM ChatMessages WHERE RequestID = @rid ORDER BY CreatedAt ASC";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@rid", rid);
            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);
            rptChat.DataSource = dt;
            rptChat.DataBind();
        }
    }

    protected void btnSend_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrEmpty(txtMsg.Text.Trim())) return;

        int rid = Convert.ToInt32(Request.QueryString["rid"]);
        int orgId = Convert.ToInt32(Session["OrgID"]);

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            SqlTransaction trans = con.BeginTransaction();
            try
            {
                // 1. Save Message
                SqlCommand cmd = new SqlCommand("INSERT INTO ChatMessages (RequestID, SenderType, MessageText, CreatedAt) VALUES (@rid, 'Seller', @msg, GETDATE())", con, trans);
                cmd.Parameters.AddWithValue("@rid", rid);
                cmd.Parameters.AddWithValue("@msg", txtMsg.Text.Trim());
                cmd.ExecuteNonQuery();

                // 2. Assign and Update Status
                SqlCommand cmdUp = new SqlCommand("UPDATE CustomCakeRequests SET SellerID=@oid, Status='In Discussion' WHERE RequestID=@rid", con, trans);
                cmdUp.Parameters.AddWithValue("@oid", orgId);
                cmdUp.Parameters.AddWithValue("@rid", rid);
                cmdUp.ExecuteNonQuery();

                trans.Commit();
                txtMsg.Text = "";
                LoadChat();
            }
            catch { trans.Rollback(); }
        }
    }

    // Status Update Logic
    protected void btnConfirm_Click(object sender, EventArgs e)
    {
        SetEventStatus("Confirmed", "Booking Confirmed! 🎉", "Your event booking has been successfully confirmed.");
    }

    protected void btnCancel_Click(object sender, EventArgs e)
    {
        SetEventStatus("Cancelled", "Inquiry Cancelled ❌", "Your event inquiry has been cancelled by the organizer.");
    }

    private void SetEventStatus(string status, string title, string msg)
    {
        int rid = Convert.ToInt32(Request.QueryString["rid"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            // 1. Update DB Status
            SqlCommand cmd = new SqlCommand("UPDATE CustomCakeRequests SET Status=@s WHERE RequestID=@rid", con);
            cmd.Parameters.AddWithValue("@s", status);
            cmd.Parameters.AddWithValue("@rid", rid);
            cmd.ExecuteNonQuery();

            // 2. Add Notification for Customer
            string qNotif = "INSERT INTO BakeNotifications (BakeUID, Title, Message, RequestID, IsRead, CreatedAt) " +
                            "SELECT BakeUID, @t, @m, @rid, 0, GETDATE() FROM CustomCakeRequests WHERE RequestID=@rid";
            SqlCommand cmdN = new SqlCommand(qNotif, con);
            cmdN.Parameters.AddWithValue("@t", title);
            cmdN.Parameters.AddWithValue("@m", msg);
            cmdN.Parameters.AddWithValue("@rid", rid);
            cmdN.ExecuteNonQuery();
        }
        LoadChat();
        ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Status: " + status + "');", true);
    }
}