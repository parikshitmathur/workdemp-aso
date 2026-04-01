using System;
using System.Data.SqlClient;
using System.Configuration;

public partial class bakery_order_status : System.Web.UI.Page
{
    string cs = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (Session["BakeUID"] == null) Response.Redirect("login.aspx");
        if (!IsPostBack) LoadStatus();
    }

    protected void Timer1_Tick(object sender, EventArgs e) { LoadStatus(); }

    void LoadStatus()
    {
        string oid = Request.QueryString["oid"];
        if (string.IsNullOrEmpty(oid)) return;
        litTrackingOID.Text = oid;

        using (SqlConnection con = new SqlConnection(cs))
        {
            string q = "SELECT OrderStatus FROM Orders WHERE OrderID=@id";
            SqlCommand cmd = new SqlCommand(q, con);
            cmd.Parameters.AddWithValue("@id", oid);
            con.Open();
            object result = cmd.ExecuteScalar();

            if (result == null) return;
            string status = result.ToString();
            lblStatus.Text = status;

            ResetSteps();
            UpdateStepper(status);

            // 1. Cancel Logic: Only if Placed
            if (status == "Placed")
            {
                lnkCancelOrder.Visible = true;
                lnkCancelOrder.NavigateUrl = "cancel-order.aspx?oid=" + oid;
            }
            else
            {
                lnkCancelOrder.Visible = false;
            }

            // 2. Complaint & Delivered Logic
            if (status == "Delivered")
            {
                pnlTracking.Visible = false;
                pnlDelivered.Visible = true;
                lnkComplaintFinal.NavigateUrl = "complaint.aspx?oid=" + oid;
                Timer1.Enabled = false; // Stop refresh once delivered
            }
            else
            {
                pnlTracking.Visible = true;
                pnlDelivered.Visible = false;
                // Complaint button hidden until delivered
                lnkComplaint.Visible = false;
            }
        }
    }

    void UpdateStepper(string status)
    {
        step1.Attributes["class"] = "step completed";
        icon1.InnerHtml = "<i class='fa fa-check'></i>";

        if (status == "Placed")
        {
            step2.Attributes["class"] = "step active";
            progressBar.Style["width"] = "20%";
            lblMsg.Text = "Waiting for Bakery to accept your order...";
        }
        else if (status == "Accepted")
        {
            step2.Attributes["class"] = "step completed";
            icon2.InnerHtml = "<i class='fa fa-check'></i>";
            step3.Attributes["class"] = "step active";
            lblStep3Text.Text = "Baking";
            progressBar.Style["width"] = "55%";
            lblMsg.Text = "Baker is working their magic! 👨‍🍳";
        }
        else if (status == "Out for Delivery")
        {
            step2.Attributes["class"] = "step completed";
            icon2.InnerHtml = "<i class='fa fa-check'></i>";
            step3.Attributes["class"] = "step active";
            lblStep3Text.Text = "On the Way";
            icon3.InnerHtml = "<i class='fa fa-motorcycle'></i>";
            progressBar.Style["width"] = "85%";
            lblMsg.Text = "Rider is heading your way! 🛵";
        }
    }

    void ResetSteps()
    {
        step1.Attributes["class"] = "step"; step2.Attributes["class"] = "step"; step3.Attributes["class"] = "step";
        icon1.InnerHtml = "<i class='fa fa-shopping-bag'></i>"; icon2.InnerHtml = "<i class='fa fa-fire'></i>"; icon3.InnerHtml = "<i class='fa fa-motorcycle'></i>";
    }
}