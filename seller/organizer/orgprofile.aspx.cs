using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;
using System.Web.UI;

public partial class seller_organizer_orgprofile : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["OrgID"] == null)
        {
            Response.Redirect("../../sellerauth.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadProfile();
        }
    }

    private void LoadProfile()
    {
        try
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                // Status fetch kar rahe hain blue tick ke liye
                string q = "SELECT *, ISNULL(OrgStatus, 'Pending') as CurrentStatus FROM BakeOrganizers WHERE OrgID = @id";
                SqlCommand cmd = new SqlCommand(q, con);
                cmd.Parameters.AddWithValue("@id", Session["OrgID"].ToString());
                con.Open();
                SqlDataReader dr = cmd.ExecuteReader();

                if (dr.Read())
                {
                    string name = dr["OrgFullName"].ToString();
                    txtFullName.Text = name;
                    lblHeaderName.Text = name;

                    txtEmail.Text = dr["OrgEmail"].ToString();
                    txtPhone.Text = dr["OrgPhone"].ToString();
                    txtAgencyName.Text = dr["OrgAgencyName"].ToString();
                    txtExp.Text = dr["OrgExperience"].ToString();
                    txtCity.Text = dr["OrgCity"].ToString();
                    txtAddress.Text = dr["OrgOfficeAddress"].ToString();

                    // ✅ Blue Tick Logic
                    if (dr["CurrentStatus"].ToString() == "Approved")
                    {
                        phBlueTick.Visible = true;
                    }

                    if (!string.IsNullOrEmpty(dr["OrgProfileImg"].ToString()))
                    {
                        imgPrev.ImageUrl = "~/" + dr["OrgProfileImg"].ToString();
                    }
                }
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Error loading profile: " + ex.Message;
            lblMsg.ForeColor = System.Drawing.Color.Red;
        }
    }

    protected void btnUpdate_Click(object sender, EventArgs e)
    {
        try
        {
            string profilePath = "";

            using (SqlConnection con = new SqlConnection(cs))
            {
                con.Open();

                if (fuProfile.HasFile)
                {
                    string ext = Path.GetExtension(fuProfile.FileName);
                    string fileName = "Profile_" + Guid.NewGuid().ToString().Substring(0, 6) + ext;
                    string folder = Server.MapPath("~/uploads/organizers/");
                    if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);
                    fuProfile.SaveAs(folder + fileName);
                    profilePath = "uploads/organizers/" + fileName;
                }

                string updateQuery = @"UPDATE BakeOrganizers SET 
                                     OrgFullName=@n, OrgPhone=@p, OrgAgencyName=@an, 
                                     OrgExperience=@ex, OrgCity=@ci, OrgOfficeAddress=@ad"
                                     + (profilePath != "" ? ", OrgProfileImg=@img" : "") +
                                     " WHERE OrgID=@id";

                SqlCommand cmd = new SqlCommand(updateQuery, con);
                cmd.Parameters.AddWithValue("@n", txtFullName.Text.Trim());
                cmd.Parameters.AddWithValue("@p", txtPhone.Text.Trim());
                cmd.Parameters.AddWithValue("@an", txtAgencyName.Text.Trim());
                cmd.Parameters.AddWithValue("@ex", txtExp.Text.Trim());
                cmd.Parameters.AddWithValue("@ci", txtCity.Text.Trim());
                cmd.Parameters.AddWithValue("@ad", txtAddress.Text.Trim());
                cmd.Parameters.AddWithValue("@id", Session["OrgID"].ToString());

                if (profilePath != "") cmd.Parameters.AddWithValue("@img", profilePath);

                cmd.ExecuteNonQuery();

                lblMsg.Text = "Profile Updated Successfully! 🎉";
                lblMsg.ForeColor = System.Drawing.Color.Green;

                // Refresh header name
                lblHeaderName.Text = txtFullName.Text.Trim();
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Update error: " + ex.Message;
            lblMsg.ForeColor = System.Drawing.Color.Red;
        }
    }
}