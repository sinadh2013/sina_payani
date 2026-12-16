using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;
using System.Web.UI.WebControls;

public partial class admin_statsAdmin : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!Page.IsPostBack)
        {
            PopulateStaticDropdowns();
            RefreshAll();
        }
    }

    private void PopulateStaticDropdowns()
    {
        int currentPersianYear, currentPersianMonth;
        StatsHelper.GetCurrentPersianYearMonth(out currentPersianYear, out currentPersianMonth);

        List<int> years = new List<int>();
        for (int y = currentPersianYear; y >= currentPersianYear - 4; y--) years.Add(y);

        DropDownList[] yearDropdowns = { DropDownOverallYear, DropDownProdYear, DropDownOverallDailyYear, DropDownProdDailyYear };
        foreach (DropDownList ddl in yearDropdowns)
        {
            ddl.Items.Clear();
            foreach (int y in years) ddl.Items.Add(new ListItem(y.ToString(), y.ToString()));
            ddl.SelectedValue = currentPersianYear.ToString();
        }

        DropDownList[] monthDropdowns = { DropDownOverallDailyMonth, DropDownProdDailyMonth };
        foreach (DropDownList ddl in monthDropdowns)
        {
            ddl.Items.Clear();
            for (int m = 1; m <= 12; m++) ddl.Items.Add(new ListItem(StatsHelper.PersianMonthNames[m - 1], m.ToString()));
            ddl.SelectedValue = currentPersianMonth.ToString();
        }

        List<ProductOption> products = StatsHelper.GetAllProducts();
        DropDownList[] productDropdowns = { DropDownProductForSales, DropDownProductForCart, DropDownProductForViews };
        foreach (DropDownList ddl in productDropdowns)
        {
            ddl.Items.Clear();
            ddl.Items.Add(new ListItem("— انتخاب کن —", "0"));
            foreach (ProductOption p in products) ddl.Items.Add(new ListItem(p.Name, p.Id.ToString()));
        }
    }

    protected void DropDownOverallYear_Changed(object sender, EventArgs e) { RefreshAll(); }
    protected void DropDownProductForSales_Changed(object sender, EventArgs e) { RefreshAll(); }
    protected void DropDownProdYear_Changed(object sender, EventArgs e) { RefreshAll(); }
    protected void ButtonOverallDailyGo_Click(object sender, EventArgs e) { RefreshAll(); }
    protected void ButtonProdDailyGo_Click(object sender, EventArgs e) { RefreshAll(); }
    protected void DropDownProductForCart_Changed(object sender, EventArgs e) { RefreshAll(); }
    protected void DropDownProductForViews_Changed(object sender, EventArgs e) { RefreshAll(); }

    private void RefreshAll()
    {
        int currentPersianYear, currentPersianMonth;
        StatsHelper.GetCurrentPersianYearMonth(out currentPersianYear, out currentPersianMonth);

        // ---------- بخش ۱-الف: فروش کلی ----------
        decimal t, m, y;
        StatsHelper.GetSalesNumbers(0, out t, out m, out y);
        LiteralOverallToday.Text = FormatToman(t);
        LiteralOverallMonth.Text = FormatToman(m);
        LiteralOverallYear.Text = FormatToman(y);

        int overallYear = ParseIntOrDefault(DropDownOverallYear.SelectedValue, currentPersianYear);
        List<MonthlyPoint> overallYearly = StatsHelper.GetYearlyChart(overallYear, 0);
        LiteralOverallYearlyLabels.Text = BuildMonthLabelsJson();
        LiteralOverallYearlyData.Text = BuildDataJson(overallYearly, p => p.Total);

        int odYear = ParseIntOrDefault(DropDownOverallDailyYear.SelectedValue, currentPersianYear);
        int odMonth = ParseIntOrDefault(DropDownOverallDailyMonth.SelectedValue, currentPersianMonth);
        List<DailyPoint> overallDaily = StatsHelper.GetDailyChart(odYear, odMonth, 0);
        LiteralOverallDailyLabels.Text = BuildDayLabelsJson(overallDaily.Count);
        LiteralOverallDailyData.Text = BuildDataJson(overallDaily, p => p.Total);

        // ---------- بخش ۱-ب: فروش یک محصول ----------
        int selectedProductForSales = ParseIntOrDefault(DropDownProductForSales.SelectedValue, 0);
        if (selectedProductForSales > 0)
        {
            decimal pt, pm, py;
            StatsHelper.GetSalesNumbers(selectedProductForSales, out pt, out pm, out py);
            LiteralProdToday.Text = FormatToman(pt);
            LiteralProdMonth.Text = FormatToman(pm);
            LiteralProdYear.Text = FormatToman(py);

            int prodYear = ParseIntOrDefault(DropDownProdYear.SelectedValue, currentPersianYear);
            List<MonthlyPoint> prodYearly = StatsHelper.GetYearlyChart(prodYear, selectedProductForSales);
            LiteralProdYearlyLabels.Text = BuildMonthLabelsJson();
            LiteralProdYearlyData.Text = BuildDataJson(prodYearly, p => p.Total);

            int pdYear = ParseIntOrDefault(DropDownProdDailyYear.SelectedValue, currentPersianYear);
            int pdMonth = ParseIntOrDefault(DropDownProdDailyMonth.SelectedValue, currentPersianMonth);
            List<DailyPoint> prodDaily = StatsHelper.GetDailyChart(pdYear, pdMonth, selectedProductForSales);
            LiteralProdDailyLabels.Text = BuildDayLabelsJson(prodDaily.Count);
            LiteralProdDailyData.Text = BuildDataJson(prodDaily, p => p.Total);
        }
        else
        {
            LiteralProdToday.Text = LiteralProdMonth.Text = LiteralProdYear.Text = "-";
            LiteralProdYearlyLabels.Text = "[]";
            LiteralProdYearlyData.Text = "[]";
            LiteralProdDailyLabels.Text = "[]";
            LiteralProdDailyData.Text = "[]";
        }

        // ---------- بخش ۲: سبد خرید ----------
        int totalCartItems, mostAddedQty;
        string mostAddedName;
        StatsHelper.GetCartStats(out totalCartItems, out mostAddedName, out mostAddedQty);
        LiteralCartTotal.Text = totalCartItems.ToString();
        LiteralMostAdded.Text = (mostAddedName == null) ? "هنوز چیزی نیست" : (mostAddedName + " (" + mostAddedQty + " عدد)");

        int cartProductId = ParseIntOrDefault(DropDownProductForCart.SelectedValue, 0);
        LiteralCartForProduct.Text = cartProductId > 0 ? StatsHelper.GetCartCountForProduct(cartProductId).ToString() : "-";

        // ---------- بخش ۳: بازدید سایت ----------
        int vt, vm, vy;
        StatsHelper.GetVisitStats(out vt, out vm, out vy);
        LiteralVisitToday.Text = vt.ToString();
        LiteralVisitMonth.Text = vm.ToString();
        LiteralVisitYear.Text = vy.ToString();

        // ---------- بخش ۴: بازدید یک محصول ----------
        int viewProductId = ParseIntOrDefault(DropDownProductForViews.SelectedValue, 0);
        if (viewProductId > 0)
        {
            int pvt, pvm, pvy;
            StatsHelper.GetProductViewStats(viewProductId, out pvt, out pvm, out pvy);
            LiteralViewToday.Text = pvt.ToString();
            LiteralViewMonth.Text = pvm.ToString();
            LiteralViewYear.Text = pvy.ToString();
        }
        else
        {
            LiteralViewToday.Text = LiteralViewMonth.Text = LiteralViewYear.Text = "-";
        }
    }

    private string FormatToman(decimal val)
    {
        return val.ToString("N0", CultureInfo.InvariantCulture) + " تومان";
    }

    private int ParseIntOrDefault(string s, int def)
    {
        int v;
        return int.TryParse(s, out v) ? v : def;
    }

    private string BuildMonthLabelsJson()
    {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < StatsHelper.PersianMonthNames.Length; i++)
        {
            if (i > 0) sb.Append(",");
            sb.Append("\"").Append(StatsHelper.PersianMonthNames[i]).Append("\"");
        }
        sb.Append("]");
        return sb.ToString();
    }

    private string BuildDayLabelsJson(int count)
    {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 1; i <= count; i++)
        {
            if (i > 1) sb.Append(",");
            sb.Append(i);
        }
        sb.Append("]");
        return sb.ToString();
    }

    private string BuildDataJson<T>(List<T> items, Func<T, decimal> selector)
    {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < items.Count; i++)
        {
            if (i > 0) sb.Append(",");
            sb.Append(selector(items[i]).ToString(CultureInfo.InvariantCulture));
        }
        sb.Append("]");
        return sb.ToString();
    }
}