using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Net;
using System.Net.Mail;

public partial class seller_orglogin : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
    }

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        string input = txtLogin.Text.Trim();
        string pass = txtPass.Text.Trim();

        if (input == "" || pass == "") { ShowMainMsg("Email aur Password zaruri hai!", "Red"); return; }

        using (SqlConnection con = new SqlConnection(cs))
        {
            // Note: Use hashed passwords in production!
            string q = "SELECT OrgID, OrgFullName FROM BakeOrganizers WHERE (OrgEmail=@i OR OrgPhone=@i) AND OrgPassword=@p";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@i", input);
            cmd.Parameters.AddWithValue("@p", pass);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();

            if (dr.Read())
            {
                Session["SellerID"] = dr["OrgID"].ToString(); // Matches your Dashboard code
                Session["OrgName"] = dr["OrgFullName"].ToString();
                Session["UserType"] = "Organizer";
                Response.Redirect("orgdashboard.aspx");
            }
            else
            {
                ShowMainMsg("Ghalat credentials!", "Red");
            }
        }
    }

    protected void btnSendResetOTP_Click(object sender, EventArgs e)
    {
        string email = txtForgotEmail.Text.Trim();
        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlCommand cmd = new SqlCommand("SELECT COUNT(*) FROM BakeOrganizers WHERE OrgEmail=@e", con);
            cmd.Parameters.AddWithValue("@e", email);
            con.Open();
            if ((int)cmd.ExecuteScalar() > 0)
            {
                Random rand = new Random();
                string otp = rand.Next(100000, 999999).ToString();
                Session["Reset_OTP"] = otp;
                Session["Reset_Email"] = email;

                if (SendEmail(email, otp))
                {
                    pnlForgotEmail.Visible = false;
                    pnlResetFields.Visible = true;
                    ShowForgotMsg("OTP bhej diya gaya hai!", "Green");
                }
                else { ShowForgotMsg("Mail send nahi hua. SMTP check karein.", "Red"); }
            }
            else { ShowForgotMsg("Email nahi mila!", "Red"); }
        }
        upForgot.Update(); // IMPORTANT: Refresh only the modal content
    }

    protected void btnFinalReset_Click(object sender, EventArgs e)
    {
        if (Session["Reset_OTP"] != null && txtResetOTP.Text.Trim() == Session["Reset_OTP"].ToString())
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand("UPDATE BakeOrganizers SET OrgPassword=@p WHERE OrgEmail=@e", con);
                cmd.Parameters.AddWithValue("@p", txtNewPass.Text.Trim());
                cmd.Parameters.AddWithValue("@e", Session["Reset_Email"].ToString());
                con.Open();
                cmd.ExecuteNonQuery();
                ShowForgotMsg("Password update ho gaya! Ab login karein.", "Green");
                pnlResetFields.Visible = false;
                pnlForgotEmail.Visible = true;
            }
        }
        else { ShowForgotMsg("Invalid OTP!", "Red"); }
        upForgot.Update();
    }

    private bool SendEmail(string toEmail, string otp)
    {
        try
        {
            MailMessage mail = new MailMessage();
            SmtpClient smtp = new SmtpClient(ConfigurationManager.AppSettings["SmtpHost"]);
            mail.From = new MailAddress(ConfigurationManager.AppSettings["SmtpUsername"], "BakeLab");
            mail.To.Add(toEmail);
            mail.Subject = "Password Reset OTP";
            mail.Body = "Aapka OTP hai: " + otp;
            smtp.Port = Convert.ToInt32(ConfigurationManager.AppSettings["SmtpPort"]);
            smtp.Credentials = new NetworkCredential(ConfigurationManager.AppSettings["SmtpUsername"], ConfigurationManager.AppSettings["SmtpPassword"]);
            smtp.EnableSsl = true;
            smtp.Send(mail);
            return true;
        }
        catch { return false; }
    }

    private void ShowMainMsg(string msg, string color) { lblMsg.Text = msg; lblMsg.ForeColor = System.Drawing.Color.FromName(color); }
    private void ShowForgotMsg(string msg, string color) { lblForgotMsg.Text = msg; lblForgotMsg.ForeColor = System.Drawing.Color.FromName(color); }
}