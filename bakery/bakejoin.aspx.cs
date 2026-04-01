using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Net;
using System.Net.Mail;
using System.Web;

public partial class BakeJoin : System.Web.UI.Page
{
    // Web.config se connection string uthayega
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            lblMsg.Text = "";
            // Agar user pehle se login hai toh seedha home pe bhej do
            if (Request.Cookies["BakeUserID"] != null || Session["BakeUID"] != null)
            {
                Response.Redirect("index.aspx");
            }
        }
    }

    // ==========================================
    // STEP 1: Registration Check & Send OTP
    // ==========================================
    protected void btnRegSend_Click(object sender, EventArgs e)
    {
        string email = txtRegEmail.Text.Trim();
        string name = txtRegName.Text.Trim();
        string phone = txtRegPhone.Text.Trim();

        if (string.IsNullOrEmpty(name) || string.IsNullOrEmpty(phone) || string.IsNullOrEmpty(email))
        {
            ShowMessage("Arey bhai, saari details bharna zaroori hai!", true);
            return;
        }

        try
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                // Check if user already exists
                SqlCommand chk = new SqlCommand("SELECT COUNT(*) FROM BakeUsers WHERE BakeEmail=@e OR BakePhone=@p", con);
                chk.Parameters.AddWithValue("@e", email);
                chk.Parameters.AddWithValue("@p", phone);
                int userCount = (int)chk.ExecuteScalar();

                if (userCount > 0)
                {
                    ShowMessage("Ye Email ya Phone pehle se registered hai. Login karo bhai! 😅", true);
                    return;
                }

                // Agar naya user hai toh 6-digit OTP
                string otp = new Random().Next(100000, 999999).ToString();
                Session["RegOTP"] = otp;
                Session["TempUser"] = new string[] { name, phone, email };

                // OTP Email bhejna
                bool isSent = SendPremiumEmail(email, otp, name, "Account Verification 🔐");

                if (isSent)
                {
                    pnlReg1.Visible = false;
                    pnlReg2.Visible = true;
                    ShowMessage("Done! Check kar apna inbox, OTP bhej diya hai. ✅", false);
                }
                else
                {
                    ShowMessage("Email bhejne mein thodi dikkat hui, details check karo.", true);
                }
            }
        }
        catch (Exception ex)
        {
            ShowMessage("System Error: " + ex.Message, true);
        }
    }

    // ==========================================
    // STEP 2: Verify OTP & Insert into Database
    // ==========================================
    protected void btnRegVerify_Click(object sender, EventArgs e)
    {
        if (Session["RegOTP"] == null || Session["TempUser"] == null)
        {
            ShowMessage("Session expire ho gaya, firse try karo. 🔄", true);
            return;
        }

        if (txtRegOtp.Text.Trim() == Session["RegOTP"].ToString())
        {
            string[] data = (string[])Session["TempUser"];

            try
            {
                using (SqlConnection con = new SqlConnection(cs))
                {
                    con.Open();
                    // Naya user insert karo aur ID wapas lo
                    string query = @"INSERT INTO BakeUsers (BakeFullName, BakePhone, BakeEmail, JoinedDate) 
                                     VALUES (@n, @p, @e, GETDATE()); 
                                     SELECT SCOPE_IDENTITY();";

                    SqlCommand cmd = new SqlCommand(query, con);
                    cmd.Parameters.AddWithValue("@n", data[0]);
                    cmd.Parameters.AddWithValue("@p", data[1]);
                    cmd.Parameters.AddWithValue("@e", data[2]);

                    object result = cmd.ExecuteScalar();
                    if (result != null)
                    {
                        string uid = result.ToString();

                        // 1. Session Set Karo
                        Session["BakeUID"] = uid;
                        Session["BakeName"] = data[0];

                        // 2. Login Cookie set karo (30 din ke liye)
                        HttpCookie cookie = new HttpCookie("BakeUserID", uid);
                        cookie.Expires = DateTime.Now.AddDays(30);
                        Response.Cookies.Add(cookie);

                        // Welcome Email
                        SendPremiumEmail(data[2], "", data[0], "Welcome to BakeLab Family! 🧁");

                        // Clear session and redirect
                        Session.Remove("RegOTP");
                        Session.Remove("TempUser");

                        Response.Redirect("index.aspx");
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Database Error: " + ex.Message, true);
            }
        }
        else
        {
            ShowMessage("Galat OTP dala hai, dhyan se dekh email! ❌", true);
        }
    }

    // ==========================================
    // HELPER: UI MESSAGE HANDLER
    // ==========================================
    private void ShowMessage(string msg, bool isError)
    {
        lblMsg.Text = msg;
        lblMsg.ForeColor = isError ? System.Drawing.Color.Red : System.Drawing.Color.Green;
    }

    // ==========================================
    // PREMIUM EMAIL TEMPLATE (Updated with Error Handling)
    // ==========================================
    bool SendPremiumEmail(string to, string otp, string user, string type)
    {
        try
        {
            string fromEmail = "mrparikshitmathur@gmail.com";
            string fromPass = "vojhhijxkmvlmdgi"; // App Password

            MailMessage mail = new MailMessage();
            mail.From = new MailAddress(fromEmail, "BakeLab Team 🧁");
            mail.To.Add(to);
            mail.Subject = "BakeLab | " + type;

            string bodyContent = !string.IsNullOrEmpty(otp)
                ? "Aapka registration code niche diya gaya hai:<br/><h1 style='color:#ff4d6d; letter-spacing:5px; font-size:40px;'>" + otp + "</h1>"
                : "<h1>Registration Successful! 🥐</h1><p>Welcome to the family. Ab maze se fresh cakes order karo!</p>";

            mail.Body = string.Format(@"
                <div style='font-family:sans-serif; max-width:500px; margin:20px auto; border:2px solid #ff4d6d; border-radius:20px; overflow:hidden; box-shadow:0 10px 20px rgba(0,0,0,0.1);'>
                    <div style='background:#ff4d6d; padding:25px; text-align:center; color:white;'>
                        <h1 style='margin:0;'>🧁 BakeLab</h1>
                        <p style='margin:0; opacity:0.8;'>Premium Bakery Experience</p>
                    </div>
                    <div style='padding:40px; text-align:center; background:#fff;'>
                        <h3 style='color:#333;'>Hello {0},</h3>
                        <div style='color:#555; font-size:16px; line-height:1.6;'>
                            {1}
                        </div>
                        <hr style='border:none; border-top:1px solid #eee; margin:30px 0;'/>
                        <p style='color:#999; font-size:12px;'>Ye email BakeLab Security system ki taraf se bheja gaya hai. Agar aapne ye request nahi ki toh kripya ise ignore karein.</p>
                    </div>
                    <div style='background:#f9f9f9; padding:15px; text-align:center; color:#999; font-size:11px;'>
                        &copy; 2026 BakeLab India. All rights reserved.
                    </div>
                </div>", user, bodyContent);

            mail.IsBodyHtml = true;

            using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
            {
                smtp.Credentials = new NetworkCredential(fromEmail, fromPass);
                smtp.EnableSsl = true;
                smtp.Send(mail);
            }
            return true;
        }
        catch { return false; }
    }
}