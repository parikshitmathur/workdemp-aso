using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class seller_seller : System.Web.UI.MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        // Yahan aap Session check bhi laga sakte ho ki seller login hai ya nahi
    }

    // Logout Button Click Logic
    protected void btnLogout_Click(object sender, EventArgs e)
    {
        // 1. Saare Sessions clear karo
        Session.Clear();
        Session.Abandon();
        Session.RemoveAll();

        // 2. Cache khatam karo taaki Back button kaam na kare
        Response.Cache.SetCacheability(HttpCacheability.NoCache);
        Response.Cache.SetExpires(DateTime.UtcNow.AddMinutes(-1));
        Response.Cache.SetNoStore();

        // 3. Wapas login page par bhej do
        Response.Redirect("sellerauth.aspx");
    }
}