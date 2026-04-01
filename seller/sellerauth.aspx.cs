using System;
using System.Data.SqlClient;
using System.Configuration;
using System.Security.Cryptography;
using System.Text;
using System.Net;
using System.Net.Mail;

public partial class seller_sellerauth : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            lblMsg.Text = "";
            otpBox.Visible = false;
            resetBox.Visible = false;
        }
    }

    // ===========================
    // REGISTER => OTP SEND
    // ===========================
    protected void btnRegister_Click(object sender, EventArgs e)
    {
        lblMsg.Text = "";
        lblMsg.Style["color"] = "red";

        string name = txtRegName.Text.Trim();
        string phone = txtRegPhone.Text.Trim();
        string email = txtRegEmail.Text.Trim();
        string pass = txtRegPassword.Text.Trim();
        string category = ddlCategory.SelectedValue;

        // ✅ REDIRECTION LOGIC FOR ORGANIZER
        if (category == "Organizer")
        {
            Response.Redirect("organizer/organizerfrom.aspx");
            return;
        }

        if (name == "" || phone == "" || email == "" || pass == "")
        {
            lblMsg.Text = "Arey bhai, pehle sab field bhar toh de!";
            return;
        }

        try
        {
            string otp = new Random().Next(100000, 999999).ToString();

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                SqlCommand chk = new SqlCommand("SELECT SellerID, IsEmailVerified FROM Sellers WHERE Email=@e OR Phone=@p", con);
                chk.Parameters.AddWithValue("@e", email);
                chk.Parameters.AddWithValue("@p", phone);

                SqlDataReader dr = chk.ExecuteReader();
                bool exists = dr.Read();

                if (exists)
                {
                    bool verified = Convert.ToBoolean(dr["IsEmailVerified"]);
                    int existingId = Convert.ToInt32(dr["SellerID"]);
                    dr.Close();

                    if (verified)
                    {
                        lblMsg.Text = "Ye email/phone toh verified hai! Login kar lo bhai.";
                        return;
                    }
                    else
                    {
                        SqlCommand up = new SqlCommand("UPDATE Sellers SET FullName=@n, PasswordHash=@pass, Category=@cat, EmailOTP=@otp, OTPExpiry=DATEADD(minute,5,GETDATE()) WHERE SellerID=@id", con);
                        up.Parameters.AddWithValue("@n", name);
                        up.Parameters.AddWithValue("@pass", HashPassword(pass));
                        up.Parameters.AddWithValue("@cat", category);
                        up.Parameters.AddWithValue("@otp", otp);
                        up.Parameters.AddWithValue("@id", existingId);
                        up.ExecuteNonQuery();

                        Session["SellerID"] = existingId;
                    }
                }
                else
                {
                    dr.Close();
                    SqlCommand cmd = new SqlCommand(@"
                    INSERT INTO Sellers (FullName,Email,Phone,PasswordHash,Category,EmailOTP,OTPExpiry)
                    VALUES (@n,@e,@ph,@pass,@cat,@otp,DATEADD(minute,5,GETDATE()));
                    SELECT SCOPE_IDENTITY();", con);

                    cmd.Parameters.AddWithValue("@n", name);
                    cmd.Parameters.AddWithValue("@e", email);
                    cmd.Parameters.AddWithValue("@ph", phone);
                    cmd.Parameters.AddWithValue("@pass", HashPassword(pass));
                    cmd.Parameters.AddWithValue("@cat", category);
                    cmd.Parameters.AddWithValue("@otp", otp);

                    int sellerId = Convert.ToInt32(cmd.ExecuteScalar());
                    Session["SellerID"] = sellerId;

                    SqlCommand ins = new SqlCommand(@"
                    IF NOT EXISTS(SELECT 1 FROM SellerDetails WHERE SellerID=@id)
                    INSERT INTO SellerDetails(SellerID,CompletionPercent,IsProfileComplete)
                    VALUES(@id,0,0)", con);
                    ins.Parameters.AddWithValue("@id", sellerId);
                    ins.ExecuteNonQuery();
                }

                SendOTPEmail(email, otp);
                otpBox.Visible = true;
                btnRegister.Visible = false;
                lblMsg.Style["color"] = "green";
                lblMsg.Text = "Done! Check kar apna inbox, naya OTP bhej diya hai.";
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "System phat gaya: " + ex.Message;
        }
    }

    // ===========================
    // OTP VERIFY => Unique ID
    // ===========================
    protected void btnVerifyOTP_Click(object sender, EventArgs e)
    {
        lblMsg.Text = "";
        lblMsg.Style["color"] = "red";

        if (Session["SellerID"] == null)
        {
            lblMsg.Text = "Bhai session gol ho gaya. Firse register kar.";
            return;
        }

        int sellerId = Convert.ToInt32(Session["SellerID"]);
        string userOtp = txtOTP.Text.Trim();

        if (userOtp == "")
        {
            lblMsg.Text = "OTP kaun daalega?";
            return;
        }

        try
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlCommand cmd = new SqlCommand("SELECT EmailOTP, OTPExpiry, Category FROM Sellers WHERE SellerID=@id", con);
                cmd.Parameters.AddWithValue("@id", sellerId);

                SqlDataReader dr = cmd.ExecuteReader();
                if (!dr.Read())
                {
                    lblMsg.Text = "Seller hava me gayab ho gaya!";
                    return;
                }

                string dbOtp = dr["EmailOTP"].ToString();
                DateTime expiry = Convert.ToDateTime(dr["OTPExpiry"]);
                string category = dr["Category"].ToString();
                dr.Close();

                if (DateTime.Now > expiry)
                {
                    lblMsg.Text = "OTP ki expire date nikal gayi bhai!";
                    return;
                }

                if (userOtp != dbOtp)
                {
                    lblMsg.Text = "Galat OTP! Dhyan se dekh email.";
                    return;
                }

                string uniqueCode = GenerateUniqueSellerCode(category);

                SqlCommand up = new SqlCommand(@"
                    UPDATE Sellers
                    SET IsEmailVerified=1, UniqueSellerCode=@code, EmailOTP=NULL, OTPExpiry=NULL
                    WHERE SellerID=@id", con);
                up.Parameters.AddWithValue("@code", uniqueCode);
                up.Parameters.AddWithValue("@id", sellerId);
                up.ExecuteNonQuery();

                Session["SellerID"] = sellerId;
                Response.Redirect("SellerProfile.aspx");
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Verification me lafda: " + ex.Message;
        }
    }

    // ===========================
    // LOGIN
    // ===========================
    protected void btnLogin_Click(object sender, EventArgs e)
    {
        lblMsg.Text = "";
        lblMsg.Style["color"] = "red";

        string input = txtLoginInput.Text.Trim();
        string pass = txtLoginPass.Text.Trim();

        if (input == "" || pass == "")
        {
            lblMsg.Text = "Khali hath login nahi hoga bhai!";
            return;
        }

        try
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlCommand chkUser = new SqlCommand(@"
                SELECT PasswordHash, IsEmailVerified, SellerID, Category 
                FROM Sellers 
                WHERE Email=@i OR Phone=@i OR UniqueSellerCode=@i", con);

                chkUser.Parameters.AddWithValue("@i", input);
                SqlDataReader dr = chkUser.ExecuteReader();

                if (dr.Read())
                {
                    string dbHash = dr["PasswordHash"].ToString();
                    bool isVerified = Convert.ToBoolean(dr["IsEmailVerified"]);
                    int sellerId = Convert.ToInt32(dr["SellerID"]);
                    string cat = dr["Category"].ToString();

                    dr.Close();

                    // ✅ LOGIN REDIRECTION FOR ORGANIZER
                    if (cat == "Organizer")
                    {
                        Response.Redirect("organizer/organizerfrom.aspx");
                        return;
                    }

                    if (!isVerified)
                    {
                        lblMsg.Text = "Pehle email par aaya hua OTP daal ke verify kar.";
                        return;
                    }

                    if (dbHash != HashPassword(pass))
                    {
                        lblMsg.Text = "Galat Password! Fir se try maar.";
                        return;
                    }

                    Session["SellerID"] = sellerId;
                    Response.Redirect("SellerDashboard.aspx");
                }
                else
                {
                    lblMsg.Text = "Tu kaun hai bhai? Ye details DB me nahi hai.";
                }
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Login error: " + ex.Message;
        }
    }

    // ===========================
    // FORGOT => OTP SEND
    // ===========================
    protected void btnSendResetOTP_Click(object sender, EventArgs e)
    {
        lblMsg.Text = "";
        lblMsg.Style["color"] = "red";

        string email = txtForgotEmail.Text.Trim();
        if (email == "") { lblMsg.Text = "Pehle Email toh daal!"; return; }

        try
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlCommand chk = new SqlCommand("SELECT SellerID FROM Sellers WHERE Email=@e", con);
                chk.Parameters.AddWithValue("@e", email);

                if (chk.ExecuteScalar() == null)
                {
                    lblMsg.Text = "Bhai ye email registered nahi hai.";
                    return;
                }

                string otp = new Random().Next(100000, 999999).ToString();
                SqlCommand up = new SqlCommand(@"
                    UPDATE Sellers SET ResetOTP=@otp, ResetExpiry=DATEADD(minute,5,GETDATE()) WHERE Email=@e", con);
                up.Parameters.AddWithValue("@otp", otp);
                up.Parameters.AddWithValue("@e", email);
                up.ExecuteNonQuery();

                SendOTPEmail(email, otp);
                resetBox.Visible = true;
                btnSendResetOTP.Visible = false;
                Session["ResetEmail"] = email;

                lblMsg.Style["color"] = "green";
                lblMsg.Text = "OTP bhej diya hai, check kar apna mail.";
            }
        }
        catch (Exception ex) { lblMsg.Text = "Error: " + ex.Message; }
    }

    protected void btnResetPass_Click(object sender, EventArgs e)
    {
        lblMsg.Text = "";
        lblMsg.Style["color"] = "red";

        if (Session["ResetEmail"] == null) { lblMsg.Text = "Session expired!"; return; }

        string email = Session["ResetEmail"].ToString();
        string otp = txtResetOTP.Text.Trim();
        string newPass = txtNewPass.Text.Trim();
        string confirm = txtConfirmPass.Text.Trim();

        if (otp == "" || newPass == "" || confirm == "") { lblMsg.Text = "Sab bharna padega boss!"; return; }
        if (newPass != confirm) { lblMsg.Text = "Dono password aapas me match nahi ho rahe."; return; }

        try
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                SqlCommand cmd = new SqlCommand("SELECT ResetOTP, ResetExpiry FROM Sellers WHERE Email=@e", con);
                cmd.Parameters.AddWithValue("@e", email);

                SqlDataReader dr = cmd.ExecuteReader();
                dr.Read();

                string dbOtp = dr["ResetOTP"].ToString();
                DateTime exp = Convert.ToDateTime(dr["ResetExpiry"]);
                dr.Close();

                if (DateTime.Now > exp) { lblMsg.Text = "Time up! OTP expire ho gaya."; return; }
                if (otp != dbOtp) { lblMsg.Text = "Galat OTP."; return; }

                SqlCommand up = new SqlCommand(@"
                    UPDATE Sellers SET PasswordHash=@p, ResetOTP=NULL, ResetExpiry=NULL WHERE Email=@e", con);
                up.Parameters.AddWithValue("@p", HashPassword(newPass));
                up.Parameters.AddWithValue("@e", email);
                up.ExecuteNonQuery();

                resetBox.Visible = false;
                Session.Remove("ResetEmail");

                lblMsg.Style["color"] = "green";
                lblMsg.Text = "Ho gaya tera password change! Ab ja aur login kar.";
            }
        }
        catch (Exception ex) { lblMsg.Text = "Error: " + ex.Message; }
    }

    string HashPassword(string password)
    {
        using (SHA256 sha = SHA256.Create())
        {
            return Convert.ToBase64String(sha.ComputeHash(Encoding.UTF8.GetBytes(password)));
        }
    }

    string GenerateUniqueSellerCode(string category)
    {
        string prefix = category == "Organizer" ? "ORG" : category == "HomeBaker" ? "HBA" : "BAK";
        string ym = DateTime.Now.ToString("yyyyMM");

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            SqlCommand cmd = new SqlCommand("SELECT MAX(UniqueSellerCode) FROM Sellers WHERE UniqueSellerCode LIKE @pat", con);
            cmd.Parameters.AddWithValue("@pat", prefix + ym + "%");

            object res = cmd.ExecuteScalar();
            int next = (res != null && res != DBNull.Value) ? Convert.ToInt32(res.ToString().Substring(res.ToString().Length - 4)) + 1 : 1;

            return prefix + ym + next.ToString("0000");
        }
    }

    void SendOTPEmail(string toEmail, string otp)
    {
        string fromEmail = "mrparikshitmathur@gmail.com";
        string fromPass = "vojhhijxkmvlmdgi";

        MailMessage mail = new MailMessage();
        mail.From = new MailAddress(fromEmail, "Bakery Portal Support");
        mail.To.Add(toEmail);
        mail.Subject = "Bakery Portal Security OTP";
        mail.Body = "Bhai tera OTP hai: " + otp;
        mail.IsBodyHtml = false;

        SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587);
        smtp.Credentials = new NetworkCredential(fromEmail, fromPass);
        smtp.EnableSsl = true;
        smtp.Send(mail);
    }
}