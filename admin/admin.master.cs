using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class admin_admin : System.Web.UI.MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // Security: Check if Admin is logged in
        // Agar tumne session "AdminID" ya "AdminUser" set kiya hai login page pe, to isko uncomment kar dena
        /*
        if (Session["AdminUser"] == null)
        {
            Response.Redirect("adminlogin.aspx");
        }
        */
    }

    protected void btnLogout_Click(object sender, EventArgs e)
    {
        // 1. Session clear karna
        Session.Clear();
        Session.Abandon();
        Session.RemoveAll();

        // 2. Cookie clear karna (agar banayi ho to)
        if (Request.Cookies["AdminCookie"] != null)
        {
            Response.Cookies["AdminCookie"].Expires = DateTime.Now.AddDays(-1);
        }

        // 3. Redirect to login page
        Response.Redirect("adminlogin.aspx");
    }
}