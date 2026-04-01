using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class bakery_chat : System.Web.UI.Page
{
    // Single definition of Connection String
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["BakeUID"] == null) { Response.Redirect("BakeJoin.aspx"); return; }

        if (!IsPostBack)
        {
            LoadChatList();
            if (Request.QueryString["rid"] != null)
            {
                pnlChatWindow.Visible = true;
                pnlNoSelection.Visible = false;
                LoadHeaderInfo(Request.QueryString["rid"]);
                LoadMessages(Request.QueryString["rid"]);
                MarkAsRead(Request.QueryString["rid"]);
            }
        }
    }

    private void LoadChatList()
    {
        int uid = Convert.ToInt32(Session["BakeUID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"SELECT r.RequestID, r.CreatedAt, r.Status, r.ProductID,
                         CASE WHEN r.ProductID = 0 THEN 'Event Inquiry' ELSE p.ProductName END as DisplayName,
                         CASE WHEN r.ProductID = 0 THEN r.ReferenceImage ELSE p.ProductImage END as DisplayImage,
                         CASE 
                            WHEN r.ProductID = 0 AND r.SellerID > 0 THEN org.OrgFullName
                            WHEN r.ProductID = 0 THEN 'Waiting for Organizer...'
                            ELSE ISNULL(sd.ShopName, s.FullName) 
                         END as PartyName,
                         (SELECT COUNT(*) FROM BakeNotifications WHERE RequestID = r.RequestID AND IsRead = 0) as UnreadCount
                         FROM CustomCakeRequests r
                         LEFT JOIN SellerProducts p ON r.ProductID = p.ProductID
                         LEFT JOIN Sellers s ON r.SellerID = s.SellerID
                         LEFT JOIN SellerDetails sd ON s.SellerID = sd.SellerID
                         LEFT JOIN BakeOrganizers org ON r.SellerID = org.OrgID
                         WHERE r.BakeUID = @uid ORDER BY r.CreatedAt DESC";

            SqlDataAdapter da = new SqlDataAdapter(q, con);
            da.SelectCommand.Parameters.AddWithValue("@uid", uid);
            DataTable dt = new DataTable();
            da.Fill(dt);
            rptChatList.DataSource = dt;
            rptChatList.DataBind();
        }
    }

    private void LoadHeaderInfo(string rid)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"SELECT r.ProductID, r.Status, org.OrgFullName, org.OrgPhone, org.OrgProfileImg,
                         p.ProductName, p.ProductImage, ISNULL(sd.ShopName, s.FullName) as BakerName
                         FROM CustomCakeRequests r
                         LEFT JOIN SellerProducts p ON r.ProductID = p.ProductID
                         LEFT JOIN Sellers s ON r.SellerID = s.SellerID
                         LEFT JOIN SellerDetails sd ON s.SellerID = sd.SellerID
                         LEFT JOIN BakeOrganizers org ON r.SellerID = org.OrgID
                         WHERE r.RequestID = @rid";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@rid", rid);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                if (Convert.ToInt32(dr["ProductID"]) == 0)
                {
                    bool assigned = dr["OrgFullName"] != DBNull.Value;
                    litTopBakerName.Text = assigned ? "<b>" + dr["OrgFullName"].ToString() + "</b> | <i class='fa fa-phone'></i> " + dr["OrgPhone"].ToString() : "Finding Organizer...";
                    imgTopBaker.Src = assigned && dr["OrgProfileImg"] != DBNull.Value ? ResolveUrl("~/" + dr["OrgProfileImg"]) : ResolveUrl("~/images/event-default.png");
                }
                else
                {
                    litTopBakerName.Text = "<b>" + dr["BakerName"].ToString() + "</b> (" + dr["ProductName"].ToString() + ")";
                    imgTopBaker.Src = ResolveUrl("~/" + dr["ProductImage"].ToString());
                }
            }
        }
    }

    private void LoadMessages(string rid)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT * FROM ChatMessages WHERE RequestID = @rid ORDER BY CreatedAt ASC";
            SqlDataAdapter da = new SqlDataAdapter(q, con);
            da.SelectCommand.Parameters.AddWithValue("@rid", rid);
            DataTable dt = new DataTable();
            da.Fill(dt);
            rptMessages.DataSource = dt;
            rptMessages.DataBind();
        }
    }

    protected void btnSend_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrEmpty(txtUserMsg.Text.Trim()) || Request.QueryString["rid"] == null) return;
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "INSERT INTO ChatMessages (RequestID, SenderType, MessageText, CreatedAt) VALUES (@rid, 'Customer', @msg, GETDATE())";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@rid", Request.QueryString["rid"]);
            cmd.Parameters.AddWithValue("@msg", txtUserMsg.Text.Trim());
            con.Open();
            cmd.ExecuteNonQuery();
        }
        txtUserMsg.Text = "";
        LoadMessages(Request.QueryString["rid"]);
    }

    private void MarkAsRead(string rid)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "UPDATE BakeNotifications SET IsRead = 1 WHERE RequestID = @rid AND BakeUID = @uid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@rid", rid);
            cmd.Parameters.AddWithValue("@uid", Session["BakeUID"]);
            con.Open();
            cmd.ExecuteNonQuery();
        }
    }

    protected void tmrChat_Tick(object sender, EventArgs e)
    {
        if (Request.QueryString["rid"] != null) LoadMessages(Request.QueryString["rid"]);
    }
}