<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="mahsoolatUser.aspx.cs" Inherits="uzersSina_mahsoolatUser" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        .brand-title-box {
            text-align: center;
            margin-bottom: 35px;
        }

            .brand-title-box h2 {
                color: var(--main-color);
                font-weight: 800;
                font-size: 28px;
            }

            .brand-title-box .divider-line {
                width: 60px;
                height: 4px;
                background: linear-gradient(135deg, var(--main-color), var(--secondary-color));
                margin: 10px auto 0;
                border-radius: 3px;
            }

        .products-grid {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 22px;
        }

        .product-card {
            background: #fff;
            border-radius: 14px;
            box-shadow: 0 4px 18px rgba(0,0,0,0.07);
            width: 240px;
            overflow: hidden;
            transition: transform 0.25s ease, box-shadow 0.25s ease;
            text-align: center;
        }

            .product-card:hover {
                transform: translateY(-5px);
                box-shadow: 0 10px 26px rgba(0,0,0,0.12);
            }

            .product-card .img-wrap {
                width: 100%;
                height: 200px;
                overflow: hidden;
                background-color: #fafbfc;
                position: relative;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 14px;
                box-sizing: border-box;
            }

                .product-card .img-wrap img {
                    max-width: 100%;
                    max-height: 100%;
                    width: auto;
                    height: auto;
                    object-fit: contain;
                }

            .product-card .card-body {
                padding: 16px;
            }

            .product-card .product-name {
                font-weight: 700;
                font-size: 15px;
                color: var(--text-dark);
                margin-bottom: 8px;
                min-height: 40px;
            }

            .product-card .price-row {
                display: flex;
                justify-content: center;
                align-items: center;
                gap: 8px;
                margin-bottom: 12px;
                flex-wrap: wrap;
            }

            .product-card .price-final {
                font-weight: 800;
                font-size: 17px;
                color: var(--main-color);
            }

            .product-card .price-old {
                font-size: 13px;
                color: #aaa;
                text-decoration: line-through;
            }

        .discount-badge {
            display: inline-block;
            background-color: var(--secondary-color);
            color: #fff;
            font-size: 11px;
            font-weight: 700;
            padding: 2px 10px;
            border-radius: 12px;
            position: absolute;
            top: 10px;
            left: 10px;
        }

        .no-products-msg {
            text-align: center;
            color: var(--text-muted);
            font-size: 15px;
            padding: 60px 0;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">

        <asp:SqlDataSource ID="SqlDataSourceBrandInfo" runat="server"
            ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
            SelectCommand="SELECT [barndName] FROM [brands] WHERE [id] = @id">
            <SelectParameters>
                <asp:QueryStringParameter Name="id" QueryStringField="brandId" Type="Int32" />
            </SelectParameters>
        </asp:SqlDataSource>

        <div class="brand-title-box">
            <asp:FormView ID="FormViewBrandName" runat="server" DataSourceID="SqlDataSourceBrandInfo" RenderOuterTable="false">
                <ItemTemplate>
                    <h2><%# Eval("barndName") %></h2>
                </ItemTemplate>
            </asp:FormView>
            <h2 id="h2SearchTitle" runat="server" visible="false"></h2>
            <div class="divider-line"></div>
        </div>

        <asp:SqlDataSource ID="SqlDataSourceProducts" runat="server"
            ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
            SelectCommand="SELECT [id], [kalaName], [kalaFee], [kalaPik], [tikTakhfif], [takhfifFee] FROM [mahsoolat] WHERE [brandID] = @brandID AND [tikActive] = 1">
            <SelectParameters>
                <asp:QueryStringParameter Name="brandID" QueryStringField="brandId" Type="Int32" />
            </SelectParameters>
        </asp:SqlDataSource>

        <asp:Repeater ID="RepeaterProducts" runat="server" DataSourceID="SqlDataSourceProducts">
            <HeaderTemplate>
                <div class="products-grid">
            </HeaderTemplate>
            <ItemTemplate>
                <a href='<%# ResolveUrl("~/uzersSina/mahsoolDetails.aspx?productId=" + Eval("id")) %>' style="text-decoration: none;">
                    <div class="product-card">
                        <div class="img-wrap">
                            <asp:Image ID="Image1" runat="server"
                                ImageUrl='<%# ResolveUrl("~/images/products/" + Eval("kalaPik")) %>'
                                data-images='<%# ProductGalleryHelper.GetGalleryJson(Eval("id")) %>' data-current="0" />
                            <asp:Panel ID="PanelDiscount" runat="server" CssClass="discount-badge" Visible='<%# IsDiscounted(Eval("tikTakhfif")) %>'>
                                <%# Eval("takhfifFee") %>% تخفیف
                            </asp:Panel>
                        </div>
                        <div class="card-body">
                            <div class="product-name"><%# Eval("kalaName") %></div>
                            <div class="price-row">
                                <span class="price-final">
                                    <%# GetFinalPrice(Eval("kalaFee"), Eval("tikTakhfif"), Eval("takhfifFee")) %> تومان
                                </span>
                                <asp:Panel ID="PanelOldPrice" runat="server" Visible='<%# IsDiscounted(Eval("tikTakhfif")) %>'>
                                    <span class="price-old"><%# Eval("kalaFee") %> تومان</span>
                                </asp:Panel>
                            </div>
                            <span class="btn-user-outline" style="display: inline-block; font-size: 12px; padding: 6px 18px;">مشاهده محصول</span>
                        </div>
                    </div>
                </a>
            </ItemTemplate>
            <FooterTemplate>
                </div>
            </FooterTemplate>
        </asp:Repeater>

        <asp:Label ID="LabelNoProducts" runat="server" CssClass="no-products-msg" Text="محصولی برای این برند ثبت نشده است." Visible="false"></asp:Label>

    </div>
</asp:Content>
