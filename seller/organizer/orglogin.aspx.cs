using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Net;
using System.Net.Mail;

public partial class seller_orglogin : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            lblMsg.Text = "";
            lblForgotMsg.Text = "";
        }
    }

    // ================= LOGIN =================
    protected void btnLogin_Click(object sender, EventArgs e)
    {
        lblMsg.Text = "";

        string input = txtLogin.Text.Trim().ToLower();
        string pass = txtPass.Text.Trim();

        if (string.IsNullOrEmpty(input) || string.IsNullOrEmpty(pass))
        {
            ShowMainMsg("Email aur Password dono zaruri hain!", "Red");
            return;
        }

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();

            string query = @"
            SELECT OrgID, OrgFullName 
            FROM BakeOrganizers 
            WHERE 
            (LOWER(LTRIM(RTRIM(OrgEmail)))=@input OR LTRIM(RTRIM(OrgPhone))=@input)
            AND LTRIM(RTRIM(OrgPassword))=@pass";

            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@input", input);
            cmd.Parameters.AddWithValue("@pass", pass);

            SqlDataReader dr = cmd.ExecuteReader();

            if (dr.Read())
            {
                Session["OrgID"] = dr["OrgID"].ToString();   // ✅ FIXED
                Session["OrgName"] = dr["OrgFullName"].ToString();
                Session["UserType"] = "Organizer";

                dr.Close();

                Response.Redirect("orgdashboard.aspx");
            }
            else
            {
                ShowMainMsg("Email/Phone ya Password galat hai!", "Red");
            }
        }
    }

    // ================= FORGOT PASSWORD =================
    protected void btnSendResetOTP_Click(object sender, EventArgs e)
    {
        string email = txtForgotEmail.Text.Trim().ToLower();

        if (string.IsNullOrEmpty(email))
        {
            ShowForgotMsg("Email daalo pehle!", "Red");
            return;
        }

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();

            SqlCommand cmd = new SqlCommand("SELECT COUNT(*) FROM BakeOrganizers WHERE LOWER(OrgEmail)=@e", con);
            cmd.Parameters.AddWithValue("@e", email);

            if ((int)cmd.ExecuteScalar() > 0)
            {
                string otp = new Random().Next(100000, 999999).ToString();

                Session["ResetOTP"] = otp;
                Session["ResetEmail"] = email;

                if (SendEmail(email, otp))
                {
                    pnlForgotEmail.Visible = false;
                    pnlResetFields.Visible = true;
                    ShowForgotMsg("OTP bhej diya hai!", "Green");
                }
                else
                {
                    ShowForgotMsg("Email send fail!", "Red");
                }
            }
            else
            {
                ShowForgotMsg("Email exist nahi karta!", "Red");
            }
        }

        upForgot.Update();
    }

    // ================= RESET PASSWORD =================
    protected void btnFinalReset_Click(object sender, EventArgs e)
    {
        if (Session["ResetOTP"] == null)
        {
            ShowForgotMsg("Session expired!", "Red");
            return;
        }

        if (txtResetOTP.Text.Trim() != Session["ResetOTP"].ToString())
        {
            ShowForgotMsg("Galat OTP!", "Red");
            return;
        }

        string newPass = txtNewPass.Text.Trim();

        if (newPass.Length < 6)
        {
            ShowForgotMsg("Min 6 characters!", "Red");
            return;
        }

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();

            SqlCommand cmd = new SqlCommand("UPDATE BakeOrganizers SET OrgPassword=@p WHERE LOWER(OrgEmail)=@e", con);
            cmd.Parameters.AddWithValue("@p", newPass);
            cmd.Parameters.AddWithValue("@e", Session["ResetEmail"].ToString());

            cmd.ExecuteNonQuery();
        }

        ShowForgotMsg("Password update ho gaya!", "Green");

        pnlResetFields.Visible = false;
        pnlForgotEmail.Visible = true;

        Session.Remove("ResetOTP");
        Session.Remove("ResetEmail");

        upForgot.Update();
    }

    // ================= EMAIL =================
    private bool SendEmail(string toEmail, string otp)
    {
        try
        {
            string fromEmail = "mrparikshitmathur@gmail.com";
            string fromPass = "vojhhijxkmvlmdgi";

            ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072;

            MailMessage mail = new MailMessage();
            mail.From = new MailAddress(fromEmail, "BakeLab Organizer");
            mail.To.Add(toEmail);
            mail.Subject = "OTP Verification";
            mail.Body = "Your OTP is: " + otp;

            SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587);
            smtp.Credentials = new NetworkCredential(fromEmail, fromPass);
            smtp.EnableSsl = true;
            smtp.Send(mail);

            return true;
        }
        catch
        {
            return false;
        }
    }

    // ================= UI =================
    private void ShowMainMsg(string msg, string color)
    {
        lblMsg.Text = msg;
        lblMsg.ForeColor = System.Drawing.Color.FromName(color);
    }

    private void ShowForgotMsg(string msg, string color)
    {
        lblForgotMsg.Text = msg;
        lblForgotMsg.ForeColor = System.Drawing.Color.FromName(color);
    }
}