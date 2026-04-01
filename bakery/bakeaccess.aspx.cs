using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Net;
using System.Net.Mail;
using System.Web;

public partial class BakeAccess : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void btnLogSend_Click(object sender, EventArgs e)
    {
        string email = txtLogEmail.Text.Trim();
        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlCommand cmd = new SqlCommand("SELECT BakeUID, BakeFullName FROM BakeUsers WHERE BakeEmail=@e", con);
            cmd.Parameters.AddWithValue("@e", email);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                string otp = new Random().Next(100000, 999999).ToString();
                Session["LogOTP"] = otp;
                Session["LogUID"] = dr["BakeUID"].ToString();
                SendSimpleMail(email, otp, dr["BakeFullName"].ToString());
                pnlLog1.Visible = false; pnlLog2.Visible = true;
                lblLogMsg.Text = "OTP sent!";
            }
            else { lblLogMsg.Text = "Email not found! Register first."; }
        }
    }

    protected void btnLogVerify_Click(object sender, EventArgs e)
    {
        if (txtLogOtp.Text == Session["LogOTP"].ToString())
        {
            HttpCookie cookie = new HttpCookie("BakeUserID", Session["LogUID"].ToString());
            cookie.Expires = DateTime.Now.AddDays(30);
            Response.Cookies.Add(cookie);
            Response.Redirect("index.aspx");
        }
        else { lblLogMsg.Text = "Invalid OTP!"; }
    }

    void SendSimpleMail(string to, string otp, string name)
    {
        MailMessage mail = new MailMessage("mrparikshitmathur@gmail.com", to);
        mail.Subject = "BakeLab | Login OTP";
        mail.Body = "<div style='font-family:sans-serif; border:2px solid #1e293b; padding:20px; border-radius:15px; text-align:center;'><h2>BakeLab</h2><p>Hello " + name + ", your Login OTP is:</p><h1 style='color:#ff4d6d;'>" + otp + "</h1></div>";
        mail.IsBodyHtml = true;
        new SmtpClient("smtp.gmail.com", 587) { Credentials = new NetworkCredential("mrparikshitmathur@gmail.com", "vojhhijxkmvlmdgi"), EnableSsl = true }.Send(mail);
    }
}