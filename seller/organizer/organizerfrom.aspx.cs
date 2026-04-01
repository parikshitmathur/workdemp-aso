using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Net;
using System.Net.Mail;
using System.IO;

public partial class bakery_organizerfrom : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            lblMsg.Text = "";
        }
    }

    // ==========================================
    // EXTRA: INPUTS KO KHALI KARNE KA METHOD
    // ==========================================
    private void ClearInputs()
    {
        OrgFullName.Text = "";
        OrgEmail.Text = "";
        OrgPhone.Text = "";
        OrgPassword.Text = "";
        OrgAgencyName.Text = "";
        OrgExperience.Text = "";
        OrgOfficeAddress.Text = "";
        OrgCity.Text = "";
        txtOTP.Text = "";
        chkAgree.Checked = false;
    }

    // ===========================
    // STEP 1: REGISTER & SEND OTP
    // ===========================
    protected void btnReg_Click(object sender, EventArgs e)
    {
        lblMsg.Text = "";
        string email = OrgEmail.Text.Trim();
        string name = OrgFullName.Text.Trim();
        string phone = OrgPhone.Text.Trim();

        // 1. Basic Null Check
        if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(name) || string.IsNullOrEmpty(phone))
        {
            lblMsg.Text = "Arey bhai, saari details bharna zaroori hai!";
            lblMsg.ForeColor = System.Drawing.Color.Red;
            return;
        }

        // 2. Strict 10 Digit Phone Validation
        if (phone.Length != 10)
        {
            lblMsg.Text = "Phone number bilkul 10 digit ka hona chahiye!";
            lblMsg.ForeColor = System.Drawing.Color.Red;
            return;
        }

        // 3. Simple Email Format Check
        if (!email.Contains("@") || !email.Contains("."))
        {
            lblMsg.Text = "Email ka format sahi nahi hai!";
            lblMsg.ForeColor = System.Drawing.Color.Red;
            return;
        }

        try
        {
            string otp = new Random().Next(100000, 999999).ToString();
            Session["Org_OTP"] = otp;

            if (SendEmail(email, otp))
            {
                pnlStep1.Visible = false;
                pnlOTP.Visible = true;
                lblMsg.ForeColor = System.Drawing.Color.Green;
                lblMsg.Text = "OTP bhej diya hai! Inbox check karo.";
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Error: " + ex.Message;
        }
    }

    // ===========================
    // STEP 2: VERIFY OTP
    // ===========================
    protected void btnVerify_Click(object sender, EventArgs e)
    {
        if (Session["Org_OTP"] == null)
        {
            lblMsg.Text = "Session expire ho gaya, firse OTP lo.";
            lblMsg.ForeColor = System.Drawing.Color.Red;
            return;
        }

        if (txtOTP.Text.Trim() == Session["Org_OTP"].ToString())
        {
            pnlOTP.Visible = false;
            pnlAgency.Visible = true;
            lblMsg.ForeColor = System.Drawing.Color.Green;
            lblMsg.Text = "Verification Success! Ab Agency details bharo.";
        }
        else
        {
            lblMsg.Text = "Galat OTP daala hai, dhyan se dekho!";
            lblMsg.ForeColor = System.Drawing.Color.Red;
        }
    }

    // ===========================
    // STEP 3 → DOCS PANEL
    // ===========================
    protected void btnToDocs_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrEmpty(OrgAgencyName.Text))
        {
            lblMsg.Text = "Agency ka naam toh batao!";
            lblMsg.ForeColor = System.Drawing.Color.Red;
            return;
        }

        pnlAgency.Visible = false;
        pnlDocs.Visible = true;
        lblMsg.Text = "";
    }

    // ===========================
    // FINAL SAVE
    // ===========================
    protected void btnFinalSubmit_Click(object sender, EventArgs e)
    {
        if (!chkAgree.Checked)
        {
            lblMsg.Text = "Pehle terms accept karo bhai!";
            lblMsg.ForeColor = System.Drawing.Color.Red;
            return;
        }

        try
        {
            string fPath = SaveFile(fuAadharFront, "AF");
            string bPath = SaveFile(fuAadharBack, "AB");
            string pPath = SaveFile(fuProfile, "IMG");

            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = @"INSERT INTO BakeOrganizers 
                (OrgFullName, OrgEmail, OrgPhone, OrgPassword, OrgAgencyName, OrgExperience, OrgOfficeAddress, OrgCity, OrgAadharFront, OrgAadharBack, OrgProfileImg) 
                VALUES (@n,@e,@ph,@ps,@an,@ex,@ad,@ci,@af,@ab,@pi)";

                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@n", OrgFullName.Text.Trim());
                cmd.Parameters.AddWithValue("@e", OrgEmail.Text.Trim());
                cmd.Parameters.AddWithValue("@ph", OrgPhone.Text.Trim());
                cmd.Parameters.AddWithValue("@ps", OrgPassword.Text); // Direct pass for testing
                cmd.Parameters.AddWithValue("@an", OrgAgencyName.Text.Trim());
                cmd.Parameters.AddWithValue("@ex", string.IsNullOrEmpty(OrgExperience.Text) ? 0 : Convert.ToInt32(OrgExperience.Text));
                cmd.Parameters.AddWithValue("@ad", OrgOfficeAddress.Text.Trim());
                cmd.Parameters.AddWithValue("@ci", OrgCity.Text.Trim());
                cmd.Parameters.AddWithValue("@af", fPath);
                cmd.Parameters.AddWithValue("@ab", bPath);
                cmd.Parameters.AddWithValue("@pi", pPath);

                con.Open();
                cmd.ExecuteNonQuery();

                // SUCCESS: Clear inputs for next time
                ClearInputs();

                ClientScript.RegisterStartupScript(this.GetType(), "ok",
                    "alert('Registration Successful! Ab aap dashboard pe ja sakte ho.'); window.location='orgdashboard.aspx';", true);
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "DB Error: " + ex.Message;
            lblMsg.ForeColor = System.Drawing.Color.Red;
        }
    }

    private string SaveFile(System.Web.UI.WebControls.FileUpload fu, string prefix)
    {
        if (!fu.HasFile) return "";
        string ext = Path.GetExtension(fu.FileName);
        string fileName = prefix + "_" + Guid.NewGuid().ToString().Substring(0, 6) + ext;
        string folder = Server.MapPath("~/uploads/organizers/");
        if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);
        fu.SaveAs(folder + fileName);
        return "uploads/organizers/" + fileName;
    }

    private bool SendEmail(string toEmail, string otp)
    {
        try
        {
            MailMessage mail = new MailMessage();
            mail.From = new MailAddress("mrparikshitmathur@gmail.com", "BakeLab Support");
            mail.To.Add(toEmail);
            mail.Subject = "Verify Your Organizer Account - BakeLab";
            mail.Body = "Bhai, registration complete karne ke liye aapka OTP hai: " + otp;
            mail.IsBodyHtml = false;

            SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587);
            smtp.EnableSsl = true;
            smtp.Credentials = new NetworkCredential("mrparikshitmathur@gmail.com", "vojhhijxkmvlmdgi");
            smtp.Send(mail);
            return true;
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Mail Error: " + ex.Message;
            lblMsg.ForeColor = System.Drawing.Color.Red;
            return false;
        }
    }
}