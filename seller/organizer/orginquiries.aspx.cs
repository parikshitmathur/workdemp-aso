using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class seller_organizer_orginquiries : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["OrgID"] == null) { Response.Redirect("../sellerauth.aspx"); return; }
        if (!IsPostBack) { LoadInquiries(); }
    }

    private void LoadInquiries()
    {
        using (SqlConnection con = new SqlConnection(cs))
        {
            // Yahan SellerID = 0 isliye rakha hai kyunki naye event kisi ko assigned nahi hote
            string q = @"SELECT * FROM CustomCakeRequests 
                     WHERE RequestType = 'Event' 
                     AND (SellerID = 0 OR SellerID IS NULL) 
                     AND Status = 'Pending' 
                     ORDER BY CreatedAt DESC";

            SqlDataAdapter sda = new SqlDataAdapter(q, con);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            if (dt.Rows.Count > 0)
            {
                rptInquiries.DataSource = dt;
                rptInquiries.DataBind();
                pnlEmpty.Visible = false; // Panel hide karo agar data hai
            }
            else
            {
                pnlEmpty.Visible = true; // "No Inquiries" wala message dikhao
            }
        }
    }
}