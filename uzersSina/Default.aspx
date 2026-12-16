<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="Default.aspx.cs" Inherits="uzersSina_Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        .banner-slider-wrap {
            max-width: 1800px;
            width: 96%;
            margin: 0 auto 40px;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 8px 28px rgba(0,0,0,0.1);
        }

            .banner-slider-wrap img {
                width: 100%;
                display: block;
            }

        .carousel-indicators li {
            background-color: rgba(255,255,255,0.5);
            border: none;
        }

        .carousel-indicators .active {
            background-color: #fff;
        }

        /* ===== ردیف چند بنر ثابت (بدون چرخش) ===== */
        .banner-grid-row {
            display: flex;
            gap: 16px;
            max-width: 1800px;
            width: 96%;
            margin: 0 auto 40px;
            flex-wrap: wrap;
        }

            .banner-grid-row a {
                flex: 1 1 0;
                min-width: 220px;
                border-radius: 16px;
                overflow: hidden;
                box-shadow: 0 8px 22px rgba(0,0,0,0.08);
                display: block;
                transition: transform 0.25s ease;
            }

                .banner-grid-row a:hover {
                    transform: translateY(-3px);
                }

            .banner-grid-row img {
                width: 100%;
                height: auto;
                display: block;
            }

        .home-section {
            max-width: 1800px;
            width: 96%;
            margin: 0 auto 45px;
        }

        .section-title-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

            .section-title-row h3 {
                font-size: 19px;
                font-weight: 800;
                color: var(--text-dark);
                margin: 0;
                border-right: 4px solid var(--main-color);
                padding-right: 12px;
            }

        .discount-box {
            border-radius: 18px;
            padding: 24px;
            background: linear-gradient(135deg, #f7f9fa, #fff);
            border: 1px solid #eef1f3;
            box-shadow: 0 6px 22px rgba(61,87,113,0.07);
            display: flex;
            gap: 22px;
            align-items: stretch;
        }

        .discount-box-title {
            flex: 0 0 170px;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            background: linear-gradient(160deg, var(--main-color), var(--secondary-color));
            color: #fff;
            border-radius: 14px;
            padding: 22px 16px;
            text-align: center;
        }

            .discount-box-title .icon {
                font-size: 30px;
                margin-bottom: 10px;
            }

            .discount-box-title h3 {
                font-size: 19px;
                font-weight: 800;
                margin: 0;
            }

            .discount-box-title a {
                color: rgba(255,255,255,0.9);
                font-size: 13px;
                text-decoration: none;
                margin-top: 14px;
                border-bottom: 1px solid rgba(255,255,255,0.5);
                padding-bottom: 1px;
            }

                .discount-box-title a:hover {
                    color: #fff;
                }

        .discount-scroll-row {
            flex: 1;
            display: flex;
            gap: 18px;
            overflow-x: auto;
            padding: 4px 4px 10px;
            scroll-snap-type: x mandatory;
        }

            .discount-scroll-row::-webkit-scrollbar {
                height: 6px;
            }

            .discount-scroll-row::-webkit-scrollbar-thumb {
                background-color: #e2e6e9;
                border-radius: 10px;
            }

        .offer-card {
            flex: 0 0 220px;
            scroll-snap-align: start;
            background: #fff;
            border: 1px solid #f0f0f0;
            border-radius: 14px;
            overflow: hidden;
            text-decoration: none;
            color: inherit;
            display: block;
            transition: box-shadow 0.25s ease, transform 0.25s ease;
        }

            .offer-card:hover {
                box-shadow: 0 10px 24px rgba(61,87,113,0.15);
                transform: translateY(-4px);
                color: inherit;
                text-decoration: none;
            }

        .offer-img-wrap {
            position: relative;
            background-color: #fafbfc;
            padding: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            height: 160px;
            box-sizing: border-box;
        }

            .offer-img-wrap img {
                max-width: 100%;
                max-height: 100%;
                object-fit: contain;
                display: block;
            }

        .offer-discount-badge {
            position: absolute;
            top: 10px;
            right: 10px;
            background-color: var(--secondary-color);
            color: #fff;
            font-size: 12px;
            font-weight: 800;
            padding: 3px 9px;
            border-radius: 10px 10px 10px 0;
        }

        .offer-info {
            padding: 14px 16px 18px;
        }

        .offer-name {
            font-size: 13.5px;
            font-weight: 600;
            color: var(--text-dark);
            height: 38px;
            overflow: hidden;
            margin-bottom: 10px;
            line-height: 1.5;
        }

        .offer-old-price {
            font-size: 12px;
            color: #b0b0b0;
            text-decoration: line-through;
            display: block;
            margin-bottom: 3px;
        }

        .offer-final-price {
            font-size: 16px;
            font-weight: 800;
            color: var(--main-color);
        }

            .offer-final-price small {
                font-size: 11.5px;
                font-weight: 500;
                color: var(--text-muted);
            }

        .empty-offers-msg {
            color: var(--text-muted);
            font-size: 13.5px;
            padding: 20px;
            flex: 1;
            display: flex;
            align-items: center;
        }

        .brands-grid {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 32px 24px;
        }

        .brand-card {
            display: flex;
            flex-direction: column;
            align-items: center;
            text-decoration: none;
            color: inherit;
            width: 130px;
            transition: transform 0.25s ease;
        }

            .brand-card:hover {
                transform: translateY(-4px);
                color: inherit;
                text-decoration: none;
            }

        .brand-circle {
            width: 110px;
            height: 110px;
            border-radius: 50%;
            background-color: #fafbfc;
            border: 1px solid #eef1f3;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            margin-bottom: 10px;
            box-shadow: 0 4px 14px rgba(61,87,113,0.08);
            transition: box-shadow 0.25s ease;
        }

        .brand-card:hover .brand-circle {
            box-shadow: 0 8px 22px rgba(61,87,113,0.18);
        }

        .brand-circle img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .brand-name {
            font-size: 14px;
            font-weight: 600;
            color: var(--text-dark);
            text-align: center;
        }

        .custom-html-block {
            max-width: 1800px;
            width: 96%;
            margin: 0 auto 45px;
        }

        @media (max-width: 700px) {
            .discount-box {
                flex-direction: column;
                padding: 16px;
            }

            .discount-box-title {
                flex-direction: row;
                justify-content: center;
                gap: 12px;
                padding: 14px;
            }

                .discount-box-title .icon {
                    margin-bottom: 0;
                }

            .banner-grid-row {
                flex-direction: column;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">

    <asp:SqlDataSource ID="SqlDataSourceHomeSections" runat="server"
        ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
        SelectCommand="SELECT * FROM [HomeSections] WHERE [IsActive] = 1 ORDER BY [DisplayOrder]"></asp:SqlDataSource>

    <asp:Repeater ID="RepeaterHomeSections" runat="server" DataSourceID="SqlDataSourceHomeSections" OnItemDataBound="RepeaterHomeSections_ItemDataBound">
        <ItemTemplate>

            <!-- ===== نوع: بنر، حالت اسلایدر (وقتی تعداد در ردیف = 1) ===== -->
            <asp:Panel ID="PanelBannerCarousel" runat="server" Visible='<%# Eval("SectionType").ToString() == "Banner" && Convert.ToInt32(Eval("BannersPerRow") == DBNull.Value ? 1 : Eval("BannersPerRow")) <= 1 %>'>
                <div class="banner-slider-wrap">
                    <div id="homeBannerCarousel" class="carousel slide" data-ride="carousel" data-interval="4000">
                        <ol class="carousel-indicators">
                            <asp:Repeater ID="RepeaterBannerIndicators" runat="server">
                                <ItemTemplate>
                                    <li data-target="#homeBannerCarousel" data-slide-to='<%# Container.ItemIndex %>' class='<%# Container.ItemIndex == 0 ? "active" : "" %>'></li>
                                </ItemTemplate>
                            </asp:Repeater>
                        </ol>
                        <div class="carousel-inner" role="listbox">
                            <asp:Repeater ID="RepeaterBannerItems" runat="server">
                                <ItemTemplate>
                                    <div class='<%# Container.ItemIndex == 0 ? "item active" : "item" %>'>
                                        <a href='<%# string.IsNullOrEmpty(Eval("LinkUrl").ToString()) ? "javascript:void(0);" : Eval("LinkUrl").ToString() %>'>
                                            <img src='<%# ResolveUrl("~/images/banners/" + Eval("ImageFileName")) %>' alt="" />
                                        </a>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>
                    </div>
                </div>
            </asp:Panel>

            <!-- ===== نوع: بنر، حالت چند بنر ثابت کنار هم (وقتی تعداد در ردیف بین 2 تا 4) ===== -->
            <asp:Panel ID="PanelBannerGrid" runat="server" Visible='<%# Eval("SectionType").ToString() == "Banner" && Convert.ToInt32(Eval("BannersPerRow") == DBNull.Value ? 1 : Eval("BannersPerRow")) > 1 %>'>
                <asp:Repeater ID="RepeaterBannerGridItems" runat="server">
                    <HeaderTemplate>
                        <div class="banner-grid-row">
                    </HeaderTemplate>
                    <ItemTemplate>
                        <a href='<%# string.IsNullOrEmpty(Eval("LinkUrl").ToString()) ? "javascript:void(0);" : Eval("LinkUrl").ToString() %>'>
                            <img src='<%# ResolveUrl("~/images/banners/" + Eval("ImageFileName")) %>' alt="" />
                        </a>
                    </ItemTemplate>
                    <FooterTemplate>
                        </div>
                    </FooterTemplate>
                </asp:Repeater>
            </asp:Panel>

            <!-- ===== نوع: ردیف محصولات ===== -->
            <asp:Panel ID="PanelProductRow" runat="server" Visible='<%# Eval("SectionType").ToString() == "ProductRow" %>'>
                <div class="home-section">
                    <div class="discount-box">
                        <div class="discount-box-title">
                            <asp:Literal ID="LiteralIcon" runat="server" Text='<%# Eval("Icon") %>'></asp:Literal>
                            <h3><%# Eval("Title") %></h3>
                            <asp:HyperLink ID="HyperLinkSeeAll" runat="server"
                                NavigateUrl='<%# ResolveUrl(Eval("LinkUrl") == DBNull.Value ? "~/uzersSina/mahsoolatUser.aspx" : Eval("LinkUrl").ToString()) %>'
                                Text="مشاهده همه ←"></asp:HyperLink>
                        </div>

                        <asp:Repeater ID="RepeaterProductRowItems" runat="server">
                            <HeaderTemplate>
                                <div class="discount-scroll-row">
                            </HeaderTemplate>
                            <ItemTemplate>
                                <a class="offer-card" href='<%# ResolveUrl("~/uzersSina/mahsoolDetails.aspx?productId=" + Eval("id")) %>'>
                                    <div class="offer-img-wrap">
                                        <asp:Panel runat="server" CssClass="offer-discount-badge" Visible='<%# Convert.ToBoolean(Eval("tikTakhfif") == DBNull.Value ? false : Eval("tikTakhfif")) %>'>
                                            <%# Eval("takhfifFee") %>٪
                                        </asp:Panel>
                                        <img src='<%# ResolveUrl("~/images/products/" + Eval("kalaPik")) %>' alt=""
                                            data-images='<%# ProductGalleryHelper.GetGalleryJson(Eval("id")) %>' data-current="0" />
                                    </div>
                                    <div class="offer-info">
                                        <div class="offer-name"><%# Eval("kalaName") %></div>
                                        <div class="offer-final-price">
                                            <%# Eval("kalaFee", "{0:N0}") %> <small>تومان</small>
                                        </div>
                                    </div>
                                </a>
                            </ItemTemplate>
                            <FooterTemplate>
                                </div>
                            </FooterTemplate>
                        </asp:Repeater>
                        <asp:Label ID="LabelEmptyProductRow" runat="server" CssClass="empty-offers-msg" Text="فعلاً محصولی برای این بخش وجود ندارد." Visible="false"></asp:Label>
                    </div>
                </div>
            </asp:Panel>

            <!-- ===== نوع: ردیف برندها ===== -->
            <asp:Panel ID="PanelBrandsRow" runat="server" Visible='<%# Eval("SectionType").ToString() == "BrandsRow" %>'>
                <div class="home-section">
                    <div class="section-title-row">
                        <h3><%# Eval("Title") %></h3>
                    </div>
                    <asp:Repeater ID="RepeaterBrandsRowItems" runat="server">
                        <HeaderTemplate>
                            <div class="brands-grid">
                        </HeaderTemplate>
                        <ItemTemplate>
                            <a class="brand-card" href='<%# ResolveUrl("~/uzersSina/mahsoolatUser.aspx?brandId=" + Eval("id")) %>'>
                                <div class="brand-circle">
                                    <img src='<%# ResolveUrl(Eval("BrandImage") == DBNull.Value || string.IsNullOrEmpty(Eval("BrandImage").ToString()) ? "~/images/no-image.png" : "~/images/brands/" + Eval("BrandImage")) %>' alt='<%# Eval("barndName") %>' />
                                </div>
                                <span class="brand-name"><%# Eval("barndName") %></span>
                            </a>
                        </ItemTemplate>
                        <FooterTemplate>
                            </div>
                        </FooterTemplate>
                    </asp:Repeater>
                </div>
            </asp:Panel>

            <!-- ===== نوع: متن ساده ===== -->
            <asp:Panel ID="PanelTextBlock" runat="server" Visible='<%# Eval("SectionType").ToString() == "TextBlock" %>'>
                <div class="home-section" style="text-align: center;">
                    <h2 style="color: var(--main-color); font-weight: 800; margin-bottom: 12px;"><%# Eval("Title") %></h2>
                    <asp:Literal ID="LiteralTextBlockBody" runat="server"></asp:Literal>
                </div>
            </asp:Panel>

        </ItemTemplate>
    </asp:Repeater>

</asp:Content>