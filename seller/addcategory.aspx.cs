using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;
using System.Drawing;
using System.Web.UI.WebControls;

public partial class seller_addcategory : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    // Master Lists
    string[] bakeryItems = { "🎂 Cakes", "🍰 Pastries", "🍪 Cookies", "🍫 Brownies", "🍞 Breads & Buns", "🍩 Donuts", "🍔 Savouries & Snacks" };
    string[] organizerItems = { "🎉 Birthday Setup", "💍 Wedding Decor", "🎁 Gift Hampers", "🎈 Theme Parties", "🎊 Corporate Events", "💐 Floral Decor" };
    string[] homeBakerItems = { "🎂 Custom Fondant Cakes", "🍪 Homemade Cookies", "🧁 Cupcakes", "🥗 Healthy/Vegan Bakes", "🍫 Handcrafted Chocolates" };

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["SellerID"] == null)
        {
            Response.Redirect("sellerauth.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadMyCategories();
            LoadAllSuggestions(); // Saare tabs ka data ek sath load kardo
        }
    }

    // PAGINATION LOGIC: Jab user page number click karega
    protected void gvCategories_PageIndexChanging(object sender, GridViewPageEventArgs e)
    {
        gvCategories.PageIndex = e.NewPageIndex; // Naya page number set karo
        LoadMyCategories(); // Data fir se load karo
    }

    // Ek sath teeno tabs ki list banayenge aur jo added hain unko gayab karenge
    private void LoadAllSuggestions()
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);
        List<string> existingCats = new List<string>();

        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT CategoryName FROM SellerCategories WHERE SellerID = @sid";
            using (SqlCommand cmd = new SqlCommand(q, con))
            {
                cmd.Parameters.AddWithValue("@sid", sellerId);
                con.Open();
                using (SqlDataReader dr = cmd.ExecuteReader())
                {
                    while (dr.Read())
                    {
                        existingCats.Add(dr["CategoryName"].ToString().Trim());
                    }
                }
            }
        }

        // Bakery Load
        chkBakery.Items.Clear();
        int bCount = 0;
        foreach (string item in bakeryItems)
        {
            if (!existingCats.Contains(item)) { chkBakery.Items.Add(new ListItem(item, item)); bCount++; }
        }
        lblNoBakery.Visible = (bCount == 0);

        // Organizer Load
        chkOrganizer.Items.Clear();
        int oCount = 0;
        foreach (string item in organizerItems)
        {
            if (!existingCats.Contains(item)) { chkOrganizer.Items.Add(new ListItem(item, item)); oCount++; }
        }
        lblNoOrg.Visible = (oCount == 0);

        // Home Baker Load
        chkHomeBaker.Items.Clear();
        int hCount = 0;
        foreach (string item in homeBakerItems)
        {
            if (!existingCats.Contains(item)) { chkHomeBaker.Items.Add(new ListItem(item, item)); hCount++; }
        }
        lblNoHome.Visible = (hCount == 0);
    }

    private void LoadMyCategories()
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);
        using (SqlConnection con = new SqlConnection(cs))
        {
            string query = "SELECT CategoryID, CategoryName FROM SellerCategories WHERE SellerID = @sid ORDER BY CategoryID DESC";
            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                cmd.Parameters.AddWithValue("@sid", sellerId);
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    gvCategories.DataSource = dt;
                    gvCategories.DataBind();
                }
            }
        }
    }

    // AI Emoji Generator
    private string AutoAssignEmoji(string input)
    {
        string raw = input.Trim();
        if (string.IsNullOrEmpty(raw)) return raw;

        if (!char.IsLetterOrDigit(raw[0]) && !char.IsPunctuation(raw[0])) return raw;

        string lower = raw.ToLower();
        if (lower.Contains("cake") || lower.Contains("fondant")) return "🎂 " + raw;
        if (lower.Contains("pastry") || lower.Contains("puff")) return "🍰 " + raw;
        if (lower.Contains("cookie") || lower.Contains("biscuit") || lower.Contains("nan khatai")) return "🍪 " + raw;
        if (lower.Contains("brownie") || lower.Contains("chocolate")) return "🍫 " + raw;
        if (lower.Contains("bread") || lower.Contains("bun") || lower.Contains("pav")) return "🍞 " + raw;
        if (lower.Contains("donut") || lower.Contains("doughnut")) return "🍩 " + raw;
        if (lower.Contains("muffin") || lower.Contains("cupcake")) return "🧁 " + raw;
        if (lower.Contains("pizza") || lower.Contains("burger") || lower.Contains("snack") || lower.Contains("savoury")) return "🍔 " + raw;
        if (lower.Contains("hamper") || lower.Contains("gift")) return "🎁 " + raw;
        if (lower.Contains("wedding") || lower.Contains("event") || lower.Contains("party") || lower.Contains("decor")) return "🎉 " + raw;
        if (lower.Contains("vegan") || lower.Contains("healthy") || lower.Contains("salad")) return "🥗 " + raw;
        if (lower.Contains("ice cream") || lower.Contains("dessert")) return "🍨 " + raw;
        if (lower.Contains("drink") || lower.Contains("shake") || lower.Contains("coffee")) return "🥤 " + raw;

        return "✨ " + raw;
    }

    // EK SAATH SAB KUCH SAVE KARNE WALA BUTTON
    protected void btnSaveBulk_Click(object sender, EventArgs e)
    {
        int sellerId = Convert.ToInt32(Session["SellerID"]);
        List<string> categoriesToAdd = new List<string>();

        // 1. Bakery se uthao
        foreach (ListItem item in chkBakery.Items) if (item.Selected) categoriesToAdd.Add(item.Value);

        // 2. Organizer se uthao
        foreach (ListItem item in chkOrganizer.Items) if (item.Selected) categoriesToAdd.Add(item.Value);

        // 3. Home Baker se uthao
        foreach (ListItem item in chkHomeBaker.Items) if (item.Selected) categoriesToAdd.Add(item.Value);

        // 4. Custom Input se AI emoji banwa ke uthao
        string customInput = txtCustomCategory.Text;
        if (!string.IsNullOrEmpty(customInput))
        {
            string[] parts = customInput.Split(',');
            foreach (string part in parts)
            {
                string cleanPart = part.Trim();
                if (!string.IsNullOrEmpty(cleanPart))
                {
                    string smartCategory = AutoAssignEmoji(cleanPart);
                    if (!categoriesToAdd.Contains(smartCategory)) categoriesToAdd.Add(smartCategory);
                }
            }
        }

        if (categoriesToAdd.Count == 0)
        {
            ShowMessage("Bhai, kam se kam ek item toh select ya type kar!", Color.Red);
            return;
        }

        int addedCount = 0;

        using (SqlConnection con = new SqlConnection(cs))
        {
            con.Open();
            foreach (string catName in categoriesToAdd)
            {
                SqlCommand checkCmd = new SqlCommand("SELECT COUNT(*) FROM SellerCategories WHERE SellerID=@sid AND CategoryName=@cat", con);
                checkCmd.Parameters.AddWithValue("@sid", sellerId);
                checkCmd.Parameters.AddWithValue("@cat", catName);

                if (Convert.ToInt32(checkCmd.ExecuteScalar()) == 0)
                {
                    SqlCommand insertCmd = new SqlCommand("INSERT INTO SellerCategories (SellerID, CategoryName) VALUES (@sid, @cat)", con);
                    insertCmd.Parameters.AddWithValue("@sid", sellerId);
                    insertCmd.Parameters.AddWithValue("@cat", catName);
                    insertCmd.ExecuteNonQuery();
                    addedCount++;
                }
            }
        }

        txtCustomCategory.Text = "";
        LoadMyCategories();
        LoadAllSuggestions(); // Saare tabs se added items ek sath gayab kar do!

        if (addedCount > 0)
            ShowMessage("Boom! " + addedCount + " items ek sath add ho gaye! Ab maje aayenge.", Color.Green);
        else
            ShowMessage("Pehle se sab daal rakha hai. Kuch naya socho!", Color.Orange);
    }

    protected void gvCategories_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
    {
        if (e.CommandName == "DeleteCat")
        {
            int catId = Convert.ToInt32(e.CommandArgument);
            int sellerId = Convert.ToInt32(Session["SellerID"]);

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand("DELETE FROM SellerCategories WHERE CategoryID=@cid AND SellerID=@sid", con);
                cmd.Parameters.AddWithValue("@cid", catId);
                cmd.Parameters.AddWithValue("@sid", sellerId);
                con.Open();
                cmd.ExecuteNonQuery();
            }

            ShowMessage("Item uda diya! Wapas aana chahe to select kar lena.", Color.Red);
            LoadMyCategories();
            LoadAllSuggestions(); // Item wapas suggestions me aa jayega
        }
    }

    private void ShowMessage(string msg, Color color)
    {
        lblMsg.Text = msg;
        lblMsg.ForeColor = color;
    }
}