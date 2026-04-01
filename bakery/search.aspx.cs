using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI.WebControls;

public partial class Search : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            string query = Request.QueryString["q"];

            if (!string.IsNullOrEmpty(query))
            {
                litSearchTerm.Text = Server.HtmlEncode(query);
                BindSearchResults(query);
            }
            else
            {
                pnlNoResults.Visible = true;
                pnlResults.Visible = false;
                litSearchTerm.Text = "Anything";
            }
        }
    }

    private void BindSearchResults(string query)
    {
        int totalFound = 0;

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();

            // 1. FETCH BAKERIES
            string bakeryQuery = @"SELECT SellerID, ShopName, City, ProfileImage 
                                   FROM SellerDetails 
                                   WHERE ShopName LIKE '%' + @q + '%' OR City LIKE '%' + @q + '%'";

            using (SqlCommand cmd = new SqlCommand(bakeryQuery, con))
            {
                cmd.Parameters.AddWithValue("@q", query);
                SqlDataAdapter sda = new SqlDataAdapter(cmd);
                DataTable dtBakeries = new DataTable();
                sda.Fill(dtBakeries);

                if (dtBakeries.Rows.Count > 0)
                {
                    rptBakeries.DataSource = dtBakeries;
                    rptBakeries.DataBind();
                    phBakeries.Visible = true;
                    totalFound += dtBakeries.Rows.Count;
                }
            }

            // 2. FETCH PRODUCTS
            string productQuery = @"SELECT ProductID, ProductName, Price, Description, ProductImage, IsVeg 
                                    FROM SellerProducts 
                                    WHERE ProductName LIKE '%' + @q + '%' OR Description LIKE '%' + @q + '%'";

            using (SqlCommand cmd = new SqlCommand(productQuery, con))
            {
                cmd.Parameters.AddWithValue("@q", query);
                SqlDataAdapter sda = new SqlDataAdapter(cmd);
                DataTable dtProducts = new DataTable();
                sda.Fill(dtProducts);

                if (dtProducts.Rows.Count > 0)
                {
                    rptProducts.DataSource = dtProducts;
                    rptProducts.DataBind();
                    phProducts.Visible = true;
                    totalFound += dtProducts.Rows.Count;
                }
            }
        }

        litCount.Text = totalFound.ToString();
        if (totalFound == 0)
        {
            pnlNoResults.Visible = true;
            pnlResults.Visible = false;
        }
        else
        {
            pnlNoResults.Visible = false;
            pnlResults.Visible = true;
        }
    }

    // ==========================================
    // 🔥 NEW: IMAGE PATH FIXER FUNCTION
    // ==========================================
    protected string FormatImage(object imgObj, string type)
    {
        string img = imgObj != null ? imgObj.ToString().Trim() : "";
        string placeholder = type == "shop" ? "img/shop-placeholder.jpg" : "img/cake-placeholder.png";

        // Agar image null ya khali hai toh placeholder dikhao
        if (string.IsNullOrEmpty(img))
        {
            return ResolveUrl("~/" + placeholder);
        }

        // Agar path already proper hai (~ ya / se shuru hota hai)
        if (img.StartsWith("~") || img.StartsWith("/") || img.StartsWith("http"))
        {
            return ResolveUrl(img);
        }

        // Agar Database mein folder ka naam save nahi hai aur sirf "cake.png" hai, 
        // toh return ResolveUrl("~/photo/" + img); use karna.
        // Par generally DB mein "photo/cake.png" hota hai, isliye hum seedha "~/" laga rahe hain:
        return ResolveUrl("~/" + img);
    }
}