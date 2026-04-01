    using System;
    using System.Data;
    using System.Data.SqlClient;
    using System.Configuration;
    using System.IO;
    using System.Web.UI;
    using System.Web.UI.WebControls; // YE LINE MISSING THI

    public partial class bakery_organizercustom : System.Web.UI.Page
    {
        string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["BakeUID"] == null)
            {
                Response.Redirect("BakeJoin.aspx");
                return;
            }
        }

        protected void btnSubmitEvent_Click(object sender, EventArgs e)
        {
            string relativePath = "uploads/events/";
            string folderPath = Server.MapPath("~/" + relativePath);

            try
            {
                if (!Directory.Exists(folderPath))
                {
                    Directory.CreateDirectory(folderPath);
                }

                string fileName = "no-theme.png";
                if (fuTheme.HasFile)
                {
                    fileName = Guid.NewGuid().ToString().Substring(0, 8) + "_" + Path.GetExtension(fuTheme.FileName);
                    fuTheme.SaveAs(folderPath + fileName);
                }

                int uid = Convert.ToInt32(Session["BakeUID"]);
                string customerName = Session["BakeName"] != null ? Session["BakeName"].ToString() : "Guest User";
                string eventType = hdnEventType.Value;

                string fullDescription = string.Format("EVENT TYPE: {0}\nGUESTS: {1}\nDATE: {2}\nVENUE: {3}\nNOTES: {4}",
                                         eventType, txtGuests.Text.Trim(), txtDate.Text.Trim(), txtVenue.Text.Trim(), txtSpecs.Text.Trim());

                using (SqlConnection con = new SqlConnection(cs))
                {
                    con.Open();
                    string qReq = @"INSERT INTO CustomCakeRequests 
                                    (ProductID, SellerID, BakeUID, CustomerName, CustomDescription, Status, ReferenceImage, RequestType, CreatedAt) 
                                    OUTPUT INSERTED.RequestID 
                                    VALUES (0, 0, @uid, @name, @desc, 'Pending', @img, 'Event', GETDATE())";

                    SqlCommand cmd = new SqlCommand(qReq, con);
                    cmd.Parameters.AddWithValue("@uid", uid);
                    cmd.Parameters.AddWithValue("@name", customerName);
                    cmd.Parameters.AddWithValue("@desc", fullDescription);
                    cmd.Parameters.AddWithValue("@img", relativePath + fileName);

                    int newRequestID = (int)cmd.ExecuteScalar();

                    string qChat = "INSERT INTO ChatMessages (RequestID, SenderType, MessageText, CreatedAt) VALUES (@rid, 'Customer', @msg, GETDATE())";
                    SqlCommand cmdChat = new SqlCommand(qChat, con);
                    cmdChat.Parameters.AddWithValue("@rid", newRequestID);
                    cmdChat.Parameters.AddWithValue("@msg", "Hi, I have sent an event inquiry for " + eventType + ". Please review it.");
                    cmdChat.ExecuteNonQuery();

                    Response.Redirect("chat.aspx?rid=" + newRequestID);
                }
            }
            catch (Exception ex)
            {
                // Ab ye error nahi dega kyunki upar namespace add kar diya hai
                Control lblControl = Page.FindControl("lblMsg");
                if (lblControl != null && lblControl is Label)
                {
                    Label myLabel = (Label)lblControl;
                    myLabel.Text = "Database Error: " + ex.Message;
                    myLabel.ForeColor = System.Drawing.Color.Red;
                }
                else
                {
                    string script = "alert('Error: " + ex.Message.Replace("'", "") + "');";
                    ClientScript.RegisterStartupScript(this.GetType(), "errorAlert", script, true);
                }
            }
        }
    }