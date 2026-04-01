using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class admin_Customers : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindCustomerData();
            FetchSummaryStats();
        }
    }

    private void BindCustomerData(string search = "")
    {
        using (SqlConnection conn = new SqlConnection(cs))
        {
            // Query updated with your exact DB column names
            string sql = "SELECT BakeUID, BakeFullName, BakeEmail, BakePhone, JoinedDate, ProfileImage FROM BakeUsers";

            if (!string.IsNullOrEmpty(search))
            {
                sql += " WHERE BakeFullName LIKE @query OR BakeEmail LIKE @query OR BakePhone LIKE @query";
            }
            sql += " ORDER BY JoinedDate DESC";

            SqlCommand cmd = new SqlCommand(sql, conn);
            if (!string.IsNullOrEmpty(search))
            {
                cmd.Parameters.AddWithValue("@query", "%" + search + "%");
            }

            SqlDataAdapter sda = new SqlDataAdapter(cmd);
            DataTable dt = new DataTable();

            try
            {
                sda.Fill(dt);
                rptCustomers.DataSource = dt;
                rptCustomers.DataBind();
                divEmpty.Visible = (dt.Rows.Count == 0);
            }
            catch (Exception ex)
            {
                // Logic to handle DB error
            }
        }
    }

    private void FetchSummaryStats()
    {
        using (SqlConnection conn = new SqlConnection(cs))
        {
            try
            {
                conn.Open();
                // Total Customers
                SqlCommand cmdTotal = new SqlCommand("SELECT COUNT(*) FROM BakeUsers", conn);
                litTotalCustomers.Text = cmdTotal.ExecuteScalar().ToString();

                // New this month
                string monthQuery = "SELECT COUNT(*) FROM BakeUsers WHERE MONTH(JoinedDate) = MONTH(GETDATE()) AND YEAR(JoinedDate) = YEAR(GETDATE())";
                SqlCommand cmdMonth = new SqlCommand(monthQuery, conn);
                litNewCustomers.Text = cmdMonth.ExecuteScalar().ToString();
            }
            catch { }
        }
    }

    protected void txtSearch_TextChanged(object sender, EventArgs e)
    {
        BindCustomerData(txtSearch.Text.Trim());
    }
}