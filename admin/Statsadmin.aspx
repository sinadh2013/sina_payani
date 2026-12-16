<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="statsAdmin.aspx.cs" Inherits="admin_statsAdmin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.0/chart.umd.min.js"></script>
    <style>
        .page-card { background: #fff; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.07); padding: 25px; margin: 25px 15px; }
        .page-card h3 { margin: 0 0 20px; color: #222; font-weight: 700; padding-bottom: 15px; border-bottom: 2px solid #f5f5f5; }
        .page-card h4 { font-size: 15px; font-weight: 700; color: #222; margin: 0 0 16px; }

        .stat-numbers { display: flex; gap: 16px; flex-wrap: wrap; margin-bottom: 22px; }
        .stat-box { flex: 1; min-width: 160px; background: #fafafa; border-radius: 12px; padding: 16px 18px; text-align: center; }
        .stat-box .stat-label { font-size: 12px; color: #888; margin-bottom: 8px; }
        .stat-box .stat-value { font-size: 22px; font-weight: 800; color: #222; }

        .subsection { border: 1px solid #f0f0f0; border-radius: 12px; padding: 20px; margin-bottom: 24px; }
        .subsection-title { font-size: 14px; font-weight: 700; color: #a67c00; margin-bottom: 16px; }

        .picker-row { display: flex; gap: 12px; align-items: center; margin-bottom: 18px; flex-wrap: wrap; }
        .picker-row select { padding: 8px 12px; border: 1px solid #ddd; border-radius: 8px; font-size: 13px; }
        .picker-row .btn-go { background: #222; color: #D4AF37; border: none; padding: 8px 20px; border-radius: 18px; font-size: 12.5px; font-weight: 700; cursor: pointer; }

        .chart-wrap { background: #fff; border-radius: 10px; padding: 12px; margin-bottom: 18px; height: 280px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <h3>📊 آمار و گزارش‌ها</h3>

            <!-- ================= بخش ۱: فروش محصولات ================= -->
            <h4>۱) فروش محصولات</h4>

            <div class="subsection">
                <div class="subsection-title">🔷 کلی (همه‌ی محصولات)</div>

                <div class="stat-numbers">
                    <div class="stat-box"><div class="stat-label">فروش امروز</div><div class="stat-value"><asp:Literal ID="LiteralOverallToday" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">فروش این ماه</div><div class="stat-value"><asp:Literal ID="LiteralOverallMonth" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">فروش امسال</div><div class="stat-value"><asp:Literal ID="LiteralOverallYear" runat="server" /></div></div>
                </div>

                <div class="picker-row">
                    <label>سال نمودار ماهانه:</label>
                    <asp:DropDownList ID="DropDownOverallYear" runat="server" AutoPostBack="true" OnSelectedIndexChanged="DropDownOverallYear_Changed"></asp:DropDownList>
                </div>
                <div class="chart-wrap"><canvas id="chartOverallYearly"></canvas></div>

                <div class="picker-row">
                    <label>ماهِ نمودار روزانه:</label>
                    <asp:DropDownList ID="DropDownOverallDailyYear" runat="server"></asp:DropDownList>
                    <asp:DropDownList ID="DropDownOverallDailyMonth" runat="server"></asp:DropDownList>
                    <asp:Button ID="ButtonOverallDailyGo" runat="server" CssClass="btn-go" Text="نمایش" OnClick="ButtonOverallDailyGo_Click" />
                </div>
                <div class="chart-wrap"><canvas id="chartOverallDaily"></canvas></div>
            </div>

            <div class="subsection">
                <div class="subsection-title">🔷 یک محصول خاص</div>

                <div class="picker-row">
                    <label>محصول:</label>
                    <asp:DropDownList ID="DropDownProductForSales" runat="server" AutoPostBack="true" OnSelectedIndexChanged="DropDownProductForSales_Changed"></asp:DropDownList>
                </div>

                <div class="stat-numbers">
                    <div class="stat-box"><div class="stat-label">فروش امروز</div><div class="stat-value"><asp:Literal ID="LiteralProdToday" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">فروش این ماه</div><div class="stat-value"><asp:Literal ID="LiteralProdMonth" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">فروش امسال</div><div class="stat-value"><asp:Literal ID="LiteralProdYear" runat="server" /></div></div>
                </div>

                <div class="picker-row">
                    <label>سال نمودار ماهانه:</label>
                    <asp:DropDownList ID="DropDownProdYear" runat="server" AutoPostBack="true" OnSelectedIndexChanged="DropDownProdYear_Changed"></asp:DropDownList>
                </div>
                <div class="chart-wrap"><canvas id="chartProdYearly"></canvas></div>

                <div class="picker-row">
                    <label>ماهِ نمودار روزانه:</label>
                    <asp:DropDownList ID="DropDownProdDailyYear" runat="server"></asp:DropDownList>
                    <asp:DropDownList ID="DropDownProdDailyMonth" runat="server"></asp:DropDownList>
                    <asp:Button ID="ButtonProdDailyGo" runat="server" CssClass="btn-go" Text="نمایش" OnClick="ButtonProdDailyGo_Click" />
                </div>
                <div class="chart-wrap"><canvas id="chartProdDaily"></canvas></div>
            </div>

            <!-- ================= بخش ۲: سبد خرید ================= -->
            <h4>۲) سبد خرید (فقط کاربرهای لاگین‌کرده)</h4>
            <div class="subsection">
                <div class="stat-numbers">
                    <div class="stat-box"><div class="stat-label">کل کالاها توی سبدهای الان</div><div class="stat-value"><asp:Literal ID="LiteralCartTotal" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">پرتکرارترین کالای توی سبدها</div><div class="stat-value" style="font-size:15px;"><asp:Literal ID="LiteralMostAdded" runat="server" /></div></div>
                </div>

                <div class="picker-row">
                    <label>تعداد یک محصول خاص توی سبدها:</label>
                    <asp:DropDownList ID="DropDownProductForCart" runat="server" AutoPostBack="true" OnSelectedIndexChanged="DropDownProductForCart_Changed"></asp:DropDownList>
                </div>
                <div class="stat-numbers">
                    <div class="stat-box"><div class="stat-label">تعداد این کالا توی سبدها</div><div class="stat-value"><asp:Literal ID="LiteralCartForProduct" runat="server" /></div></div>
                </div>
            </div>

            <!-- ================= بخش ۳: بازدیدکنندگان سایت ================= -->
            <h4>۳) بازدیدکنندگان سایت</h4>
            <div class="subsection">
                <div class="stat-numbers">
                    <div class="stat-box"><div class="stat-label">بازدید امروز</div><div class="stat-value"><asp:Literal ID="LiteralVisitToday" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">بازدید این ماه</div><div class="stat-value"><asp:Literal ID="LiteralVisitMonth" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">بازدید امسال</div><div class="stat-value"><asp:Literal ID="LiteralVisitYear" runat="server" /></div></div>
                </div>
            </div>

            <!-- ================= بخش ۴: بازدید یک محصول خاص ================= -->
            <h4>۴) بازدید یک محصول خاص</h4>
            <div class="subsection">
                <div class="picker-row">
                    <label>محصول:</label>
                    <asp:DropDownList ID="DropDownProductForViews" runat="server" AutoPostBack="true" OnSelectedIndexChanged="DropDownProductForViews_Changed"></asp:DropDownList>
                </div>
                <div class="stat-numbers">
                    <div class="stat-box"><div class="stat-label">بازدید امروز</div><div class="stat-value"><asp:Literal ID="LiteralViewToday" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">بازدید این ماه</div><div class="stat-value"><asp:Literal ID="LiteralViewMonth" runat="server" /></div></div>
                    <div class="stat-box"><div class="stat-label">بازدید امسال</div><div class="stat-value"><asp:Literal ID="LiteralViewYear" runat="server" /></div></div>
                </div>
            </div>

        </div>
    </div>

    <script type="text/javascript">
        var chartInstances = {};

        function renderBarChart(canvasId, labels, data, labelText) {
            var ctx = document.getElementById(canvasId);
            if (!ctx) return;
            if (chartInstances[canvasId]) { chartInstances[canvasId].destroy(); }
            chartInstances[canvasId] = new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: labels,
                    datasets: [{
                        label: labelText,
                        data: data,
                        backgroundColor: 'rgba(218, 165, 32, 0.65)',
                        borderColor: 'rgb(180, 140, 20)',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: { y: { beginAtZero: true } }
                }
            });
        }

        document.addEventListener('DOMContentLoaded', function () {
            renderBarChart('chartOverallYearly', <asp:Literal ID="LiteralOverallYearlyLabels" runat="server" />, <asp:Literal ID="LiteralOverallYearlyData" runat="server" />, 'فروش (تومان)');
            renderBarChart('chartOverallDaily', <asp:Literal ID="LiteralOverallDailyLabels" runat="server" />, <asp:Literal ID="LiteralOverallDailyData" runat="server" />, 'فروش (تومان)');
            renderBarChart('chartProdYearly', <asp:Literal ID="LiteralProdYearlyLabels" runat="server" />, <asp:Literal ID="LiteralProdYearlyData" runat="server" />, 'فروش (تومان)');
            renderBarChart('chartProdDaily', <asp:Literal ID="LiteralProdDailyLabels" runat="server" />, <asp:Literal ID="LiteralProdDailyData" runat="server" />, 'فروش (تومان)');
        });
    </script>
</asp:Content>
