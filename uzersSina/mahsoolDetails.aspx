<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="mahsoolDetails.aspx.cs" Inherits="uzersSina_mahsoolDetails" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.0/chart.umd.min.js"></script>
    <style>
        .price-chart-box {
            background: #fafafa;
            border-radius: 14px;
            padding: 16px 18px;
            margin: 16px 0;
            border: 1px solid #f0f0f0;
        }
        .price-chart-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 10px;
        }
        .price-chart-title {
            font-size: 13.5px;
            font-weight: 700;
            color: #333;
        }
        .price-chart-range-buttons {
            display: flex;
            gap: 6px;
        }
        .range-btn {
            background: #fff;
            border: 1px solid #ddd;
            color: #555;
            padding: 6px 16px;
            border-radius: 16px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.15s ease;
        }
            .range-btn:hover {
                border-color: #D4AF37;
            }
            .range-btn.active {
                background-color: #222;
                border-color: #222;
                color: #D4AF37;
            }
        .price-chart-box canvas {
            max-height: 220px;
        }
        .detail-wrapper {
            max-width: 950px;
            margin: 0 auto;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 6px 24px rgba(0,0,0,0.08);
            overflow: hidden;
        }
        .detail-flex {
            display: flex;
            flex-wrap: wrap;
        }
        .detail-img-side {
            flex: 1 1 380px;
            background-color: #f7f7f7;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 25px;
            position: relative;
        }
        .gallery-thumbs-row {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 10px;
            margin-top: 16px;
        }
        .gallery-thumb-item {
            width: 62px;
            height: 62px;
            object-fit: contain;
            background-color: #fff;
            border: 2px solid #eee;
            border-radius: 8px;
            padding: 4px;
            cursor: pointer;
            transition: border-color 0.2s ease;
        }
        .gallery-thumb-item:hover {
            border-color: var(--main-color, #D4AF37);
        }
        .detail-img-side img {
            max-width: 100%;
            max-height: 420px;
            border-radius: 10px;
        }
        .detail-info-side {
            flex: 1 1 380px;
            padding: 35px 30px;
        }
        .detail-info-side h2 {
            color: var(--text-dark);
            font-weight: 800;
            font-size: 26px;
            margin-bottom: 15px;
        }
        .detail-price-box {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 18px;
            flex-wrap: wrap;
        }
        .detail-price-final {
            font-size: 24px;
            font-weight: 800;
            color: var(--main-color);
        }
        .detail-price-old {
            font-size: 15px;
            color: #aaa;
            text-decoration: line-through;
        }
        .detail-discount-tag {
            background-color: var(--secondary-color);
            color: #fff;
            font-size: 12px;
            font-weight: 700;
            padding: 3px 12px;
            border-radius: 14px;
        }
        .detail-stock {
            font-size: 13px;
            color: var(--text-muted);
            margin-bottom: 20px;
        }
        .detail-stock .in-stock {
            color: #2e8b57;
            font-weight: 700;
        }
        .detail-stock .out-stock {
            color: #d9534f;
            font-weight: 700;
        }
        .detail-description {
            font-size: 14px;
            line-height: 2;
            color: #444;
            border-top: 1px solid #f0f0f0;
            padding-top: 18px;
            margin-top: 18px;
        }
        .detail-discount-badge-img {
            position: absolute;
            top: 15px;
            left: 15px;
            background-color: var(--secondary-color);
            color: #fff;
            font-size: 12px;
            font-weight: 700;
            padding: 4px 14px;
            border-radius: 14px;
        }
        .back-link {
            display: inline-block;
            margin-bottom: 20px;
            color: var(--main-color);
            font-weight: 600;
            font-size: 14px;
            text-decoration: none;
        }
        .back-link:hover {
            color: var(--secondary-color);
            text-decoration: underline;
        }
        .added-to-cart-msg {
            display: inline-block;
            margin-right: 12px;
            color: var(--main-color);
            font-weight: 600;
            font-size: 13px;
        }
        .out-stock-msg {
            color: #d9534f !important;
        }
        .btn-user-primary[disabled] {
            background-color: #ccc !important;
            border-color: #ccc !important;
            color: #888 !important;
            cursor: not-allowed !important;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">

        <a href="javascript:history.back()" class="back-link">&#8594; بازگشت به لیست محصولات</a>

        <asp:SqlDataSource ID="SqlDataSourceProductDetail" runat="server"
            ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
            SelectCommand="SELECT [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee], [kalaMojoodi], [kalatozih] FROM [mahsoolat] WHERE [id] = @id">
            <SelectParameters>
                <asp:QueryStringParameter Name="id" QueryStringField="productId" Type="Int32" />
            </SelectParameters>
        </asp:SqlDataSource>

        <asp:FormView ID="FormViewProduct" runat="server" DataSourceID="SqlDataSourceProductDetail" RenderOuterTable="false" OnDataBound="FormViewProduct_DataBound">
            <ItemTemplate>
                <div class="detail-wrapper">
                    <div class="detail-flex">
                        <div class="detail-img-side">
                            <asp:Image ID="mainProductImage" runat="server" ClientIDMode="Static"
                                ImageUrl='<%# "~/images/products/" + Eval("kalaPik") %>'
                                CssClass="gallery-clickplay"
                                data-images='<%# ProductGalleryHelper.GetGalleryJson(Eval("id")) %>' data-current="0" />
                            <asp:Panel ID="PanelDiscount" runat="server" CssClass="detail-discount-badge-img" Visible='<%# (bool)Eval("tikTakhfif") %>'>
                                <%# Eval("takhfifFee") %>% تخفیف
                            </asp:Panel>

                            <asp:Repeater ID="RepeaterGalleryThumbs" runat="server">
                                <HeaderTemplate>
                                    <div class="gallery-thumbs-row">
                                </HeaderTemplate>
                                <ItemTemplate>
                                    <img class="gallery-thumb-item" src='<%# Container.DataItem %>'
                                        onclick="selectGalleryThumb(this, <%# Container.ItemIndex %>, 'mainProductImage')" alt="" />
                                </ItemTemplate>
                                <FooterTemplate>
                                    </div>
                                </FooterTemplate>
                            </asp:Repeater>
                        </div>
                        <div class="detail-info-side">
                            <h2><%# Eval("kalaName") %></h2>

                            <div class="detail-price-box">
                                <span class="detail-price-final">
                                    <%# GetFinalPrice(Eval("kalaFee"), Eval("tikTakhfif"), Eval("takhfifFee")) %> تومان
                                </span>
                                <asp:Panel ID="PanelOldPriceTag" runat="server" Visible='<%# (bool)Eval("tikTakhfif") %>'>
                                    <span class="detail-price-old"><%# Eval("kalaFee") %> تومان</span>
                                    <span class="detail-discount-tag"><%# Eval("takhfifFee") %>٪ تخفیف</span>
                                </asp:Panel>
                            </div>

                            <div class="price-chart-box">
                                <div class="price-chart-header">
                                    <span class="price-chart-title">📈 روند قیمت</span>
                                    <div class="price-chart-range-buttons">
                                        <button type="button" class="range-btn active" onclick="switchPriceRange(this,'30')">۳۰ روز</button>
                                        <button type="button" class="range-btn" onclick="switchPriceRange(this,'90')">۹۰ روز</button>
                                        <button type="button" class="range-btn" onclick="switchPriceRange(this,'365')">یک سال</button>
                                    </div>
                                </div>
                                <canvas id="priceHistoryChart" height="90"></canvas>
                            </div>
                            <script type="text/javascript">
                                window.priceChartDataAll = <%# GetPriceChartJson(Eval("id")) %>;
                                if (typeof initPriceChart === 'function') { initPriceChart(); }
                            </script>

                            <div class="detail-stock">
                                <%# (Eval("kalaMojoodi") != DBNull.Value && Convert.ToInt32(Eval("kalaMojoodi")) > 0)
                                    ? "موجودی: <span class='in-stock'>موجود در انبار (" + Eval("kalaMojoodi") + " عدد)</span>"
                                    : "<span class='out-stock'>ناموجود</span>" %>
                            </div>

                            <asp:Button ID="ButtonAddToCart" runat="server" CssClass="btn-user-primary" Text="افزودن به سبد خرید"
                                OnClick="ButtonAddToCart_Click"
                                Enabled='<%# IsInStock(Eval("kalaMojoodi")) %>' />
                            <asp:Label ID="LabelAddedMsg" runat="server" CssClass="added-to-cart-msg" Visible="false"></asp:Label>

                            <div class="detail-description">
                                <%# Eval("kalatozih") %>
                            </div>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:FormView>

    </div>

    <script type="text/javascript">
        var priceChartInstance = null;

        function initPriceChart() {
            var ctx = document.getElementById('priceHistoryChart');
            if (!ctx || !window.priceChartDataAll || priceChartInstance) return;

            var initial = window.priceChartDataAll['30'];
            priceChartInstance = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: initial.labels,
                    datasets: [{
                        data: initial.prices,
                        borderColor: 'rgb(180, 140, 20)',
                        backgroundColor: 'rgba(218, 165, 32, 0.15)',
                        fill: true,
                        tension: 0.25,
                        borderWidth: 2,
                        pointRadius: 2,
                        pointHoverRadius: 5,
                        pointBackgroundColor: 'rgb(180, 140, 20)'
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            callbacks: {
                                label: function (context) {
                                    return context.parsed.y.toLocaleString('en-US') + ' تومان';
                                }
                            }
                        }
                    },
                    scales: {
                        x: { ticks: { maxTicksLimit: 8, autoSkip: true } },
                        y: {
                            beginAtZero: false,
                            ticks: {
                                callback: function (value) { return value.toLocaleString('en-US'); }
                            }
                        }
                    }
                }
            });
        }

        function switchPriceRange(btn, range) {
            document.querySelectorAll('.range-btn').forEach(function (b) { b.classList.remove('active'); });
            btn.classList.add('active');

            if (!priceChartInstance || !window.priceChartDataAll || !window.priceChartDataAll[range]) return;
            var data = window.priceChartDataAll[range];
            priceChartInstance.data.labels = data.labels;
            priceChartInstance.data.datasets[0].data = data.prices;
            priceChartInstance.update();
        }

        document.addEventListener('DOMContentLoaded', function () {
            initPriceChart();
        });
    </script>
</asp:Content>