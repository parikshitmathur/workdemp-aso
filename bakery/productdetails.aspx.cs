using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

public partial class bakery_productdetails : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Request.QueryString["id"] == null) Response.Redirect("index.aspx");
        string pid = Request.QueryString["id"];

        if (!IsPostBack)
        {
            LoadCoreData(pid);
            BindTop5Reviews(pid);
            LoadInternalChat(pid);
        }
    }

    private void LoadCoreData(string pid)
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"SELECT p.*, s.Phone, sd.*, s.CanSelfDeliver FROM SellerProducts p 
                         INNER JOIN Sellers s ON p.SellerID = s.SellerID 
                         LEFT JOIN SellerDetails sd ON s.SellerID = sd.SellerID WHERE p.ProductID = @id";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@id", pid);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                int sid = Convert.ToInt32(dr["SellerID"]);
                hdnSellerID.Value = sid.ToString(); // Seller ID hidden field mein store karli
                litProductName.Text = dr["ProductName"].ToString();
                litPrice.Text = Convert.ToDecimal(dr["Price"]).ToString("N0");
                litFullDesc.Text = dr["Description"].ToString();
                imgMain.ImageUrl = ResolveUrl("~/" + dr["ProductImage"].ToString());

                string shop = dr["ShopName"].ToString();
                litShopHeader.Text = shop;
                litShopName.Text = shop;
                litLocation.Text = dr["AddressLine"].ToString() + ", " + dr["City"].ToString();
                litExp.Text = dr["YearsExperience"].ToString() + " Years";

                bool canDeliver = dr["CanSelfDeliver"] != DBNull.Value && Convert.ToBoolean(dr["CanSelfDeliver"]);
                phDeliveryOption.Visible = canDeliver;
                phTakeawayOnly.Visible = !canDeliver;
                litDeliveryStatus.Text = canDeliver ? "Home Delivery & Takeaway Available ✅" : "Only Self-Takeaway Available 🏪";

                lnkPhone.HRef = "tel:" + dr["Phone"].ToString();
                lnkWhatsapp.HRef = "https://wa.me/91" + dr["WhatsAppNumber"].ToString();
                dr.Close();

                BindBakeryTopReviews(sid);
                BindSuggestions(sid, pid);
            }
        }
    }

    protected void btnSendChat_Click(object sender, EventArgs e)
    {
        if (Session["BakeUID"] == null) { Response.Redirect("BakeJoin.aspx"); return; }
        if (string.IsNullOrEmpty(txtChatMsg.Text)) return;

        string pid = Request.QueryString["id"];
        string uid = Session["BakeUID"].ToString();
        string sid = hdnSellerID.Value;

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            // 1. Pehle check karo kya koi existing CustomRequest hai?
            string checkQ = "SELECT TOP 1 RequestID FROM CustomCakeRequests WHERE ProductID=@pid AND BakeUID=@uid ORDER BY CreatedAt DESC";
            SqlCommand cmdCheck = new SqlCommand(checkQ, con);
            cmdCheck.Parameters.AddWithValue("@pid", pid);
            cmdCheck.Parameters.AddWithValue("@uid", uid);
            object reqIdObj = cmdCheck.ExecuteScalar();
            int reqId;

            if (reqIdObj == null)
            {
                // Naya request create karo agar pehle kabhi baat nahi hui
                string createQ = "INSERT INTO CustomCakeRequests (ProductID, SellerID, BakeUID, CustomerName, CustomDescription, Status) OUTPUT INSERTED.RequestID VALUES (@pid, @sid, @uid, @name, 'Inquiry through chat', 'Pending')";
                SqlCommand cmdCreate = new SqlCommand(createQ, con);
                cmdCreate.Parameters.AddWithValue("@pid", pid);
                cmdCreate.Parameters.AddWithValue("@sid", sid);
                cmdCreate.Parameters.AddWithValue("@uid", uid);
                cmdCreate.Parameters.AddWithValue("@name", Session["BakeName"] ?? "Guest");
                reqId = (int)cmdCreate.ExecuteScalar();
            }
            else
            {
                reqId = (int)reqIdObj;
            }

            // 2. Chat Message Save Karo
            string msgQ = "INSERT INTO ChatMessages (RequestID, SenderType, MessageText) VALUES (@rid, 'Customer', @msg)";
            SqlCommand cmdMsg = new SqlCommand(msgQ, con);
            cmdMsg.Parameters.AddWithValue("@rid", reqId);
            cmdMsg.Parameters.AddWithValue("@msg", txtChatMsg.Text.Trim());
            cmdMsg.ExecuteNonQuery();
        }

        txtChatMsg.Text = "";
        LoadInternalChat(pid);
    }

    private void LoadInternalChat(string pid)
    {
        if (Session["BakeUID"] == null) return;
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"SELECT * FROM ChatMessages WHERE RequestID = 
                        (SELECT TOP 1 RequestID FROM CustomCakeRequests 
                         WHERE ProductID=@pid AND BakeUID=@uid ORDER BY CreatedAt DESC) 
                        ORDER BY CreatedAt ASC";
            SqlDataAdapter da = new SqlDataAdapter(q, con);
            da.SelectCommand.Parameters.AddWithValue("@pid", pid);
            da.SelectCommand.Parameters.AddWithValue("@uid", Session["BakeUID"]);
            DataTable dt = new DataTable(); da.Fill(dt);
            rptChat.DataSource = dt; rptChat.DataBind();
        }
    }

    protected void btnAddToCart_Click(object sender, EventArgs e)
    {
        // Login check zaroori hai kyunki database mein BakeUID chahiye
        if (Session["BakeUID"] == null)
        {
            Response.Redirect("BakeJoin.aspx?returnurl=" + Request.Url.PathAndQuery);
            return;
        }

        int pid = Convert.ToInt32(Request.QueryString["id"]);
        int uid = Convert.ToInt32(Session["BakeUID"]);

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();

            // 1. Pehle check karo kya ye product pehle se cart mein hai?
            string checkQ = "SELECT CartID, Qty FROM BakeryUserCart WHERE BakeUID=@uid AND ProductID=@pid";
            SqlCommand cmdCheck = new SqlCommand(checkQ, con);
            cmdCheck.Parameters.AddWithValue("@uid", uid);
            cmdCheck.Parameters.AddWithValue("@pid", pid);

            SqlDataReader dr = cmdCheck.ExecuteReader();

            if (dr.Read())
            {
                // 2. Agar hai toh sirf Quantity badhao
                int cartId = Convert.ToInt32(dr["CartID"]);
                dr.Close(); // Reader close karna zaroori hai naya query chalane se pehle

                string updateQ = "UPDATE BakeryUserCart SET Qty = Qty + 1, UpdatedAt = GETDATE() WHERE CartID = @cid";
                SqlCommand cmdUpdate = new SqlCommand(updateQ, con);
                cmdUpdate.Parameters.AddWithValue("@cid", cartId);
                cmdUpdate.ExecuteNonQuery();
            }
            else
            {
                // 3. Agar nahi hai toh naya row insert karo
                dr.Close();
                string insertQ = "INSERT INTO BakeryUserCart (BakeUID, ProductID, Qty, AddedAt, UpdatedAt) VALUES (@uid, @pid, 1, GETDATE(), GETDATE())";
                SqlCommand cmdInsert = new SqlCommand(insertQ, con);
                cmdInsert.Parameters.AddWithValue("@uid", uid);
                cmdInsert.Parameters.AddWithValue("@pid", pid);
                cmdInsert.ExecuteNonQuery();
            }
        }

        // Success ke baad Cart page par bhej do
        Response.Redirect("Cart.aspx");
    }

    private DataTable CreateCartTable()
    {
        DataTable dt = new DataTable();
        dt.Columns.Add("ProductID", typeof(int));
        dt.Columns.Add("ProductName", typeof(string));
        dt.Columns.Add("ProductImage", typeof(string));
        dt.Columns.Add("ShopName", typeof(string));
        dt.Columns.Add("Price", typeof(double));
        dt.Columns.Add("Qty", typeof(int));
        return dt;
    }

    // BindSuggestions, BindTop5Reviews, BindBakeryTopReviews, btnSubmitReview_Click same as before...
    private void BindSuggestions(int sid, string pid) { using (SqlConnection con = new SqlConnection(cs)) { SqlDataAdapter da = new SqlDataAdapter("SELECT TOP 8 ProductID, ProductName, ProductImage, Price FROM SellerProducts WHERE SellerID=@sid AND ProductID<>@pid", con); da.SelectCommand.Parameters.AddWithValue("@sid", sid); da.SelectCommand.Parameters.AddWithValue("@pid", pid); DataTable dt = new DataTable(); da.Fill(dt); rptSuggestions.DataSource = dt; rptSuggestions.DataBind(); } }
    private void BindTop5Reviews(string pid) { using (SqlConnection con = new SqlConnection(cs)) { SqlDataAdapter da = new SqlDataAdapter("SELECT TOP 5 * FROM ProductReviews WHERE ProductID=@id ORDER BY CreatedAt DESC", con); da.SelectCommand.Parameters.AddWithValue("@id", pid); DataTable dt = new DataTable(); da.Fill(dt); if (dt.Rows.Count > 0) { rptTop5Reviews.DataSource = dt; rptTop5Reviews.DataBind(); litNoReview.Visible = false; } else { litNoReview.Text = "<p class='small text-muted italic'>No feedback yet. Be the first!</p>"; } } }
    private void BindBakeryTopReviews(int sid) { using (SqlConnection con = new SqlConnection(cs)) { string q = @"SELECT TOP 5 r.ReviewText, r.Rating, r.CustomerName, p.ProductName, p.ProductImage FROM ProductReviews r INNER JOIN SellerProducts p ON r.ProductID = p.ProductID WHERE p.SellerID = @sid ORDER BY r.Rating DESC, r.CreatedAt DESC"; SqlDataAdapter da = new SqlDataAdapter(q, con); da.SelectCommand.Parameters.AddWithValue("@sid", sid); DataTable dt = new DataTable(); da.Fill(dt); rptBakeryTopReviews.DataSource = dt; rptBakeryTopReviews.DataBind(); } }
    protected void btnSubmitReview_Click(object sender, EventArgs e) { string pid = Request.QueryString["id"]; if (string.IsNullOrEmpty(txtReviewerName.Text) || string.IsNullOrEmpty(txtReviewMsg.Text)) return; using (SqlConnection con = new SqlConnection(cs)) { string q = "INSERT INTO ProductReviews (ProductID, CustomerName, Rating, ReviewText, CreatedAt) VALUES (@pid, @n, @r, @m, GETDATE())"; SqlCommand cmd = new SqlCommand(q, con); cmd.Parameters.AddWithValue("@pid", pid); cmd.Parameters.AddWithValue("@n", txtReviewerName.Text.Trim()); cmd.Parameters.AddWithValue("@r", ddlRating.SelectedValue); cmd.Parameters.AddWithValue("@m", txtReviewMsg.Text.Trim()); con.Open(); cmd.ExecuteNonQuery(); } txtReviewerName.Text = ""; txtReviewMsg.Text = ""; lblReviewStatus.Text = "Thanks for your feedback! ✨"; BindTop5Reviews(pid); }
}