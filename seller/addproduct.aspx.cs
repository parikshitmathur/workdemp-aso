using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.IO;
using System.Drawing;
using System.Web.UI.WebControls;

public partial class seller_addproduct : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
        {
            Response.Redirect("sellerauth.aspx");
            return;
        }

        if (!IsPostBack)
        {
            BindCategories();
            dietSection.Visible = false; // By default hide until category selected
        }
    }

    private void BindCategories()
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = "SELECT CategoryID, CategoryName FROM SellerCategories WHERE SellerID=@sid ORDER BY CategoryName ASC";
            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@sid", sellerId);
            SqlDataAdapter da = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();
            da.Fill(dt);

            ddlCategory.DataSource = dt;
            ddlCategory.DataTextField = "CategoryName";
            ddlCategory.DataValueField = "CategoryID";
            ddlCategory.DataBind();
            ddlCategory.Items.Insert(0, new ListItem("-- Select Category --", "0"));
        }
    }

    protected void ddlCategory_SelectedIndexChanged(object sender, EventArgs e)
    {
        if (ddlCategory.SelectedValue == "0")
        {
            dietSection.Visible = false;
            return;
        }

        string cat = ddlCategory.SelectedItem.Text.ToLower();

        // Logic: Agar category mein "Cake", "Pastry", "Cookie", "Brownie", "Muffin", "Donut" 
        // ya "Bakery" word hai, toh hi Egg/Eggless option dikhao.
        if (cat.Contains("cake") || cat.Contains("pastry") || cat.Contains("cookie") ||
            cat.Contains("bread") || cat.Contains("brownie") || cat.Contains("donut") ||
            cat.Contains("muffin") || cat.Contains("cupcake") || cat.Contains("bakery"))
        {
            dietSection.Visible = true;
        }
        else
        {
            dietSection.Visible = false;
        }
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);
        string name = txtName.Text.Trim();
        string catId = ddlCategory.SelectedValue;
        string price = txtPrice.Text.Trim();
        string desc = txtDesc.Text.Trim();

        // Agar diet section visible nahi hai, toh default Veg (1) save karein
        int isVeg = (dietSection.Visible) ? (rbVeg.Checked ? 1 : 0) : 1;

        if (string.IsNullOrEmpty(name) || catId == "0" || string.IsNullOrEmpty(price))
        {
            lblMsg.Text = "⚠️ Name, Category and Price are required!";
            lblMsg.ForeColor = Color.Red;
            return;
        }

        string imagePath = "assets/img/default-product.png"; // Default image

        if (fuImage.HasFile)
        {
            string folderPath = Server.MapPath("~/assets/img/seller-img/");
            if (!Directory.Exists(folderPath)) Directory.CreateDirectory(folderPath);

            string ext = Path.GetExtension(fuImage.FileName);
            string fileName = "product-" + DateTime.Now.Ticks + ext;
            fuImage.SaveAs(folderPath + fileName);
            imagePath = "assets/img/seller-img/" + fileName;
        }

        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = "INSERT INTO SellerProducts (SellerID, CategoryID, ProductName, Price, Description, ProductImage, IsVeg) VALUES (@sid, @cid, @name, @price, @desc, @img, @veg)";
            SqlCommand cmd = new SqlCommand(query, con);
            cmd.Parameters.AddWithValue("@sid", sellerId);
            cmd.Parameters.AddWithValue("@cid", catId);
            cmd.Parameters.AddWithValue("@name", name);
            cmd.Parameters.AddWithValue("@price", Convert.ToDecimal(price));
            cmd.Parameters.AddWithValue("@desc", desc);
            cmd.Parameters.AddWithValue("@img", imagePath);
            cmd.Parameters.AddWithValue("@veg", isVeg);

            con.Open();
            cmd.ExecuteNonQuery();
        }

        lblMsg.Text = "✅ Product Added Successfully! Market me aag laga di.";
        lblMsg.ForeColor = Color.Green;

        // Clear Form
        txtName.Text = "";
        txtPrice.Text = "";
        txtDesc.Text = "";
        ddlCategory.SelectedIndex = 0;
        dietSection.Visible = false;
    }
}