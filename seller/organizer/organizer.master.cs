using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class seller_organizer : System.Web.UI.MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // 1. Security Check: Agar session khali hai toh organizer ko bahar nikal do
        if (Session["OrgID"] == null)
        {
            // Login page ka sahi path yahan check kar lena (e.g. orglogin.aspx)
            Response.Redirect("orglogin.aspx");
        }

        // 2. Browser Back Button Cache Control (Security ke liye)
        Response.Cache.SetCacheability(HttpCacheability.NoCache);
        Response.Cache.SetExpires(DateTime.UtcNow.AddHours(-1));
        Response.Cache.SetNoStore();
    }

    // 3. Logout Logic
    protected void btnLogout_Click(object sender, EventArgs e)
    {
        // Session saaf karo
        Session.Clear();
        Session.Abandon();

        // Wapas login page par bhej do
        Response.Redirect("orglogin.aspx");
    }
}