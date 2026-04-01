using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web;
using System.Web.Services;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Collections.Generic; // NEW: Required for List<>

public partial class bakery_MasterPage : System.Web.UI.MasterPage
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            if (Session["FoodMode"] == null) Session["FoodMode"] = "ALL";
            LoadUserDetails();
        }

        UpdateCartCount();
        UpdateNotificationCount();
    }

    // ==========================================
    // NEW: AJAX SEARCH SUGGESTIONS METHOD
    // ==========================================
    [WebMethod]
    public static List<SearchItem> GetSearchSuggestions(string query)
    {
        List<SearchItem> items = new List<SearchItem>();
        string constr = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

        using (SqlConnection con = new SqlConnection(constr))
        {
            // Search Products & Bakers
            string sql = @"
                SELECT TOP 5 ProductID as ID, ProductName as Title, ProductImage as Img, CAST(Price as VARCHAR) as Price, 'Cake' as Type 
                FROM SellerProducts WHERE ProductName LIKE '%' + @q + '%'
                UNION ALL
                SELECT TOP 2 SellerID as ID, ShopName as Title, ProfileImage as Img, City as Price, 'Bakery' as Type 
                FROM SellerDetails WHERE ShopName LIKE '%' + @q + '%'";

            SqlCommand cmd = new SqlCommand(sql, con);
            cmd.Parameters.AddWithValue("@q", query);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            while (dr.Read())
            {
                items.Add(new SearchItem
                {
                    Title = dr["Title"].ToString(),
                    Image = dr["Img"].ToString(),
                    Price = dr["Type"].ToString() == "Cake" ? "₹" + dr["Price"].ToString() : dr["Price"].ToString(),
                    Type = dr["Type"].ToString(),
                    Url = dr["Type"].ToString() == "Cake" ? "ProductDetails.aspx?id=" + dr["ID"] : "BakeryDetails.aspx?sid=" + dr["ID"]
                });
            }
        }
        return items;
    }

    // Helper class for search results
    public class SearchItem
    {
        public string Title { get; set; }
        public string Image { get; set; }
        public string Price { get; set; }
        public string Type { get; set; }
        public string Url { get; set; }
    }

    // ==========================================
    // ORIGINAL METHODS (DO NOT MODIFY)
    // ==========================================
    private void LoadUserDetails()
    {
        string uid = null;
        if (Session["BakeUID"] != null) uid = Session["BakeUID"].ToString();
        else if (Request.Cookies["BakeUserID"] != null) uid = Request.Cookies["BakeUserID"].Value;

        if (uid != null)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(cs))
                {
                    SqlCommand cmd = new SqlCommand("SELECT BakeFullName FROM BakeUsers WHERE BakeUID=@id", con);
                    cmd.Parameters.AddWithValue("@id", uid);
                    con.Open();
                    object res = cmd.ExecuteScalar();
                    if (res != null)
                    {
                        string fullName = res.ToString();
                        litFullName.Text = fullName;
                        litUserInitials.Text = GetInitials(fullName);
                        Session["BakeUID"] = uid;
                        Session["BakeName"] = fullName;
                    }
                }
            }
            catch { }
        }
    }

    private string GetInitials(string name)
    {
        if (string.IsNullOrEmpty(name)) return "U";
        string[] parts = name.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
        if (parts.Length >= 2) return (parts[0][0].ToString() + parts[parts.Length - 1][0].ToString()).ToUpper();
        return name[0].ToString().ToUpper();
    }

    public void UpdateNotificationCount()
    {
        if (Session["BakeUID"] != null)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(cs))
                {
                    string q = "SELECT COUNT(*) FROM BakeNotifications WHERE BakeUID = @uid AND IsRead = 0";
                    SqlCommand cmd = new SqlCommand(q, con);
                    cmd.Parameters.AddWithValue("@uid", Session["BakeUID"]);
                    con.Open();
                    int count = (int)cmd.ExecuteScalar();

                    if (count > 0)
                    {
                        string displayCount = count > 9 ? "9+" : count.ToString();
                        lblNotifCount.Visible = true;
                        lblNotifCount.Text = displayCount;
                        lblNotifMob.Visible = true;
                        lblNotifMob.Text = displayCount;
                    }
                    else
                    {
                        lblNotifCount.Visible = false;
                        lblNotifMob.Visible = false;
                    }
                }
            }
            catch { }
        }
    }

    public void UpdateCartCount()
    {
        if (Session["BakeUID"] == null) return;

        using (SqlConnection con = new SqlConnection(ConfigurationManager.ConnectionStrings["bakery"].ConnectionString))
        {
            string q = "SELECT SUM(Qty) FROM BakeryUserCart WHERE BakeUID=@uid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@uid", Session["BakeUID"]);

            con.Open();
            object result = cmd.ExecuteScalar();

            int count = (result != DBNull.Value) ? Convert.ToInt32(result) : 0;
            lblCartCount.Text = count.ToString();
        }
    }

    protected void btnLogout_Click(object sender, EventArgs e)
    {
        Session.Clear();
        Session.Abandon();
        if (Request.Cookies["BakeUserID"] != null)
        {
            HttpCookie myCookie = new HttpCookie("BakeUserID");
            myCookie.Expires = DateTime.Now.AddDays(-1d);
            Response.Cookies.Add(myCookie);
        }
        Response.Redirect("BakeAccess.aspx");
    }
}