using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls; // YE WALI LINE MISSING THI

public partial class seller_SellerProfile : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null) Response.Redirect("sellerauth.aspx");

        if (!IsPostBack)
        {
            LoadSellerBasic();
            LoadProfileData();
        }
    }

    void LoadSellerBasic()
    {
        int sid = Convert.ToInt32(Session["SellerID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlCommand cmd = new SqlCommand("SELECT UniqueSellerCode, Category, CanSelfDeliver, AcceptedTerms FROM Sellers WHERE SellerID=@id", con);
            cmd.Parameters.AddWithValue("@id", sid);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                lblSellerCode.Text = dr["UniqueSellerCode"].ToString();
                string cat = dr["Category"].ToString();

                if (dr["CanSelfDeliver"] != DBNull.Value) chkSelfDelivery.Checked = Convert.ToBoolean(dr["CanSelfDeliver"]);
                if (dr["AcceptedTerms"] != DBNull.Value) chkPrivacy.Checked = Convert.ToBoolean(dr["AcceptedTerms"]);

                if (cat == "Bakery")
                {
                    lblCategoryNote.Text = "Bakery Category: Mandatory KYC required.";
                    lblReqGST.Visible = lblReqPAN.Visible = lblReqBank.Visible = lblReqIFSC.Visible = true;
                }
                else { lblCategoryNote.Text = "Setup your Store Profile."; }
            }
        }
    }

    void LoadProfileData()
    {
        int sid = Convert.ToInt32(Session["SellerID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            SqlCommand cmd = new SqlCommand("SELECT * FROM SellerDetails WHERE SellerID=@id", con);
            cmd.Parameters.AddWithValue("@id", sid);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                txtShopName.Text = dr["ShopName"].ToString();
                txtTagline.Text = dr["Tagline"].ToString();
                txtAddress.Text = dr["AddressLine"].ToString();
                txtCity.Text = dr["City"].ToString();
                txtPincode.Text = dr["Pincode"].ToString();
                txtGST.Text = dr["GSTNumber"].ToString();
                txtPAN.Text = dr["PANNumber"].ToString();
                txtHolderName.Text = dr["AccountHolderName"].ToString();
                txtBankName.Text = dr["BankName"].ToString();
                txtBank.Text = dr["BankAccount"].ToString();
                txtIFSC.Text = dr["IFSC"].ToString();
            }
        }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        try
        {
            int sid = Convert.ToInt32(Session["SellerID"]);
            string profileImg = SaveFile(fuProfile, "~/uploads/profile/", "logo_" + sid);
            string proofImg = SaveFile(fuAddressProof, "~/uploads/proof/", "proof_" + sid);

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();
                // 1. Update SellerDetails
                string sql = @"UPDATE SellerDetails SET ShopName=@shop, Tagline=@tag, AddressLine=@addr, City=@city, Pincode=@pin, 
                            GSTNumber=@gst, PANNumber=@pan, AccountHolderName=@hname, BankName=@bname, BankAccount=@acc, IFSC=@ifsc,
                            ProfileImage = ISNULL(@pimg, ProfileImage), AddressProofImage = ISNULL(@proof, AddressProofImage),
                            IsProfileComplete=1, CompletionPercent=100 WHERE SellerID=@sid";

                SqlCommand cmd = new SqlCommand(sql, con);
                cmd.Parameters.AddWithValue("@sid", sid);
                cmd.Parameters.AddWithValue("@shop", txtShopName.Text.Trim());
                cmd.Parameters.AddWithValue("@tag", txtTagline.Text.Trim());
                cmd.Parameters.AddWithValue("@addr", txtAddress.Text.Trim());
                cmd.Parameters.AddWithValue("@city", txtCity.Text.Trim());
                cmd.Parameters.AddWithValue("@pin", txtPincode.Text.Trim());
                cmd.Parameters.AddWithValue("@gst", txtGST.Text.Trim());
                cmd.Parameters.AddWithValue("@pan", txtPAN.Text.Trim());
                cmd.Parameters.AddWithValue("@hname", txtHolderName.Text.Trim());
                cmd.Parameters.AddWithValue("@bname", txtBankName.Text.Trim());
                cmd.Parameters.AddWithValue("@acc", txtBank.Text.Trim());
                cmd.Parameters.AddWithValue("@ifsc", txtIFSC.Text.Trim());
                cmd.Parameters.AddWithValue("@pimg", (object)profileImg ?? DBNull.Value);
                cmd.Parameters.AddWithValue("@proof", (object)proofImg ?? DBNull.Value);
                cmd.ExecuteNonQuery();

                // 2. Update Sellers Table (GPS & Checkboxes)
                string sqlS = "UPDATE Sellers SET CanSelfDeliver=@sd, AcceptedTerms=@at, Latitude=@lat, Longitude=@lng WHERE SellerID=@sid";
                SqlCommand cmdS = new SqlCommand(sqlS, con);
                cmdS.Parameters.AddWithValue("@sd", chkSelfDelivery.Checked ? 1 : 0);
                cmdS.Parameters.AddWithValue("@at", chkPrivacy.Checked ? 1 : 0);
                cmdS.Parameters.AddWithValue("@lat", !string.IsNullOrEmpty(hfLat.Value) ? (object)hfLat.Value : DBNull.Value);
                cmdS.Parameters.AddWithValue("@lng", !string.IsNullOrEmpty(hfLong.Value) ? (object)hfLong.Value : DBNull.Value);
                cmdS.Parameters.AddWithValue("@sid", sid);
                cmdS.ExecuteNonQuery();

                Response.Redirect("SellerDashboard.aspx");
            }
        }
        catch (Exception ex) { lblMsg.Text = "Error: " + ex.Message; }
    }
    // METHOD TO CLEAR ALL FIELDS
    private void ClearForm()
    {
        txtShopName.Text = "";
        txtTagline.Text = "";
        txtAddress.Text = "";
        txtCity.Text = "";
        txtPincode.Text = "";
        txtGST.Text = "";
        txtPAN.Text = "";
        txtHolderName.Text = "";
        txtBankName.Text = "";
        txtBank.Text = "";
        txtIFSC.Text = "";
        chkSelfDelivery.Checked = false;
        chkPrivacy.Checked = false;
    }
    private string SaveFile(FileUpload fu, string folder, string fileName)
    {
        if (fu.HasFile)
        {
            string path = Server.MapPath(folder);
            if (!Directory.Exists(path)) Directory.CreateDirectory(path);
            string fullPath = folder + fileName + Path.GetExtension(fu.FileName).ToLower();
            fu.SaveAs(Server.MapPath(fullPath));
            return fullPath.Replace("~/", "");
        }
        return null;
    }
}