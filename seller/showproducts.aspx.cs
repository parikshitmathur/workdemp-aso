using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Drawing;
using System.IO;
using System.Web.UI;  // <--- YE LINE ADD KARNI HAI BAS!

public partial class showproducts : System.Web.UI.Page
{
    // Baaki ka poora code same rahega...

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
            BindEditCategories(); // Modal ke dropdown me categories laane ke liye
            LoadProducts("", "", "");
        }
    }

    // Modal wale DropDown ko bind karna
    private void BindEditCategories()
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = "SELECT CategoryID, CategoryName FROM SellerCategories WHERE SellerID = @sid ORDER BY CategoryName ASC";
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.AddWithValue("@sid", sellerId);
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);

                    ddlEditCategory.DataSource = dt;
                    ddlEditCategory.DataTextField = "CategoryName";
                    ddlEditCategory.DataValueField = "CategoryID";
                    ddlEditCategory.DataBind();
                }
            }
        }
    }

    private void LoadProducts(string search, string fromDate, string toDate)
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = @"
                SELECT p.ProductID, p.ProductName, p.Price, p.ProductImage, p.IsVeg, p.CreatedAt, c.CategoryName 
                FROM SellerProducts p
                INNER JOIN SellerCategories c ON p.CategoryID = c.CategoryID
                WHERE p.SellerID = @sid ";

            if (!string.IsNullOrEmpty(search))
                query += " AND (p.ProductName LIKE @search OR c.CategoryName LIKE @search) ";

            if (!string.IsNullOrEmpty(fromDate))
                query += " AND CAST(p.CreatedAt AS DATE) >= @fromDate ";

            if (!string.IsNullOrEmpty(toDate))
                query += " AND CAST(p.CreatedAt AS DATE) <= @toDate ";

            query += " ORDER BY p.ProductID DESC";

            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.AddWithValue("@sid", sellerId);
                if (!string.IsNullOrEmpty(search)) cmd.Parameters.AddWithValue("@search", "%" + search + "%");
                if (!string.IsNullOrEmpty(fromDate)) cmd.Parameters.AddWithValue("@fromDate", fromDate);
                if (!string.IsNullOrEmpty(toDate)) cmd.Parameters.AddWithValue("@toDate", toDate);

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvProducts.DataSource = dt;
                    gvProducts.DataBind();
                }
            }
        }
    }

    protected void btnSearch_Click(object sender, EventArgs e)
    {
        LoadProducts(txtSearch.Text.Trim(), txtFromDate.Text, txtToDate.Text);
    }

    protected void btnClear_Click(object sender, EventArgs e)
    {
        txtSearch.Text = "";
        txtFromDate.Text = "";
        txtToDate.Text = "";
        LoadProducts("", "", "");
        lblMsg.Text = "";
    }

    // YAHI HAI MAIN EDIT AUR DELETE KA KHEL
    protected void gvProducts_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);

        if (e.CommandName == "EditProd")
        {
            int prodId = Convert.ToInt32(e.CommandArgument);

            // Database se product ki purani details lao
            using (SqlConnection con = new SqlConnection(cs))
            {
                string q = "SELECT * FROM SellerProducts WHERE ProductID=@pid AND SellerID=@sid";
                using (SqlCommand cmd = new SqlCommand(q, con))
                {
                    cmd.Parameters.AddWithValue("@pid", prodId);
                    cmd.Parameters.AddWithValue("@sid", sellerId);
                    con.Open();
                    SqlDataReader dr = cmd.ExecuteReader();

                    if (dr.Read())
                    {
                        // Modal me values bhar do
                        hfEditProdID.Value = dr["ProductID"].ToString();
                        hfOldImagePath.Value = dr["ProductImage"].ToString();

                        txtEditName.Text = dr["ProductName"].ToString();
                        txtEditPrice.Text = Convert.ToDecimal(dr["Price"]).ToString("0.00");
                        txtEditDesc.Text = dr["Description"].ToString();

                        // Category Set
                        if (ddlEditCategory.Items.FindByValue(dr["CategoryID"].ToString()) != null)
                            ddlEditCategory.SelectedValue = dr["CategoryID"].ToString();

                        // Veg/Egg Set
                        bool isVeg = Convert.ToBoolean(dr["IsVeg"]);
                        rbEditVeg.Checked = isVeg;
                        rbEditEgg.Checked = !isVeg;

                        // Modal ko javascript se open karo
                        ScriptManager.RegisterStartupScript(this, this.GetType(), "Pop", "openEditModal();", true);
                    }
                }
            }
        }
        else if (e.CommandName == "DeleteProd")
        {
            string[] args = e.CommandArgument.ToString().Split('|');
            int prodId = Convert.ToInt32(args[0]);
            string imgPath = args.Length > 1 ? args[1] : "";

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand("DELETE FROM SellerProducts WHERE ProductID=@pid AND SellerID=@sid", con);
                cmd.Parameters.AddWithValue("@pid", prodId);
                cmd.Parameters.AddWithValue("@sid", sellerId);
                con.Open();
                int rows = cmd.ExecuteNonQuery();

                if (rows > 0 && !string.IsNullOrEmpty(imgPath))
                {
                    string fullPath = Server.MapPath("~/" + imgPath);
                    if (File.Exists(fullPath)) File.Delete(fullPath);
                }
            }

            lblMsg.Text = "Product aur uski photo, dono saaf kar diye gaye!";
            lblMsg.ForeColor = Color.Red;
            LoadProducts(txtSearch.Text.Trim(), txtFromDate.Text, txtToDate.Text);
        }
    }

    // MODAL KE ANDAR WALA "SAVE CHANGES" BUTTON
    protected void btnUpdateProd_Click(object sender, EventArgs e)
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);
        int prodId = Convert.ToInt32(hfEditProdID.Value);

        string name = txtEditName.Text.Trim();
        string catId = ddlEditCategory.SelectedValue;
        string price = txtEditPrice.Text.Trim();
        string desc = txtEditDesc.Text.Trim();
        int isVeg = rbEditVeg.Checked ? 1 : 0;

        // Agar nayi image upload nahi ki, toh purani wali hi use karenge
        string finalImagePath = hfOldImagePath.Value;

        // Image Update Logic
        if (fuEditImage.HasFile)
        {
            try
            {
                string folderPath = Server.MapPath("~/assets/img/seller-img/");
                string ext = Path.GetExtension(fuEditImage.FileName).ToLower();

                if (ext != ".jpg" && ext != ".jpeg" && ext != ".png" && ext != ".webp")
                {
                    lblMsg.Text = "Sirf JPG, PNG ya WEBP allow hain!";
                    lblMsg.ForeColor = Color.Red;
                    return;
                }

                // Delete old image logically
                if (!string.IsNullOrEmpty(finalImagePath))
                {
                    string oldFullPath = Server.MapPath("~/" + finalImagePath);
                    if (File.Exists(oldFullPath)) File.Delete(oldFullPath);
                }

                // Save new image
                string uniqueNumber = DateTime.Now.Ticks.ToString().Substring(8, 6);
                string fileName = "seller-product-" + sellerId + "-" + uniqueNumber + ext;
                fuEditImage.SaveAs(folderPath + fileName);

                finalImagePath = "assets/img/seller-img/" + fileName;
            }
            catch (Exception ex)
            {
                lblMsg.Text = "Image upload me error: " + ex.Message;
                lblMsg.ForeColor = Color.Red;
                return;
            }
        }

        // Database Update
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = "UPDATE SellerProducts SET CategoryID=@cid, ProductName=@name, Price=@price, Description=@desc, ProductImage=@img, IsVeg=@veg WHERE ProductID=@pid AND SellerID=@sid";
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.AddWithValue("@cid", catId);
                cmd.Parameters.AddWithValue("@name", name);
                cmd.Parameters.AddWithValue("@price", Convert.ToDecimal(price));
                cmd.Parameters.AddWithValue("@desc", string.IsNullOrEmpty(desc) ? (object)DBNull.Value : desc);
                cmd.Parameters.AddWithValue("@img", finalImagePath);
                cmd.Parameters.AddWithValue("@veg", isVeg);
                cmd.Parameters.AddWithValue("@pid", prodId);
                cmd.Parameters.AddWithValue("@sid", sellerId);

                con.Open();
                cmd.ExecuteNonQuery();
            }
        }

        lblMsg.Text = "Ekdum badhiya! Product details update ho gayi.";
        lblMsg.ForeColor = Color.Green;

        // Refresh Table
        LoadProducts(txtSearch.Text.Trim(), txtFromDate.Text, txtToDate.Text);

        // Close Modal via JS
        ScriptManager.RegisterStartupScript(this, this.GetType(), "Close", "closeEditModal();", true);
    }
}