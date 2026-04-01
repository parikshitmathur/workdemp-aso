using System;
using System.IO;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_slider : System.Web.UI.Page
{
    string connStr = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) { LoadGrid(); }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        // Use HiddenField to track the existing image path
        string dbPath = hfOldImagePath.Value;

        if (fuBanner.HasFile)
        {
            try
            {
                string fileName = Path.GetFileName(fuBanner.FileName);
                string folderPath = Server.MapPath("~/assets/img/slider/");
                if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);

                fuBanner.SaveAs(folderPath + fileName);
                dbPath = "../assets/img/slider/" + fileName;
            }
            catch (Exception ex)
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "err", "alert('Error uploading file: " + ex.Message + "');", true);
                return;
            }
        }

        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string query = "";
            if (hfBannerID.Value == "0") // Insert mode
            {
                query = "INSERT INTO BannerSlides (BannerTitle, BannerSubtitle, BannerImage, IsActive) VALUES (@title, @sub, @img, 1)";
            }
            else // Update mode
            {
                query = "UPDATE BannerSlides SET BannerTitle=@title, BannerSubtitle=@sub, BannerImage=@img WHERE BannerID=@id";
            }

            SqlCommand cmd = new SqlCommand(query, conn);
            cmd.Parameters.AddWithValue("@title", txtTitle.Text.Trim());
            cmd.Parameters.AddWithValue("@sub", txtSubtitle.Text.Trim());
            cmd.Parameters.AddWithValue("@img", dbPath);
            if (hfBannerID.Value != "0") cmd.Parameters.AddWithValue("@id", hfBannerID.Value);

            conn.Open();
            cmd.ExecuteNonQuery();
        }

        ResetForm();
        LoadGrid();
        string msg = hfBannerID.Value == "0" ? "Uploaded" : "Updated";
        ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Banner " + msg + " Successfully!');", true);
    }

    protected void gvBanners_RowCommand(object sender, GridViewCommandEventArgs e)
    {
        if (e.CommandName == "EditRow")
        {
            int index = Convert.ToInt32(e.CommandArgument);
            int id = Convert.ToInt32(gvBanners.DataKeys[index].Value);

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("SELECT * FROM BannerSlides WHERE BannerID=@id", conn);
                cmd.Parameters.AddWithValue("@id", id);
                conn.Open();
                SqlDataReader dr = cmd.ExecuteReader();
                if (dr.Read())
                {
                    hfBannerID.Value = dr["BannerID"].ToString();
                    txtTitle.Text = dr["BannerTitle"].ToString();
                    txtSubtitle.Text = dr["BannerSubtitle"].ToString();
                    hfOldImagePath.Value = dr["BannerImage"].ToString(); // Image path saved here
                    btnSave.Text = "Update Banner";
                    btnCancel.Visible = true;
                }
            }
        }
    }

    protected void btnCancel_Click(object sender, EventArgs e) { ResetForm(); }

    private void ResetForm()
    {
        hfBannerID.Value = "0";
        txtTitle.Text = "";
        txtSubtitle.Text = "";
        hfOldImagePath.Value = "";
        btnSave.Text = "Save Banner";
        btnCancel.Visible = false;
    }

    private void LoadGrid()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            SqlDataAdapter sda = new SqlDataAdapter("SELECT * FROM BannerSlides ORDER BY BannerID DESC", conn);
            DataTable dt = new DataTable();
            sda.Fill(dt);
            gvBanners.DataSource = dt;
            gvBanners.DataBind();
        }
    }

    protected void gvBanners_RowDeleting(object sender, GridViewDeleteEventArgs e)
    {
        int id = Convert.ToInt32(gvBanners.DataKeys[e.RowIndex].Value);
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            SqlCommand cmd = new SqlCommand("DELETE FROM BannerSlides WHERE BannerID=@id", conn);
            cmd.Parameters.AddWithValue("@id", id);
            conn.Open();
            cmd.ExecuteNonQuery();
        }
        LoadGrid();
    }
}