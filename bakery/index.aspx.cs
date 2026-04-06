using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.Services;
using System.Collections.Generic;
using System.Web.Script.Serialization;

public partial class bakery_index : System.Web.UI.Page
{
    string connStr = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        string eventArg = Request["__EVENTARGUMENT"];
        if (!string.IsNullOrEmpty(eventArg)) hfActiveTab.Value = eventArg;

        if (!IsPostBack || !string.IsNullOrEmpty(eventArg))
        {
            BindHeroBanners();
            BindCategories();
            BindTopGrid(Request.QueryString["catid"]);
            BindTrendingScroll();

            // --- Updated Tab Logic ---
            if (hfActiveTab.Value == "organizer")
            {
                // Agar Organizer tab hai toh product repeater hide aur organizer repeater show
                rptTrending.Visible = false;
                rptOrganizers.Visible = true;
                BindOrganizers();
            }
            else
            {
                rptTrending.Visible = true;
                rptOrganizers.Visible = false;
                BindTrendingProducts();
            }

            if (Session["AdminID"] != null)
            {
                pnlAdminStats.Visible = true;
                LoadAdminInsights();
            }
        }
    }

    private void BindOrganizers()
    {
        using (SqlConnection con = new SqlConnection(connStr))
        {
            string q = @"SELECT 
                        OrgID as SellerID, 
                        OrgAgencyName as ShopName, 
                        OrgCity as City, 
                        OrgProfileImg as ProfileImage, 
                        'Organizer' as Category 
                     FROM BakeOrganizers 
                     WHERE OrgStatus = 'Approved'";

            SqlDataAdapter da = new SqlDataAdapter(q, con);
            DataTable dt = new DataTable();
            da.Fill(dt);

            if (dt.Rows.Count > 0)
            {
                rptOrganizers.DataSource = dt;
                rptOrganizers.DataBind();
                pnlOrganizers.Visible = true;
            }
        }
    }

    [WebMethod]
    public static string GetOrgDetails(int sid)
    {
        string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

        using (SqlConnection con = new SqlConnection(cs))
        {
            var res = new Dictionary<string, object>();

            string q = @"SELECT OrgAgencyName, OrgProfileImg, OrgCity, OrgPhone, OrgExperience 
                     FROM BakeOrganizers 
                     WHERE OrgID = @sid";

            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@sid", sid);

            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();

            if (dr.Read())
            {
                string img = dr["OrgProfileImg"].ToString();

                res["Name"] = dr["OrgAgencyName"].ToString();
                res["City"] = dr["OrgCity"].ToString();
                res["Phone"] = dr["OrgPhone"].ToString();
                res["Exp"] = dr["OrgExperience"].ToString();

                // 🔥 FINAL IMAGE FIX
                if (!string.IsNullOrEmpty(img))
                    res["Img"] = "/bakery-portal/photo/" + img;
                else
                    res["Img"] = "";
            }
            dr.Close();

            // 🔥 PLANS
            string q2 = @"SELECT TOP 3 ProductID, ProductName, Price, ProductImage 
                      FROM SellerProducts 
                      WHERE SellerID = @sid";

            SqlDataAdapter da = new SqlDataAdapter(q2, con);
            da.SelectCommand.Parameters.AddWithValue("@sid", sid);

            DataTable dt = new DataTable();
            da.Fill(dt);

            var plans = new List<object>();

            foreach (DataRow r in dt.Rows)
            {
                string pimg = r["ProductImage"].ToString();

                plans.Add(new
                {
                    ID = r["ProductID"],
                    Name = r["ProductName"],
                    Price = r["Price"],
                    Img = !string.IsNullOrEmpty(pimg)
                        ? "/bakery-portal/photo/" + pimg
                        : ""
                });
            }

            res["Plans"] = plans;

            return new JavaScriptSerializer().Serialize(res);
        }
    }




    // --- Existing Methods (Keep as is) ---
    private void LoadAdminInsights()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string q = @"
                SELECT 
                (SELECT TOP 1 sd.ShopName FROM SellerDetails sd 
                 JOIN Sellers s ON sd.SellerID = s.SellerID
                 JOIN SellerProducts p ON sd.SellerID = p.SellerID 
                 JOIN ProductReviews r ON p.ProductID = r.ProductID 
                 WHERE s.IsApproved = 1
                 GROUP BY sd.ShopName ORDER BY AVG(CAST(r.Rating AS FLOAT)) DESC, COUNT(r.ReviewID) DESC) as TopShop,
                
                (SELECT TOP 1 ProductName FROM SellerProducts p 
                 JOIN Sellers s ON p.SellerID = s.SellerID
                 JOIN ProductReviews r ON p.ProductID = r.ProductID 
                 WHERE s.IsApproved = 1
                 GROUP BY p.ProductID, ProductName ORDER BY COUNT(r.ReviewID) DESC) as BestProd,
                
                (SELECT COUNT(*) FROM Sellers WHERE IsApproved = 1) as ActiveSellers,
                (SELECT COUNT(*) FROM Sellers) as TotalLeads";

            SqlCommand cmd = new SqlCommand(q, conn);
            conn.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                litTopBakery.Text = dr["TopShop"] != DBNull.Value ? dr["TopShop"].ToString() : "N/A";
                litTopProduct.Text = dr["BestProd"] != DBNull.Value ? dr["BestProd"].ToString() : "N/A";
                litTotalSellers.Text = dr["ActiveSellers"].ToString();
                litTotalInquiries.Text = dr["TotalLeads"].ToString();
            }
        }
    }
    private void BindCategories()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            // ✅ DISTINCT + GROUP BY se duplicates khatam
            string query = @"SELECT TOP 12 MIN(CategoryID) as CategoryID, CategoryName 
                         FROM SellerCategories 
                         GROUP BY CategoryName 
                         ORDER BY CategoryName ASC";

            SqlDataAdapter sda = new SqlDataAdapter(query, conn);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            // ❌ DEBUG CODE HATAO (ye wali loop)
            // foreach (DataRow row in dt.Rows) { Response.Write(...) }

            rptCategories.DataSource = dt;
            rptCategories.DataBind();
        }
    }



    private void BindTrendingScroll()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string query = @"SELECT TOP 12 p.ProductID, p.ProductName, p.Price, p.ProductImage 
                             FROM SellerProducts p 
                             INNER JOIN Sellers s ON p.SellerID = s.SellerID 
                             WHERE s.IsApproved = 1 
                             ORDER BY NEWID()";
            SqlDataAdapter sda = new SqlDataAdapter(query, conn);
            DataTable dt = new DataTable();
            sda.Fill(dt);
            rptTrendingScroll.DataSource = dt;
            rptTrendingScroll.DataBind();
        }
    }




    private void BindTopGrid(string catId = null)
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            // 🔥 NAYA CODE: TOP 10 hata diya gaya hai. Ab saare approved products aayenge.
            string query = @"SELECT p.ProductID, p.ProductName, p.Price, p.ProductImage, p.IsVeg, 
                             p.Quantity, c.CategoryName, 
                             ISNULL(sd.ShopName,'BakeLab') ShopName,
                             ISNULL((SELECT CAST(AVG(CAST(Rating AS FLOAT)) AS DECIMAL(2,1)) FROM ProductReviews WHERE ProductID = p.ProductID), 0.0) as AvgRating
                             FROM SellerProducts p 
                             INNER JOIN Sellers s ON p.SellerID = s.SellerID
                             INNER JOIN SellerCategories c ON p.CategoryID = c.CategoryID
                             LEFT JOIN SellerDetails sd ON s.SellerID = sd.SellerID
                             WHERE s.IsApproved = 1 AND p.Quantity > 0";

            // 🎯 Agar user ne kisi Category (jaise Cookies/Pastries) par click kiya hai:
            if (!string.IsNullOrEmpty(catId))
            {
                query += " AND p.CategoryID = @catid";
                litGridTitle.Text = "Delicious Results Found";
            }
            else
            {
                // Agar bina click kiye Home page par aaya hai:
                litGridTitle.Text = "All Available Collections";
            }

            // Sabse zyada rating aur naye products pehle dikhane ke liye
            query += " ORDER BY AvgRating DESC, p.CreatedAt DESC";

            SqlCommand cmd = new SqlCommand(query, conn);

            if (!string.IsNullOrEmpty(catId))
            {
                cmd.Parameters.AddWithValue("@catid", catId);
            }

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);

            rptTopGrid.DataSource = dt;
            rptTopGrid.DataBind();
        }
    }


    protected void rptTopGrid_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "AddToCart")
        {
            if (Session["BakeUID"] == null) { Response.Redirect("bakejoin.aspx"); return; }
            int pid = Convert.ToInt32(e.CommandArgument);
            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();
                string check = "SELECT COUNT(*) FROM BakeryUserCart WHERE BakeUID=@uid AND ProductID=@pid";
                SqlCommand cmdCheck = new SqlCommand(check, con);
                cmdCheck.Parameters.AddWithValue("@uid", Session["BakeUID"]);
                cmdCheck.Parameters.AddWithValue("@pid", pid);
                int exists = (int)cmdCheck.ExecuteScalar();

                if (exists > 0)
                {
                    string update = "UPDATE BakeryUserCart SET Qty = Qty + 1, UpdatedAt=GETDATE() WHERE BakeUID=@uid AND ProductID=@pid";
                    SqlCommand cmdUpdate = new SqlCommand(update, con);
                    cmdUpdate.Parameters.AddWithValue("@uid", Session["BakeUID"]);
                    cmdUpdate.Parameters.AddWithValue("@pid", pid);
                    cmdUpdate.ExecuteNonQuery();
                }
                else
                {
                    string insert = "INSERT INTO BakeryUserCart (BakeUID, ProductID, Qty) VALUES (@uid, @pid, 1)";
                    SqlCommand cmdInsert = new SqlCommand(insert, con);
                    cmdInsert.Parameters.AddWithValue("@uid", Session["BakeUID"]);
                    cmdInsert.Parameters.AddWithValue("@pid", pid);
                    cmdInsert.ExecuteNonQuery();
                }
            }
            bakery_MasterPage master = this.Master as bakery_MasterPage;
            if (master != null) master.UpdateCartCount();
            ScriptManager.RegisterStartupScript(this, GetType(), "alert", "alert('Added to cart!');", true);
        }
    }

    private void BindTrendingProducts()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string target = hfActiveTab.Value == "home" ? "HomeBaker" : (hfActiveTab.Value == "bakery" ? "Bakery" : "Organizer");
            string query = @"SELECT TOP 15 p.ProductID, p.ProductName, p.Price, p.ProductImage, p.IsVeg, c.CategoryName, ISNULL(sd.ShopName,'BakeLab') ShopName 
                             FROM SellerProducts p INNER JOIN Sellers s ON p.SellerID = s.SellerID
                             INNER JOIN SellerCategories c ON p.CategoryID = c.CategoryID
                             LEFT JOIN SellerDetails sd ON p.SellerID = sd.SellerID
                             WHERE s.Category = @Type AND s.IsApproved = 1 
                             ORDER BY p.ProductID DESC";

            SqlCommand cmd = new SqlCommand(query, conn);
            cmd.Parameters.AddWithValue("@Type", target);
            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            sda.Fill(dt);
            rptTrending.DataSource = dt;
            rptTrending.DataBind();
        }
    }

    public string GetCategoryIcon(object catName)
    {
        if (catName == null) return "https://cdn-icons-png.flaticon.com/512/3081/3081913.png";
        string name = catName.ToString().ToLower();
        if (name.Contains("cake")) return "https://cdn-icons-png.flaticon.com/512/2682/2682441.png";
        if (name.Contains("cookie")) return "https://cdn-icons-png.flaticon.com/512/541/541732.png";
        if (name.Contains("pastry")) return "https://cdn-icons-png.flaticon.com/512/992/992754.png";
        if (name.Contains("bread")) return "https://cdn-icons-png.flaticon.com/512/3035/3035083.png";
        if (name.Contains("brownie")) return "https://cdn-icons-png.flaticon.com/512/4605/4605214.png";
        return "https://cdn-icons-png.flaticon.com/512/3081/3081913.png";
    }

    public bool ShouldShowDietBadge(object categoryName)
    {
        if (categoryName == null) return false;
        string cat = categoryName.ToString().ToLower();
        return cat.Contains("cake") || cat.Contains("pastry") || cat.Contains("cookie") || cat.Contains("brownie") || cat.Contains("donut");
    }

    private void BindHeroBanners()
    {
        using (SqlConnection conn = new SqlConnection(connStr))
        {
            string query = "SELECT BannerImage FROM BannerSlides WHERE IsActive=1 ORDER BY BannerID DESC";
            SqlDataAdapter sda = new SqlDataAdapter(query, conn);
            DataTable dt = new DataTable();
            sda.Fill(dt);
            rptBanners.DataSource = dt;
            rptBanners.DataBind();
        }
    }
}