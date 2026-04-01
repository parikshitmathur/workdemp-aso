using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

public partial class admin_liveupdate : System.Web.UI.Page
{
    string connStr = ConfigurationManager.ConnectionStrings["bakery"].ConnectionString;

    double adminLat = 25.3463; // Bhilwara
    double adminLng = 74.6364;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
            LoadSellers();
    }

    void LoadSellers()
    {
        using (SqlConnection con = new SqlConnection(connStr))
        {
            SqlDataAdapter da = new SqlDataAdapter("SELECT * FROM Sellers", con);
            DataTable dt = new DataTable();
            da.Fill(dt);

            rptSellers.DataSource = dt;
            rptSellers.DataBind();
        }
    }

    public string GetStatusClass(object lastUpdated)
    {
        if (lastUpdated == DBNull.Value || lastUpdated == null)
            return "status offline";

        DateTime dt = Convert.ToDateTime(lastUpdated);

        return (DateTime.Now - dt).TotalSeconds < 60
            ? "status online"
            : "status offline";
    }

    public string GetStatusText(object lastUpdated)
    {
        if (lastUpdated == DBNull.Value || lastUpdated == null)
            return "🔴 Offline";

        DateTime dt = Convert.ToDateTime(lastUpdated);

        return (DateTime.Now - dt).TotalSeconds < 60
            ? "🟢 Online"
            : "🔴 Offline";
    }

    public string GetSafeDistance(object latObj, object lngObj)
    {
        if (latObj == DBNull.Value || lngObj == DBNull.Value ||
            latObj == null || lngObj == null)
            return "N/A";

        double lat = Convert.ToDouble(latObj);
        double lng = Convert.ToDouble(lngObj);

        return GetDistanceFromAdmin(lat, lng).ToString("0.00") + " KM";
    }

    double GetDistanceFromAdmin(double sellerLat, double sellerLng)
    {
        double R = 6371;

        double dLat = ToRadians(sellerLat - adminLat);
        double dLng = ToRadians(sellerLng - adminLng);

        double a =
            Math.Sin(dLat / 2) * Math.Sin(dLat / 2) +
            Math.Cos(ToRadians(adminLat)) *
            Math.Cos(ToRadians(sellerLat)) *
            Math.Sin(dLng / 2) * Math.Sin(dLng / 2);

        double c = 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));

        return R * c;
    }

    double ToRadians(double deg)
    {
        return deg * (Math.PI / 180);
    }

    public string ShowMap(object latObj, object lngObj)
    {
        if (latObj == DBNull.Value || lngObj == DBNull.Value ||
            latObj == null || lngObj == null)
            return "";

        return "<iframe src='https://www.google.com/maps?q=" +
               latObj + "," + lngObj +
               "&output=embed'></iframe>";
    }
}