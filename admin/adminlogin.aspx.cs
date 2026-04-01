using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data.SqlClient;
using System.Configuration; // Yeh zaroori hai Web.config se connect karne ke liye

public partial class adminlogin : System.Web.UI.Page
{
    // Aapke Web.config mein jo "bakery" naam hai, wahan se connection string uthayega
    string connStr = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        try
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                // SQL query same rahegi
                string query = "SELECT AdminName FROM AdminUsers WHERE Username=@user AND Password=@pass";
                SqlCommand cmd = new SqlCommand(query, con);

                // Textbox ke IDs (txtUsername, txtPassword) check kar lena apne design page se
                cmd.Parameters.AddWithValue("@user", txtUsername.Text.Trim());
                cmd.Parameters.AddWithValue("@pass", txtPassword.Text.Trim());

                con.Open();
                object result = cmd.ExecuteScalar();

                if (result != null)
                {
                    // Session mein Admin ka naam save kar rahe hain
                    Session["AdminName"] = result.ToString();

                    // Agar login page bahar hai aur dashboard Admin folder mein, 
                    // toh path "Admin/Dashboard.aspx" hoga.
                    Response.Redirect("dashboard.aspx");
                }
                else
                {
                    lblMessage.Text = "Galat Username ya Password hai, bhai!";
                }
            }
        }
        catch (Exception ex)
        {
            // Database errors yahan dikhenge
            lblMessage.Text = "Error: " + ex.Message;
        }
    }
}