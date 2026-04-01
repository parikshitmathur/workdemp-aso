using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

public partial class admin_adminorganizers : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindOrganizers();
        }
    }

    private void BindOrganizers()
    {
        try
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                // ISNULL handle karega agar DB me status blank hai toh 'Pending' dikhayega
                string query = @"SELECT OrgID, OrgFullName, OrgEmail, OrgAgencyName, OrgCity, 
                                 OrgProfileImg, OrgAadharFront, 
                                 LTRIM(RTRIM(ISNULL(OrgStatus, 'Pending'))) as OrgStatus 
                                 FROM BakeOrganizers ORDER BY OrgID DESC";

                SqlCommand cmd = new SqlCommand(query, con);
                SqlDataAdapter sda = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                sda.Fill(dt);

                gvOrganizers.DataSource = dt;
                gvOrganizers.DataBind();
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Database Load Error: " + ex.Message;
            lblMsg.ForeColor = System.Drawing.Color.Red;
        }
    }

    protected void gvOrganizers_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandArgument != null && e.CommandArgument.ToString() != "")
        {
            int orgId = Convert.ToInt32(e.CommandArgument);
            string newStatus = "";

            if (e.CommandName == "Approve") newStatus = "Approved";
            else if (e.CommandName == "Reject") newStatus = "Rejected";

            if (!string.IsNullOrEmpty(newStatus))
            {
                UpdateStatus(orgId, newStatus);
            }
        }
    }

    private void UpdateStatus(int id, string status)
    {
        try
        {
            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand("UPDATE BakeOrganizers SET OrgStatus=@s WHERE OrgID=@id", con);
                cmd.Parameters.AddWithValue("@s", status);
                cmd.Parameters.AddWithValue("@id", id);
                con.Open();
                int rowsAffected = cmd.ExecuteNonQuery();

                if (rowsAffected > 0)
                {
                    lblMsg.Text = "Status Updated to " + status + " for Organizer ID: " + id;
                    lblMsg.ForeColor = (status == "Approved") ? System.Drawing.Color.Green : System.Drawing.Color.OrangeRed;
                }

                BindOrganizers(); // GridView refresh taaki color change dikhe
            }
        }
        catch (Exception ex)
        {
            lblMsg.Text = "Update Error: " + ex.Message;
            lblMsg.ForeColor = System.Drawing.Color.Red;
        }
    }
}