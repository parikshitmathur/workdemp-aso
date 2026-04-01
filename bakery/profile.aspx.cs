using System;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;

public partial class bakery_profile : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["BakeUID"] == null)
        {
            Response.Redirect("BakeJoin.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadUser();
            LoadStats();
        }
    }

    void LoadUser()
    {
        int uid = Convert.ToInt32(Session["BakeUID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            // Sahi column names ke saath query
            string q = "SELECT BakeFullName, BakeEmail, BakePhone, ProfileImage FROM BakeUsers WHERE BakeUID=@id";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@id", uid);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                txtFullName.Text = dr["BakeFullName"].ToString();
                txtEmail.Text = dr["BakeEmail"].ToString();
                txtPhone.Text = dr["BakePhone"].ToString();

                litDisplayName.Text = dr["BakeFullName"].ToString();
                litDisplayEmail.Text = dr["BakeEmail"].ToString();

                string img = dr["ProfileImage"].ToString();
                if (!string.IsNullOrEmpty(img))
                {
                    // Path check karein
                    imgPreview.Src = ResolveUrl("~/bakery-portal/photo/" + img);
                }
                else
                {
                    imgPreview.Src = ResolveUrl("~/images/default-user.png");
                }
            }
        }
    }

    void LoadStats()
    {
        int uid = Convert.ToInt32(Session["BakeUID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            // Total Orders
            SqlCommand cmd1 = new SqlCommand("SELECT COUNT(*) FROM Orders WHERE BakeUID=@id", con);
            cmd1.Parameters.AddWithValue("@id", uid);
            litTotalOrders.Text = cmd1.ExecuteScalar().ToString();

            // Total Items in Cart
            SqlCommand cmd2 = new SqlCommand("SELECT ISNULL(SUM(Qty),0) FROM BakeryUserCart WHERE BakeUID=@id", con);
            cmd2.Parameters.AddWithValue("@id", uid);
            litCartItems.Text = cmd2.ExecuteScalar().ToString();
        }
    }

    protected void btnUpdateProfile_Click(object sender, EventArgs e)
    {
        int uid = Convert.ToInt32(Session["BakeUID"]);
        string name = txtFullName.Text.Trim();
        string phone = txtPhone.Text.Trim();
        string fileName = "";

        if (fileProfile.HasFile)
        {
            // Folder exist karta hai ya nahi check karein
            string folderPath = Server.MapPath("~/bakery-portal/photo/");
            if (!Directory.Exists(folderPath))
            {
                Directory.CreateDirectory(folderPath);
            }

            string ext = Path.GetExtension(fileProfile.FileName);
            fileName = "User_" + uid + "_" + DateTime.Now.Ticks + ext;
            fileProfile.SaveAs(folderPath + fileName);
        }

        using (SqlConnection con = new SqlConnection(cs))
        {
            string q;
            if (!string.IsNullOrEmpty(fileName))
                q = "UPDATE BakeUsers SET BakeFullName=@n, BakePhone=@p, ProfileImage=@img WHERE BakeUID=@id";
            else
                q = "UPDATE BakeUsers SET BakeFullName=@n, BakePhone=@p WHERE BakeUID=@id";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@n", name);
            cmd.Parameters.AddWithValue("@p", phone);
            cmd.Parameters.AddWithValue("@id", uid);
            if (!string.IsNullOrEmpty(fileName))
                cmd.Parameters.AddWithValue("@img", fileName);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        // Refresh alert aur data
        LoadUser();
        Response.Write("<script>alert('Profile Updated Successfully!');</script>");
    }
}