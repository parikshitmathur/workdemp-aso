using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class bakery_review : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["BakeUID"] == null) Response.Redirect("login.aspx");
        if (!IsPostBack) LoadData();
    }

    void LoadData()
    {
        string oid = Request.QueryString["oid"];
        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = @"SELECT TOP 1 P.ProductName, P.ProductImage, P.ProductID 
                         FROM OrderItems OI 
                         INNER JOIN SellerProducts P ON OI.ProductID = P.ProductID 
                         WHERE OI.OrderID = @oid";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@oid", oid);
            con.Open();
            SqlDataReader dr = cmd.ExecuteReader();
            if (dr.Read())
            {
                litProdName.Text = dr["ProductName"].ToString();
                ViewState["CurrentPID"] = dr["ProductID"].ToString();
                ViewState["ProdImg"] = dr["ProductImage"].ToString(); // Image name e.g. "cake1.jpg"
            }
        }
    }

    // Image Path Fix: Folder 'photo'
    public string GetProductImage()
    {
        if (ViewState["ProdImg"] != null)
        {
            // Aapka path: http://localhost:56143/bakery-portal/photo/
            return ResolveUrl("~/photo/" + ViewState["ProdImg"].ToString());
        }
        return "https://via.placeholder.com/120";
    }

    protected void btnSubmitReview_Click(object sender, EventArgs e)
    {
        // 🔥 Star Value Fix: Fetching directly from Request.Form
        string rating = Request.Form["rating_val"];

        if (string.IsNullOrEmpty(rating))
        {
            Response.Write("<script>alert('Bhai, star rating toh select karo!');</script>");
            return;
        }

        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "INSERT INTO ProductReviews (ProductID, CustomerName, Rating, ReviewText) VALUES (@pid, @name, @rate, @txt)";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@pid", ViewState["CurrentPID"]);
            cmd.Parameters.AddWithValue("@name", Session["FullName"] ?? "Customer Bhai");
            cmd.Parameters.AddWithValue("@rate", rating);
            cmd.Parameters.AddWithValue("@txt", txtReview.Text.Trim());

            con.Open();
            cmd.ExecuteNonQuery();
        }
        Response.Write("<script>alert('Review saved! Dil se shukriya. ❤️'); window.location='my-account.aspx';</script>");
    }
}