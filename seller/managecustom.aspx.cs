using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

public partial class seller_managecustom : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
        {
            Response.Redirect("sellerauth.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadRequests();
            if (Request.QueryString["rid"] != null)
            {
                pnlDetails.Visible = true;
                pnlNoSelection.Visible = false;
                LoadRequestDetails(Request.QueryString["rid"]);
                LoadChat(Request.QueryString["rid"]);
            }
            else
            {
                pnlDetails.Visible = false;
                pnlNoSelection.Visible = true;
            }
        }
    }

    private void LoadRequests()
    {
        int sid = Convert.ToInt32(Session["SellerID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"SELECT r.RequestID, r.CreatedAt, r.CustomerName, r.BakeUID,
                         p.ProductName, p.ProductImage
                         FROM CustomCakeRequests r 
                         INNER JOIN SellerProducts p ON r.ProductID = p.ProductID 
                         WHERE r.SellerID = @sid 
                         ORDER BY r.CreatedAt DESC";

            SqlDataAdapter sda = new SqlDataAdapter(q, con);
            sda.SelectCommand.Parameters.AddWithValue("@sid", sid);
            DataTable dt = new DataTable();
            sda.Fill(dt);
            rptRequestList.DataSource = dt;
            rptRequestList.DataBind();
            litCount.Text = dt.Rows.Count.ToString();
        }
    }

    private void LoadRequestDetails(string rid)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT r.*, p.ProductName FROM CustomCakeRequests r INNER JOIN SellerProducts p ON r.ProductID = p.ProductID WHERE r.RequestID = @rid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@rid", rid);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                litProdName.Text = dr["ProductName"].ToString();
                imgRef.Src = ResolveUrl("~/" + dr["ReferenceImage"].ToString());
            }
        }
    }

    private void LoadChat(string rid)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT * FROM ChatMessages WHERE RequestID = @rid ORDER BY CreatedAt ASC";
            SqlDataAdapter sda = new SqlDataAdapter(q, con);
            sda.SelectCommand.Parameters.AddWithValue("@rid", rid);
            DataTable dt = new DataTable();
            sda.Fill(dt);
            rptChatMsgs.DataSource = dt;
            rptChatMsgs.DataBind();
        }
    }

    protected void btnSend_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrEmpty(txtSellerMsg.Text) || Request.QueryString["rid"] == null) return;
        int rid = Convert.ToInt32(Request.QueryString["rid"]);

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            SqlTransaction trans = con.BeginTransaction();
            try
            {
                string qMsg = (hdnEditID.Value == "0")
                    ? "INSERT INTO ChatMessages (RequestID, SenderType, MessageText) VALUES (@rid, 'Seller', @msg)"
                    : "UPDATE ChatMessages SET MessageText=@msg WHERE MsgID=@mid";

                SqlCommand cmdMsg = new SqlCommand(qMsg, con, trans);
                cmdMsg.Parameters.AddWithValue("@rid", rid);
                cmdMsg.Parameters.AddWithValue("@msg", txtSellerMsg.Text.Trim());
                cmdMsg.Parameters.AddWithValue("@mid", hdnEditID.Value);
                cmdMsg.ExecuteNonQuery();

                if (hdnEditID.Value == "0")
                {
                    string qNotify = @"INSERT INTO BakeNotifications (BakeUID, Title, Message, RequestID, IsRead) 
                                       SELECT BakeUID, 'New Message from Bakery', @msg, @rid, 0 
                                       FROM CustomCakeRequests WHERE RequestID = @rid";
                    SqlCommand cmdN = new SqlCommand(qNotify, con, trans);
                    cmdN.Parameters.AddWithValue("@msg", txtSellerMsg.Text.Trim());
                    cmdN.Parameters.AddWithValue("@rid", rid);
                    cmdN.ExecuteNonQuery();
                }
                trans.Commit();
            }
            catch { trans.Rollback(); }
        }
        txtSellerMsg.Text = ""; hdnEditID.Value = "0"; LoadChat(rid.ToString());
    }

    protected void rptChatMsgs_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        string mid = e.CommandArgument.ToString();
        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            if (e.CommandName == "DeleteMsg")
                new SqlCommand("DELETE FROM ChatMessages WHERE MsgID=" + mid, con).ExecuteNonQuery();
            else if (e.CommandName == "EditMsg")
            {
                txtSellerMsg.Text = new SqlCommand("SELECT MessageText FROM ChatMessages WHERE MsgID=" + mid, con).ExecuteScalar().ToString();
                hdnEditID.Value = mid;
                txtSellerMsg.Focus();
            }
        }
        LoadChat(Request.QueryString["rid"]);
    }

    protected void btnClearChat_Click(object sender, EventArgs e)
    {
        if (Request.QueryString["rid"] == null) return;
        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            new SqlCommand("DELETE FROM ChatMessages WHERE RequestID=" + Request.QueryString["rid"], con).ExecuteNonQuery();
        }
        LoadChat(Request.QueryString["rid"]);
    }

    protected void btnMarkDone_Click(object sender, EventArgs e)
    {
        if (Request.QueryString["rid"] == null) return;
        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            new SqlCommand("UPDATE CustomCakeRequests SET Status='Accepted' WHERE RequestID=" + Request.QueryString["rid"], con).ExecuteNonQuery();
        }
        LoadRequests();
    }

    protected void tmrChat_Tick(object sender, EventArgs e)
    {
        if (Request.QueryString["rid"] != null) LoadChat(Request.QueryString["rid"]);
    }
}